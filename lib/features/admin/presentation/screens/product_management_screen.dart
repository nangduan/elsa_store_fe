import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/component/component.dart';
import '../../../../core/utils/formatters.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/navigation/app_router.dart';
import '../../../../core/di/injector.dart';
import '../../../../core/enums/app_enums.dart';
import '../../../ai/presentation/ai_description_button.dart';
import '../../../auth/presentation/session/session_cubit.dart';
import '../../data/models/product_request.dart';
import '../../data/models/product_response.dart';
import '../../data/models/category_response.dart';
import '../cubit/category_cubit.dart';
import '../cubit/product_cubit.dart';

@RoutePage()
class ProductManagementScreen extends StatelessWidget {
  const ProductManagementScreen({super.key});

  bool get _canDelete => (getIt<SessionCubit>().session?.role ?? Role.unknown).canDelete;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) =>
              ProductCubit(getIt(), getIt(), getIt(), getIt())..load(),
        ),
        BlocProvider(
          create: (_) =>
              CategoryCubit(getIt(), getIt(), getIt(), getIt())..load(),
        ),
      ],
      child: Scaffold(
        backgroundColor: const Color(0xFFE64A19),
        body: BlocConsumer<ProductCubit, ProductState>(
          listener: (context, state) {
            // Tải danh sách lỗi khi chưa có dữ liệu đã hiện component lỗi giữa màn; snackbar chỉ cho lỗi thao tác.
            if (state.status.isFailure && !(state.products.isEmpty && state.loadError != null)) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.errorMessage ?? 'Thao tác thất bại'),
                  backgroundColor: Colors.redAccent,
                  behavior: SnackBarBehavior.floating,
                ),
              );
            }
          },
          builder: (context, state) {
            // Cuộn còn khoảng nửa màn là tải trang kế tiếp (máy chủ trả từng trang 20 sản phẩm).
            return NotificationListener<ScrollNotification>(
              onNotification: (n) {
                if (n.metrics.extentAfter < 400) context.read<ProductCubit>().loadMore();
                return false;
              },
              child: CustomScrollView(
              slivers: [
                BlocBuilder<CategoryCubit, CategoryState>(
                  builder: (context, state) {
                    return _buildAppBar(context);
                  },
                ),
                _buildSearchBar(context),
                if (state.status.isLoading && state.products.isEmpty)
                  const SliverFillRemaining(
                    child: Center(
                      child: CircularProgressIndicator(color: Colors.black),
                    ),
                  )
                else if (state.products.isEmpty && state.loadError != null)
                  SliverFillRemaining(
                    child: AppFailureView.fromError(state.loadError!, onRetry: context.read<ProductCubit>().load),
                  )
                else if (state.products.isEmpty && state.query.trim().isNotEmpty)
                  SliverFillRemaining(
                    child: _buildEmptyState(message: 'Không có sản phẩm khớp "${state.query.trim()}"'),
                  )
                else if (state.products.isEmpty)
                  SliverFillRemaining(
                    child: AppNoProductsView(
                      message: 'Bấm nút thêm để đăng sản phẩm đầu tiên, hoặc "Tải lại" nếu vừa thêm trên máy khác.',
                      onRetry: context.read<ProductCubit>().load,
                    ),
                  )
                else if (state.visible.isEmpty)
                  SliverFillRemaining(
                    child: _buildEmptyState(message: 'Không có sản phẩm khớp "${state.query.trim()}"'),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 10,
                    ),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) =>
                            _buildProductCard(context, state.visible[index]),
                        childCount: state.visible.length,
                      ),
                    ),
                  ),
                if (state.loadingMore)
                  const SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 16),
                      child: Center(child: CircularProgressIndicator(color: Colors.black)),
                    ),
                  ),
              ],
              ),
            );
          },
        ),
      ),
    );
  }

  /// Nhúng làm tab của khung làm việc (không có router riêng) thì không có màn trước để quay lại.
  static bool _canPop(BuildContext context) => StackRouterScope.of(context)?.controller.canPop() ?? false;

  Widget _buildAppBar(BuildContext context) {
    return SliverAppBar(
      expandedHeight: 120.0,
      floating: true,
      pinned: true,
      elevation: 0,
      backgroundColor: Colors.white,
      // Nhúng làm tab của khung làm việc thì không có màn trước để quay lại.
      automaticallyImplyLeading: false,
      leading: _canPop(context)
          ? IconButton(
              icon: const Icon(
                Icons.arrow_back_ios_new,
                color: Colors.black,
                size: 20,
              ),
              onPressed: () => context.router.pop(),
            )
          : null,
      flexibleSpace: FlexibleSpaceBar(
        titlePadding: EdgeInsetsDirectional.only(
          start: _canPop(context) ? 56 : 16,
          bottom: 16,
        ),
        title: const Text(
          'SẢN PHẨM',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.w800,
            fontSize: 16,
            letterSpacing: 1.5,
          ),
        ),
      ),
      actions: [
        // Nhập hàng loạt chỉ dành cho chủ / quản lý (BE cũng chặn nhân viên).
        if (_canDelete)
          IconButton(
            tooltip: 'Nhập từ Excel',
            onPressed: () => _openImport(context),
            icon: const Icon(Icons.upload_file_rounded, color: Colors.black, size: 28),
          ),
        Padding(
          padding: const EdgeInsets.only(right: 16),
          child: IconButton(
            onPressed: () {
              final categories = context.read<CategoryCubit>().state.categories;
              _showProductDialog(context, categories: categories);
            },
            icon: const Icon(Icons.add_circle, color: Colors.black, size: 32),
          ),
        ),
      ],
    );
  }

  Widget _buildSearchBar(BuildContext context) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
        child: TextField(
          onChanged: context.read<ProductCubit>().search,
          decoration: InputDecoration(
            hintText: 'Tìm theo tên, danh mục, mô tả...',
            hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14),
            prefixIcon: const Icon(Icons.search_rounded, color: Colors.black54),
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(vertical: 0),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: Colors.grey.shade100),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProductCard(BuildContext context, ProductResponse item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () {
              if (item.id != null) {
                context.router.push(
                  ProductVariantManagementRoute(
                    productId: item.id!,
                    productName: item.name,
                    description: item.description,
                    basePrice: item.basePrice,
                    categoryName: item.categoryName,
                  ),
                );
              }
            },
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          item.categoryName?.toUpperCase() ?? 'GENERAL',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      if (item.hidden)
                        Container(
                          margin: const EdgeInsets.only(left: 6),
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade200,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text(
                            'ĐANG ẨN',
                            style: TextStyle(color: Colors.black54, fontSize: 10, fontWeight: FontWeight.bold),
                          ),
                        ),
                      const Spacer(),
                      Row(
                        children: [
                          Tooltip(
                            message: 'Ảnh sản phẩm',
                            child: _buildCircleAction(
                              Icons.photo_library_outlined,
                              Colors.teal,
                              () => _openImages(context, item),
                            ),
                          ),
                          const SizedBox(width: 8),
                          _buildCircleAction(
                            Icons.edit_outlined,
                            Colors.blueGrey,
                            () {
                              final categories = context
                                  .read<CategoryCubit>()
                                  .state
                                  .categories;
                              _showProductDialog(
                                context,
                                categories: categories,
                                item: item,
                              );
                            },
                          ),
                          // Nhân viên chỉ thêm / sửa sản phẩm; xoá dành cho quản lý và chủ cửa hàng.
                          if (_canDelete) ...[
                            const SizedBox(width: 8),
                            _buildCircleAction(
                              Icons.delete_outline_rounded,
                              Colors.redAccent,
                              () => _confirmDelete(context, item),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  item.imageUrl == null || item.imageUrl!.isEmpty
                      ? GestureDetector(
                          onTap: () => _openImages(context, item),
                          child: _buildProductImage(null, hint: 'Chưa có ảnh — chạm để thêm'),
                        )
                      : _buildProductImage(item.imageUrl),
                  const SizedBox(height: 12),
                  Text(
                    item.name ?? '-',
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 18,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.description ?? 'Chưa có mô tả',
                    style: TextStyle(color: Colors.grey.shade500, fontSize: 13),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: Divider(height: 1, thickness: 0.5),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Giá gốc',
                            style: TextStyle(
                              color: Colors.grey.shade400,
                              fontSize: 11,
                            ),
                          ),
                          Text(
                            Format.formatCurrency(item.basePrice),
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                            ),
                          ),
                        ],
                      ),
                      const Icon(
                        Icons.arrow_forward_rounded,
                        color: Colors.black26,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _openImport(BuildContext context) async {
    final products = context.read<ProductCubit>();
    final imported = await context.router.push<bool>(const ProductImportRoute());
    if (imported == true && !products.isClosed) products.load();
  }

  Future<void> _openImages(BuildContext context, ProductResponse item) async {
    if (item.id == null) return;
    final products = context.read<ProductCubit>();
    await context.router.push(ProductImagesRoute(productId: item.id!, productName: item.name));
    if (!products.isClosed) products.load();
  }

  Widget _buildCircleAction(IconData icon, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 18, color: color),
      ),
    );
  }

  Widget _buildProductImage(String? imageUrl, {String? hint}) {
    final resolved = _resolveImageUrl(imageUrl);
    if (resolved == null) {
      return Container(
        height: 140,
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                hint == null ? Icons.image_not_supported_outlined : Icons.add_photo_alternate_outlined,
                color: Colors.grey,
                size: 36,
              ),
              if (hint != null) ...[
                const SizedBox(height: 6),
                Text(hint, style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
              ],
            ],
          ),
        ),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Image.network(
        resolved,
        height: 140,
        width: double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) {
          return Container(
            height: 140,
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Center(
              child: Icon(
                Icons.image_not_supported_outlined,
                color: Colors.grey,
                size: 36,
              ),
            ),
          );
        },
      ),
    );
  }

  String? _resolveImageUrl(String? path) {
    if (path == null || path.isEmpty) {
      return null;
    }

    if (path.startsWith('http://') || path.startsWith('https://')) {
      return path;
    }

    final baseUrl = "${AppConfig.baseUrl}$path";
    return baseUrl;
  }

  Widget _buildEmptyState({required String message}) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.inventory_2_outlined,
            size: 80,
            color: Colors.grey.shade200,
          ),
          const SizedBox(height: 16),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.grey.shade400,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  void _showProductDialog(
    BuildContext context, {
    required List<CategoryResponse> categories,
    ProductResponse? item,
  }) {
    final productCubit = context.read<ProductCubit>();
    final nameController = TextEditingController(text: item?.name ?? '');
    final descriptionController = TextEditingController(
      text: item?.description ?? '',
    );
    final basePriceController = TextEditingController(
      text: item?.basePrice?.toStringAsFixed(0) ?? '',
    );
    // Danh mục riêng của cửa hàng (BE trả cha rồi tới con): chọn được cả danh mục cha lẫn danh mục con.
    final selectableCategories = categories;
    int? selectedCategoryId = selectableCategories.any((c) => c.id == item?.categoryId)
        ? item?.categoryId
        : _matchCategoryId(selectableCategories, item?.categoryName);
    var onSale = !(item?.hidden ?? false);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (dialogContext) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(dialogContext).viewInsets.bottom,
          left: 24,
          right: 24,
          top: 32,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item == null ? 'Sản phẩm mới' : 'Chỉnh sửa sản phẩm',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 24),
              _buildModernField(
                nameController,
                'Tên sản phẩm',
                Icons.drive_file_rename_outline,
              ),
              _buildModernField(
                descriptionController,
                'Mô tả',
                Icons.description_outlined,
                maxLines: 6,
                bottom: 0,
              ),
              AiDescriptionButton(
                controller: descriptionController,
                input: () => (
                  name: nameController.text,
                  categoryId: selectedCategoryId,
                  productId: item?.id,
                  price: double.tryParse(basePriceController.text),
                ),
              ),
              const SizedBox(height: 12),
              _buildModernField(
                basePriceController,
                'Giá gốc',
                Icons.payments_outlined,
                keyboardType: TextInputType.number,
              ),
              DropdownButtonFormField<int>(
                initialValue: selectedCategoryId,
                isExpanded: true,
                decoration: _fieldDecoration(
                  'Danh mục',
                  Icons.category_outlined,
                ),
                items: selectableCategories
                    .map(
                      (c) => DropdownMenuItem(
                        value: c.id,
                        child: Text(
                          c.parentName == null ? (c.name ?? '-') : '${c.parentName} › ${c.name}',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (val) => selectedCategoryId = val,
              ),
              const SizedBox(height: 12),
              StatefulBuilder(
                // Sheet có nền trắng (Container) nên ListTile cần Material riêng để hiện hiệu ứng chạm.
                builder: (context, setSheetState) => Material(
                  type: MaterialType.transparency,
                  child: SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Đang bán'),
                    subtitle: Text(
                      onSale ? 'Khách tìm thấy và đặt mua được' : 'Đang ẩn: khách không thấy sản phẩm này',
                    ),
                    value: onSale,
                    onChanged: (value) => setSheetState(() => onSale = value),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 60,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    elevation: 0,
                  ),
                  onPressed: () {
                    final name = nameController.text.trim();
                    final price = double.tryParse(basePriceController.text);
                    if (name.isNotEmpty &&
                        price != null &&
                        selectedCategoryId != null) {
                      final req = ProductRequest(
                        name: name,
                        description: descriptionController.text,
                        basePrice: price,
                        categoryId: selectedCategoryId!,
                        status: onSale ? 1 : 0,
                      );
                      if (item?.id != null) {
                        productCubit.update(item!.id!, req);
                      } else {
                        productCubit.create(req);
                      }
                      Navigator.pop(dialogContext);
                    }
                  },
                  child: const Text(
                    'LƯU SẢN PHẨM',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildModernField(
    TextEditingController controller,
    String label,
    IconData icon, {
    TextInputType? keyboardType,
    int maxLines = 1,
    double bottom = 20,
  }) {
    return Padding(
      padding: EdgeInsets.only(bottom: bottom),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        minLines: 1,
        maxLines: maxLines,
        decoration: _fieldDecoration(label, icon),
      ),
    );
  }

  InputDecoration _fieldDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, size: 20),
      filled: true,
      fillColor: Colors.grey.shade50,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
    );
  }

  int? _matchCategoryId(
    List<CategoryResponse> categories,
    String? categoryName,
  ) {
    if (categoryName == null) return null;
    try {
      return categories.firstWhere((c) => c.name == categoryName).id;
    } catch (_) {
      return null;
    }
  }

  void _confirmDelete(BuildContext context, ProductResponse item) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Xác nhận xóa'),
        content: Text('Xóa "${item.name}" khỏi danh mục?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Hủy'),
          ),
          TextButton(
            onPressed: () {
              context.read<ProductCubit>().remove(item.id!);
              Navigator.pop(ctx);
            },
            child: const Text('Xóa', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/load_state.dart';
import '../../../../core/component/component.dart';
import '../../../../core/navigation/app_router.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/utils/image_file_picker.dart';
import '../../../product_images/domain/product_image.dart';
import '../../../../core/di/injector.dart';
import '../../../../core/enums/app_enums.dart';
import '../../../auth/presentation/session/session_cubit.dart';
import '../../data/models/product_variant_request.dart';
import '../../../product/data/models/product_variant_response.dart';
import '../cubit/admin_product_variant_cubit.dart';

@RoutePage()
class ProductVariantManagementScreen extends StatelessWidget {
  final int productId;
  final String? productName;
  final String? description;
  final double? basePrice;
  final String? categoryName;

  const ProductVariantManagementScreen({
    super.key,
    required this.productId,
    this.productName,
    this.description,
    this.basePrice,
    this.categoryName,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<AdminProductVariantCubit>()..load(productId),
      child: BlocConsumer<AdminProductVariantCubit, AdminProductVariantState>(
        listener: (context, state) {
          // Tải danh sách lỗi khi chưa có dữ liệu đã hiện component lỗi giữa màn; snackbar chỉ cho lỗi thao tác.
          if (state.status.isFailure && !(state.variants.isEmpty && state.loadError != null)) {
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
          return Scaffold(
            backgroundColor: Colors.white,
            appBar: AppBar(
              backgroundColor: Colors.white,
              elevation: 0,
              leading: IconButton(
                icon: const Icon(
                  Icons.arrow_back_ios_new,
                  color: Colors.black,
                  size: 20,
                ),
                onPressed: () => context.router.pop(),
              ),
              title: const Text(
                'CHI TIẾT',
                style: TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                ),
              ),
              actions: [
                IconButton(
                  tooltip: 'Ảnh sản phẩm',
                  onPressed: () => context.router.push(
                    ProductImagesRoute(productId: productId, productName: productName),
                  ),
                  icon: const Icon(Icons.photo_library_outlined, color: Colors.black),
                ),
                IconButton(
                  onPressed: () => _showVariantDialog(context),
                  icon: const Icon(
                    Icons.add_box_rounded,
                    color: Colors.black,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 8),
              ],
            ),
            body:
                BlocBuilder<AdminProductVariantCubit, AdminProductVariantState>(
                  builder: (context, state) {
                    return Column(
                      children: [
                        _buildHeaderCard(),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 16,
                          ),
                          child: Row(
                            children: [
                              const Text(
                                'Biến thể',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade100,
                                  shape: BoxShape.circle,
                                ),
                                child: Text(
                                  state.variants.length.toString(),
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: state.status.isLoading
                              ? const Center(
                                  child: CircularProgressIndicator(
                                    color: Colors.black,
                                  ),
                                )
                              : state.variants.isEmpty && state.loadError != null
                              ? AppFailureView.fromError(
                                  state.loadError!,
                                  compact: true,
                                  onRetry: context.read<AdminProductVariantCubit>().reload,
                                )
                              : state.variants.isEmpty
                              ? _buildEmptyState()
                              : ListView.builder(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 20,
                                  ),
                                  itemCount: state.variants.length,
                                  itemBuilder: (context, index) =>
                                      _buildVariantCard(
                                        context,
                                        state.variants[index],
                                      ),
                                ),
                        ),
                      ],
                    );
                  },
                ),
          );
        },
      ),
    );
  }

  Widget _buildHeaderCard() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF2D3436), Color(0xFF000000)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            categoryName?.toUpperCase() ?? 'DANH MỤC',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.5),
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            productName ?? '-',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 26,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            description ?? '-',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.7),
              fontSize: 14,
            ),
            maxLines: 2,
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              const Icon(Icons.sell_outlined, color: Colors.amber, size: 16),
              const SizedBox(width: 8),
              Text(
                'Từ ${Format.formatCurrency(basePrice)}',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildVariantCard(BuildContext context, ProductVariantResponse item) {
    bool isActive = item.status == 1;
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Row(
        children: [
          _VariantImage(item: item, onChanged: () => context.read<AdminProductVariantCubit>().load(productId)),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.sku ?? 'Không có',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                // Wrap: màu tên dài / "Không hoạt động" trên máy hẹp thì nhãn xuống dòng thay vì tràn.
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    _badge(item.color ?? 'Không Màu', Colors.blueGrey.shade700),
                    _badge(
                      isActive ? 'Hoạt Động' : 'Không hoạt động',
                      isActive ? Colors.green : Colors.redAccent,
                    ),
                  ],
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                Format.formatCurrency(item.price),
                style: const TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 18,
                ),
              ),
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit_outlined, size: 18),
                    onPressed: () => _showVariantDialog(context, item: item),
                  ),
                  if ((getIt<SessionCubit>().session?.role ?? Role.unknown).canDelete)
                    IconButton(
                      icon: const Icon(
                        Icons.delete_outline,
                        size: 18,
                        color: Colors.redAccent,
                      ),
                      onPressed: () => _confirmDelete(context, item),
                    ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _badge(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 14,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Text(
        'Không có biến thể',
        style: TextStyle(color: Colors.grey.shade400, fontSize: 14),
      ),
    );
  }

  // --- Variant Logic ---

  void _showVariantDialog(
    BuildContext context, {
    ProductVariantResponse? item,
  }) {
    final variantCubit = context.read<AdminProductVariantCubit>();
    final colorController = TextEditingController(text: item?.color ?? '');
    final sizeController = TextEditingController(text: item?.size ?? '');
    final skuController = TextEditingController(text: item?.sku ?? '');
    final priceController = TextEditingController(
      text: item?.price?.toStringAsFixed(0) ?? '',
    );
    final statusController = TextEditingController(
      text: item?.status?.toString() ?? '1',
    );

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(ctx).viewInsets.bottom,
          left: 24,
          right: 24,
          top: 32,
        ),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Chi tiết biến thể',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 24),
              _buildField(skuController, 'Mã SKU'),
              Row(
                children: [
                  Expanded(child: _buildField(colorController, 'Màu sắc')),
                  const SizedBox(width: 12),
                  Expanded(child: _buildField(sizeController, 'Kích cỡ')),
                ],
              ),
              _buildField(
                priceController,
                'Giá',
                keyboardType: TextInputType.number,
              ),
              _buildField(
                statusController,
                'Trạng thái (1 Hoạt động/0 Không hoạt động)',
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  onPressed: () {
                    final req = ProductVariantRequest(
                      productId: productId,
                      color: colorController.text,
                      size: sizeController.text,
                      sku: skuController.text,
                      price: double.tryParse(priceController.text) ?? 0,
                      status: int.tryParse(statusController.text) ?? 1,
                    );
                    if (item?.id != null) {
                      variantCubit.update(item!.id!, req);
                    } else {
                      variantCubit.create(req);
                    }
                    Navigator.pop(ctx);
                  },
                  child: const Text(
                    'LƯU BIẾN THỂ',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildField(
    TextEditingController controller,
    String label, {
    TextInputType? keyboardType,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: label,
          filled: true,
          fillColor: Colors.grey.shade50,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context, ProductVariantResponse item) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Xóa biến thể?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Hủy'),
          ),
          TextButton(
            onPressed: () {
              context.read<AdminProductVariantCubit>().remove(item.id!);
              Navigator.pop(ctx);
            },
            child: const Text('Xóa', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}

/// Ảnh của phân loại (hoặc cỡ khi chưa có ảnh); chạm để đổi ảnh.
class _VariantImage extends StatelessWidget {
  const _VariantImage({required this.item, required this.onChanged});

  final ProductVariantResponse item;
  final VoidCallback onChanged;

  Future<void> _change(BuildContext context) async {
    final picked = await getIt<ImageFilePicker>().pick(multiple: false);
    if (picked.isEmpty || !context.mounted || item.id == null) return;
    if (picked.first.tooLarge) {
      AppToast.error(context, 'Ảnh lớn hơn 5MB');
      return;
    }
    final result = await AppAction.run(
      context,
      () => runAction(() => getIt<ProductImageRepository>().uploadVariantImage(item.id!, picked.first)),
      successMessage: 'Đã đổi ảnh phân loại',
    );
    if (result.isSuccess) onChanged();
  }

  @override
  Widget build(BuildContext context) {
    final hasImage = item.imageUrl != null && item.imageUrl!.isNotEmpty;
    return Tooltip(
      message: 'Đổi ảnh phân loại',
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => _change(context),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            hasImage
                ? NetworkThumb(path: item.imageUrl, size: 54, radius: BorderRadius.circular(14))
                : Container(
                    width: 54,
                    height: 54,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade50,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Center(
                      child: Text(
                        item.size ?? '-',
                        style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
                      ),
                    ),
                  ),
            Positioned(
              right: -4,
              bottom: -4,
              child: Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: const Icon(Icons.photo_camera_outlined, size: 12, color: Colors.black54),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

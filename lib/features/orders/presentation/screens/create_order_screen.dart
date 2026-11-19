import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/bloc/load_state.dart';
import '../../../../core/color/app_colors.dart';
import '../../../../core/component/component.dart';
import '../../../../core/di/injector.dart';
import '../../../../core/navigation/app_router.dart';
import '../../../../core/network/app_exception.dart';
import '../../../../core/style/style.dart';
import '../../../../core/utils/formatters.dart';
import '../../../admin/domain/usecases/get_admin_product_variants_use_case.dart';
import '../../../admin/domain/usecases/get_products_use_case.dart';
import '../../../admin/data/models/product_response.dart';
import '../../../customer/domain/entities/customer.dart';
import '../../../customer/domain/usecases/customer_usecases.dart';
import '../../../product/data/models/product_variant_response.dart';
import '../../data/models/create_order_item_request.dart';
import '../../domain/usecases/order_usecases.dart';

/// Một dòng trong đơn đang lập.
class CartLine {
  CartLine(this.variant, this.quantity);

  final ProductVariantResponse variant;
  int quantity;

  double get lineTotal => (variant.price ?? 0) * quantity;
}

/// Lập đơn tại quầy: chọn khách (không bắt buộc), thêm sản phẩm theo biến thể, ghi nhận cách thanh toán.
/// Trả `true` khi tạo xong để danh sách đơn tải lại.
@RoutePage()
class CreateOrderScreen extends StatefulWidget {
  const CreateOrderScreen({super.key});

  @override
  State<CreateOrderScreen> createState() => _CreateOrderScreenState();
}

class _CreateOrderScreenState extends State<CreateOrderScreen> {
  final List<CartLine> _lines = [];
  Customer? _customer;
  bool _paidNow = false;
  bool _saving = false;

  double get _total => _lines.fold(0, (sum, line) => sum + line.lineTotal);

  Future<void> _pickCustomer() async {
    final picked = await showModalBottomSheet<_CustomerChoice>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => const _CustomerPicker(),
    );
    if (picked == null || !mounted) return;
    setState(() => _customer = picked.customer);
  }

  Future<void> _addProduct() async {
    final variant = await showModalBottomSheet<ProductVariantResponse>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => const _VariantPicker(),
    );
    if (variant == null || !mounted) return;
    setState(() {
      final existing = _lines.where((l) => l.variant.id == variant.id).firstOrNull;
      if (existing != null) {
        existing.quantity++;
      } else {
        _lines.add(CartLine(variant, 1));
      }
    });
  }

  Future<void> _submit() async {
    if (_lines.isEmpty || _saving) return;
    setState(() => _saving = true);
    try {
      final order = await getIt<CreateCounterOrderUseCase>()(
        customerId: _customer?.id,
        paymentMethod: 0,
        items: [
          for (final line in _lines)
            CreateOrderItemRequest(productVariantId: line.variant.id!, quantity: line.quantity),
        ],
      );
      // Khách trả tiền ngay tại quầy: ghi nhận thanh toán luôn.
      if (_paidNow && order.id != null) {
        await getIt<UpdateOrderPaymentUseCase>()(order.id!, 'DA_THANH_TOAN');
      }
      if (!mounted) return;
      AppToast.success(context, 'Đã tạo đơn ${order.code ?? ''}'.trim());
      await context.router.maybePop(true);
    } catch (error) {
      if (mounted) AppToast.error(context, AppException.from(error).message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppPage(
      title: 'Tạo đơn mới',
      bottomBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
          decoration: BoxDecoration(color: AppColors.surface, boxShadow: AppShadows.bottomBar),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Tổng cộng', style: AppTextStyles.caption),
                    Text(Format.formatCurrency(_total), style: AppTextStyles.money),
                  ],
                ),
              ),
              AppButton(
                label: 'Tạo đơn',
                icon: Icons.check_rounded,
                loading: _saving,
                onPressed: _lines.isEmpty ? null : _submit,
              ),
            ],
          ),
        ),
      ),
      body: ListView(
        padding: AppSpacing.page,
        children: [
          AppCard(
            onTap: _pickCustomer,
            child: Row(
              children: [
                const Icon(Icons.person_outline_rounded, color: AppColors.primary),
                const Gap(AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Khách hàng', style: AppTextStyles.caption),
                      Text(
                        _customer == null
                            ? 'Khách lẻ (không lưu thông tin)'
                            : [_customer!.title, if ((_customer!.phone ?? '').isNotEmpty) _customer!.phone!]
                                .join(' · '),
                        style: AppTextStyles.bodyMedium,
                      ),
                    ],
                  ),
                ),
                if (_customer != null)
                  IconButton(
                    tooltip: 'Bỏ chọn',
                    onPressed: () => setState(() => _customer = null),
                    icon: const Icon(Icons.close_rounded),
                  )
                else
                  const Icon(Icons.chevron_right_rounded, color: AppColors.inkTertiary),
              ],
            ),
          ),
          const Gap(AppSpacing.md),
          Row(
            children: [
              Expanded(child: Text('Sản phẩm', style: AppTextStyles.subtitle)),
              AppButton.tonal(
                label: 'Thêm sản phẩm',
                icon: Icons.add_rounded,
                size: AppButtonSize.small,
                onPressed: _addProduct,
              ),
            ],
          ),
          const Gap(AppSpacing.xs),
          if (_lines.isEmpty)
            const AppEmptyView(
              title: 'Chưa có sản phẩm',
              message: 'Bấm "Thêm sản phẩm" để chọn sản phẩm và biến thể cần bán.',
              compact: true,
            )
          else
            for (final line in _lines) ...[
              _LineTile(
                line: line,
                onChanged: () => setState(() {}),
                onRemove: () => setState(() => _lines.remove(line)),
              ),
              const Gap(AppSpacing.xs),
            ],
          const Gap(AppSpacing.md),
          AppCard(
            child: SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Khách đã thanh toán tại quầy'),
              subtitle: const Text('Đơn sẽ được ghi nhận đã thanh toán ngay khi tạo.'),
              value: _paidNow,
              onChanged: (value) => setState(() => _paidNow = value),
            ),
          ),
        ],
      ),
    );
  }
}

class _LineTile extends StatelessWidget {
  const _LineTile({required this.line, required this.onChanged, required this.onRemove});

  final CartLine line;
  final VoidCallback onChanged;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final variant = line.variant;
    final label = [
      if ((variant.color ?? '').isNotEmpty) variant.color!,
      if ((variant.size ?? '').isNotEmpty) variant.size!,
    ].join(' · ');
    return AppCard(
      padding: const EdgeInsets.fromLTRB(14, 10, 6, 10),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  variant.productName ?? 'Sản phẩm',
                  style: AppTextStyles.bodyMedium,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                if (label.isNotEmpty) Text(label, style: AppTextStyles.caption),
                Text(Format.formatCurrency(variant.price), style: AppTextStyles.bodySmall),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Giảm',
            onPressed: line.quantity <= 1
                ? null
                : () {
                    line.quantity--;
                    onChanged();
                  },
            icon: const Icon(Icons.remove_circle_outline_rounded),
          ),
          Text('${line.quantity}', style: AppTextStyles.bodyStrong),
          IconButton(
            tooltip: 'Tăng',
            onPressed: () {
              line.quantity++;
              onChanged();
            },
            icon: const Icon(Icons.add_circle_outline_rounded),
          ),
          IconButton(
            tooltip: 'Xoá',
            onPressed: onRemove,
            icon: const Icon(Icons.delete_outline_rounded, color: AppColors.danger),
          ),
        ],
      ),
    );
  }
}

/// Kết quả chọn khách: `customer == null` nghĩa là khách lẻ.
class _CustomerChoice {
  const _CustomerChoice(this.customer);

  final Customer? customer;
}

@injectable
class CustomerPickerCubit extends LoadCubit<List<Customer>> {
  CustomerPickerCubit(this._customers);

  final GetCustomers _customers;

  @override
  Future<void> load() => guard(_customers.call);
}

class _CustomerPicker extends StatelessWidget {
  const _CustomerPicker();

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<CustomerPickerCubit>()..load(),
      child: const _CustomerPickerBody(),
    );
  }
}

class _CustomerPickerBody extends StatefulWidget {
  const _CustomerPickerBody();

  @override
  State<_CustomerPickerBody> createState() => _CustomerPickerBodyState();
}

class _CustomerPickerBodyState extends State<_CustomerPickerBody> {
  String _query = '';

  bool _matches(Customer c) {
    final q = _query.trim().toLowerCase();
    return q.isEmpty || c.fullName.toLowerCase().contains(q) || (c.phone ?? '').contains(q);
  }

  Future<void> _create() async {
    final created = await context.router.root.push<bool>(CustomerFormRoute());
    if (created == true && mounted) context.read<CustomerPickerCubit>().load();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.75,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 8, 4),
            child: Row(
              children: [
                Expanded(child: Text('Chọn khách hàng', style: AppTextStyles.title)),
                IconButton(onPressed: () => Navigator.of(context).pop(), icon: const Icon(Icons.close_rounded)),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: TextField(
              onChanged: (value) => setState(() => _query = value),
              decoration: InputDecoration(
                hintText: 'Tìm theo tên hoặc số điện thoại',
                prefixIcon: const Icon(Icons.search_rounded),
                filled: true,
                fillColor: AppColors.surfaceSunk,
                border: OutlineInputBorder(borderRadius: AppRadius.smAll, borderSide: BorderSide.none),
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.person_off_outlined),
            title: const Text('Khách lẻ (không lưu thông tin)'),
            onTap: () => Navigator.of(context).pop(const _CustomerChoice(null)),
          ),
          ListTile(
            leading: const Icon(Icons.person_add_alt_1_rounded, color: AppColors.primary),
            title: const Text('Thêm khách mới'),
            onTap: _create,
          ),
          const Divider(height: 1),
          Expanded(
            child: BlocBuilder<CustomerPickerCubit, LoadState<List<Customer>>>(
              builder: (context, state) => LoadStateView<List<Customer>>(
                state: state,
                onRetry: context.read<CustomerPickerCubit>().load,
                builder: (context, customers) {
                  final visible = customers.where(_matches).toList();
                  if (visible.isEmpty) {
                    return const Center(child: Text('Không tìm thấy khách hàng'));
                  }
                  return ListView.builder(
                    itemCount: visible.length,
                    itemBuilder: (context, index) {
                      final c = visible[index];
                      return ListTile(
                        leading: CircleAvatar(
                          backgroundColor: AppColors.primarySoft,
                          child: Text(Fmt.initials(c.title), style: AppTextStyles.bodyStrong.colored(AppColors.primary)),
                        ),
                        title: Text(c.title),
                        subtitle: Text(c.phone ?? ''),
                        onTap: () => Navigator.of(context).pop(_CustomerChoice(c)),
                      );
                    },
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

@injectable
class VariantPickerCubit extends LoadCubit<List<ProductResponse>> {
  VariantPickerCubit(this._products, this._variants);

  final GetProductsUseCase _products;
  final GetAdminProductVariantsUseCase _variants;

  @override
  Future<void> load() => guard(_products.call);

  Future<List<ProductVariantResponse>> variantsOf(int productId) => _variants(productId);
}

/// Chọn sản phẩm của cửa hàng rồi chọn biến thể (màu / cỡ) cần bán.
class _VariantPicker extends StatelessWidget {
  const _VariantPicker();

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<VariantPickerCubit>()..load(),
      child: const _VariantPickerBody(),
    );
  }
}

class _VariantPickerBody extends StatefulWidget {
  const _VariantPickerBody();

  @override
  State<_VariantPickerBody> createState() => _VariantPickerBodyState();
}

class _VariantPickerBodyState extends State<_VariantPickerBody> {
  String _query = '';
  ProductResponse? _product;
  List<ProductVariantResponse>? _variants;
  String? _error;

  Future<void> _open(ProductResponse product) async {
    setState(() {
      _product = product;
      _variants = null;
      _error = null;
    });
    try {
      final variants = await context.read<VariantPickerCubit>().variantsOf(product.id!);
      if (mounted) setState(() => _variants = variants);
    } catch (error) {
      if (mounted) setState(() => _error = AppException.from(error).message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final product = _product;
    return SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.75,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 12, 8, 4),
            child: Row(
              children: [
                if (product != null)
                  IconButton(
                    onPressed: () => setState(() => _product = null),
                    icon: const Icon(Icons.arrow_back_rounded),
                  )
                else
                  const Gap(12),
                Expanded(
                  child: Text(product?.name ?? 'Chọn sản phẩm', style: AppTextStyles.title, maxLines: 1),
                ),
                IconButton(onPressed: () => Navigator.of(context).pop(), icon: const Icon(Icons.close_rounded)),
              ],
            ),
          ),
          if (product == null) ...[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: TextField(
                onChanged: (value) => setState(() => _query = value),
                decoration: InputDecoration(
                  hintText: 'Tìm sản phẩm',
                  prefixIcon: const Icon(Icons.search_rounded),
                  filled: true,
                  fillColor: AppColors.surfaceSunk,
                  border: OutlineInputBorder(borderRadius: AppRadius.smAll, borderSide: BorderSide.none),
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
            Expanded(
              child: BlocBuilder<VariantPickerCubit, LoadState<List<ProductResponse>>>(
                builder: (context, state) => LoadStateView<List<ProductResponse>>(
                  state: state,
                  onRetry: context.read<VariantPickerCubit>().load,
                  builder: (context, products) {
                    final q = _query.trim().toLowerCase();
                    final visible = products
                        .where((p) => q.isEmpty || (p.name ?? '').toLowerCase().contains(q))
                        .toList();
                    if (visible.isEmpty) return const Center(child: Text('Không có sản phẩm'));
                    return ListView.builder(
                      itemCount: visible.length,
                      itemBuilder: (context, index) => ListTile(
                        title: Text(visible[index].name ?? '-'),
                        subtitle: Text(visible[index].categoryName ?? ''),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => _open(visible[index]),
                      ),
                    );
                  },
                ),
              ),
            ),
          ] else
            Expanded(
              child: _error != null
                  ? AppFailureView(message: _error!, onRetry: () => _open(product))
                  : _variants == null
                      ? const AppLoadingView()
                      : _variants!.isEmpty
                          ? const Center(child: Text('Sản phẩm chưa có biến thể để bán'))
                          : ListView.builder(
                              itemCount: _variants!.length,
                              itemBuilder: (context, index) {
                                final v = _variants![index];
                                final label = [
                                  if ((v.color ?? '').isNotEmpty) v.color!,
                                  if ((v.size ?? '').isNotEmpty) v.size!,
                                ].join(' · ');
                                return ListTile(
                                  title: Text(label.isEmpty ? (v.sku ?? 'Biến thể') : label, style: AppTextStyles.body,),
                                  subtitle: Text(v.sku ?? ''),
                                  trailing: Text(Format.formatCurrency(v.price), style: AppTextStyles.bodyStrong),
                                  onTap: () => Navigator.of(context).pop(v),
                                );
                              },
                            ),
            ),
        ],
      ),
    );
  }
}

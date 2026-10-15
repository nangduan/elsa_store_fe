import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/bloc/load_state.dart';
import '../../../core/color/app_colors.dart';
import '../../../core/color/status_colors.dart';
import '../../../core/component/component.dart';
import '../../../core/di/injector.dart';
import '../../../core/style/style.dart';
import '../../../core/utils/formatters.dart';
import '../domain/entities/promotion.dart';
import 'promotion_cubits.dart';
import 'widgets/product_multi_picker.dart';

/// Tạo / sửa khuyến mãi. Chọn kiểu áp dụng trước: giảm giá sản phẩm (chọn sản phẩm), giảm cả đơn, hoặc mã giảm giá.
@RoutePage()
class PromotionFormScreen extends StatelessWidget {
  const PromotionFormScreen({super.key, this.promotion});

  /// `null` = tạo mới.
  final Promotion? promotion;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<PromotionFormCubit>()..load(),
      child: _PromotionForm(promotion: promotion),
    );
  }
}

class _PromotionForm extends StatefulWidget {
  const _PromotionForm({this.promotion});

  final Promotion? promotion;

  @override
  State<_PromotionForm> createState() => _PromotionFormState();
}

class _PromotionFormState extends State<_PromotionForm> {
  late final PromotionDraft _initial = widget.promotion == null
      ? const PromotionDraft(name: '', kind: PromotionKind.percent, value: 0, scope: PromotionScope.products)
      : PromotionDraft.from(widget.promotion!);

  late final _name = TextEditingController(text: _initial.name);
  late final _description = TextEditingController(text: _initial.description);
  late final _value = TextEditingController(text: _initial.value == 0 ? '' : _initial.value.round().toString());
  late final _coupon = TextEditingController(text: _initial.couponCode);
  late final _minOrder = TextEditingController(
    text: _initial.minOrderValue == null || _initial.minOrderValue == 0 ? '' : _initial.minOrderValue!.round().toString(),
  );

  late PromotionKind _kind = _initial.kind;
  late PromotionScope _scope = _initial.scope;
  late DateTime? _start = _initial.startDate;
  late DateTime? _end = _initial.endDate;
  late bool _enabled = _initial.enabled;
  late Set<int> _productIds = {..._initial.productIds};
  bool _saving = false;

  @override
  void dispose() {
    for (final c in [_name, _description, _value, _coupon, _minOrder]) {
      c.dispose();
    }
    super.dispose();
  }

  PromotionDraft get _draft => PromotionDraft(
        name: _name.text,
        description: _description.text,
        kind: _kind,
        value: double.tryParse(_value.text.trim()) ?? 0,
        scope: _scope,
        startDate: _start,
        endDate: _end,
        enabled: _enabled,
        couponCode: _coupon.text,
        minOrderValue: double.tryParse(_minOrder.text.trim()),
        productIds: _productIds,
      );

  Future<void> _pickDate({required bool start}) async {
    final now = DateTime.now();
    final current = start ? _start : _end;
    final picked = await showDatePicker(
      context: context,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 3),
      initialDate: current ?? (start ? now : (_start ?? now)),
      helpText: start ? 'Ngày bắt đầu' : 'Ngày kết thúc',
    );
    if (picked != null) setState(() => start ? _start = picked : _end = picked);
  }

  Future<void> _pickProducts(List<ProductOption> products) async {
    final picked = await ProductMultiPicker.show(context, products: products, selected: _productIds);
    if (picked != null) setState(() => _productIds = picked);
  }

  Future<void> _save() async {
    final draft = _draft;
    final error = draft.error;
    if (error != null) {
      AppToast.error(context, error);
      return;
    }
    setState(() => _saving = true);
    final result = await AppAction.run(
      context,
      () => context.read<PromotionFormCubit>().save(draft, id: widget.promotion?.id),
      successMessage: widget.promotion == null ? 'Đã tạo khuyến mãi' : 'Đã lưu khuyến mãi',
    );
    if (!mounted) return;
    setState(() => _saving = false);
    if (result.isSuccess) context.router.maybePop(true);
  }

  @override
  Widget build(BuildContext context) {
    final digits = [FilteringTextInputFormatter.digitsOnly];
    return AppPage(
      title: widget.promotion == null ? 'Khuyến mãi mới' : 'Sửa khuyến mãi',
      bottomBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.sm, AppSpacing.md, AppSpacing.sm),
          child: AppButton(
            label: 'Lưu khuyến mãi',
            icon: Icons.check_rounded,
            expand: true,
            loading: _saving,
            onPressed: _saving ? null : _save,
          ),
        ),
      ),
      body: ListView(
        padding: AppSpacing.page,
        children: [
          AppTextField(label: 'Tên khuyến mãi', hint: 'Ví dụ: Sale giày cuối tuần', controller: _name, maxLength: 200),
          const Gap(AppSpacing.sm),
          AppTextField(label: 'Mô tả (không bắt buộc)', controller: _description, maxLines: 2),
          const Gap(AppSpacing.md),
          Text('Mức giảm', style: AppTextStyles.subtitle),
          const Gap(AppSpacing.xs),
          SegmentedButton<PromotionKind>(
            segments: [
              for (final kind in PromotionKind.values) ButtonSegment(value: kind, label: Text(kind.label)),
            ],
            selected: {_kind},
            onSelectionChanged: (value) => setState(() => _kind = value.first),
          ),
          const Gap(AppSpacing.sm),
          AppTextField(
            label: _kind == PromotionKind.percent ? 'Giảm bao nhiêu phần trăm' : 'Giảm bao nhiêu tiền (đ)',
            controller: _value,
            keyboardType: TextInputType.number,
            inputFormatters: digits,
            prefixIcon: _kind == PromotionKind.percent ? Icons.percent_rounded : Icons.payments_outlined,
          ),
          const Gap(AppSpacing.md),
          Text('Áp dụng cho', style: AppTextStyles.subtitle),
          const Gap(AppSpacing.xs),
          for (final scope in PromotionScope.values) ...[
            _ScopeOption(
              scope: scope,
              selected: _scope == scope,
              onTap: () => setState(() => _scope = scope),
            ),
            const Gap(AppSpacing.xs),
          ],
          if (_scope == PromotionScope.coupon) ...[
            const Gap(AppSpacing.xs),
            AppTextField(
              label: 'Mã giảm giá',
              hint: 'Ví dụ: GIAM50K',
              controller: _coupon,
              prefixIcon: Icons.confirmation_number_outlined,
              maxLength: 30,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[A-Za-z0-9_-]')),
                TextInputFormatter.withFunction((_, value) => value.copyWith(text: value.text.toUpperCase())),
              ],
            ),
          ],
          if (_scope != PromotionScope.products) ...[
            const Gap(AppSpacing.xs),
            AppTextField(
              label: 'Giá trị đơn tối thiểu (đ, không bắt buộc)',
              controller: _minOrder,
              keyboardType: TextInputType.number,
              inputFormatters: digits,
              prefixIcon: Icons.shopping_cart_checkout_rounded,
            ),
          ],
          if (_scope != PromotionScope.order) ...[
            const Gap(AppSpacing.sm),
            BlocBuilder<PromotionFormCubit, LoadState<List<ProductOption>>>(
              builder: (context, state) => _ProductsSection(
                state: state,
                selected: _productIds,
                required: _scope == PromotionScope.products,
                onPick: () => _pickProducts(state.data ?? const []),
                onRetry: context.read<PromotionFormCubit>().load,
              ),
            ),
          ],
          const Gap(AppSpacing.md),
          Text('Thời gian', style: AppTextStyles.subtitle),
          const Gap(AppSpacing.xs),
          Row(
            children: [
              Expanded(
                child: _DateField(
                  label: 'Bắt đầu',
                  value: _start,
                  onTap: () => _pickDate(start: true),
                  onClear: () => setState(() => _start = null),
                ),
              ),
              const Gap(AppSpacing.sm),
              Expanded(
                child: _DateField(
                  label: 'Kết thúc',
                  value: _end,
                  onTap: () => _pickDate(start: false),
                  onClear: () => setState(() => _end = null),
                ),
              ),
            ],
          ),
          const Gap(AppSpacing.xxs),
          Text('Để trống = không giới hạn. Ngày tính theo giờ Việt Nam, áp dụng cả ngày bắt đầu và kết thúc.',
              style: AppTextStyles.caption),
          const Gap(AppSpacing.sm),
          AppCard(
            padding: EdgeInsets.zero,
            child: SwitchListTile(
              value: _enabled,
              onChanged: (value) => setState(() => _enabled = value),
              title: const Text('Đang bật'),
              subtitle: const Text('Tắt để tạm dừng mà không phải xoá khuyến mãi'),
            ),
          ),
          if (_scope == PromotionScope.coupon) ...[
            const Gap(AppSpacing.sm),
            const NoticeBanner(
              text: 'Mỗi đơn dùng được một mã. Khi khách nhập mã, mã thay cho khoản giảm cả đơn tự động (không cộng dồn); '
                  'giảm giá sản phẩm vẫn giữ nguyên.',
            ),
          ],
        ],
      ),
    );
  }
}

class _ScopeOption extends StatelessWidget {
  const _ScopeOption({required this.scope, required this.selected, required this.onTap});

  final PromotionScope scope;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      borderColor: selected ? AppColors.primary : null,
      color: selected ? AppColors.primarySoft : null,
      child: Row(
        children: [
          Icon(
            selected ? Icons.radio_button_checked_rounded : Icons.radio_button_unchecked_rounded,
            color: selected ? AppColors.primary : AppColors.inkTertiary,
          ),
          const Gap(AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(scope.label, style: AppTextStyles.bodyStrong),
                Text(scope.description, style: AppTextStyles.caption),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProductsSection extends StatelessWidget {
  const _ProductsSection({
    required this.state,
    required this.selected,
    required this.required,
    required this.onPick,
    required this.onRetry,
  });

  final LoadState<List<ProductOption>> state;
  final Set<int> selected;

  /// Giảm giá sản phẩm bắt buộc chọn; mã giảm giá không chọn = mọi sản phẩm.
  final bool required;
  final VoidCallback onPick;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    final products = state.data;
    final chosen = products == null ? const <ProductOption>[] : products.where((p) => selected.contains(p.id)).toList();
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  selected.isEmpty
                      ? (required ? 'Chưa chọn sản phẩm' : 'Áp dụng cho mọi sản phẩm')
                      : 'Đã chọn ${selected.length} sản phẩm',
                  style: AppTextStyles.bodyStrong.colored(
                    selected.isEmpty && required ? AppColors.danger : AppColors.ink,
                  ),
                ),
              ),
              AppButton.text(
                label: selected.isEmpty ? 'Chọn sản phẩm' : 'Đổi',
                icon: Icons.checklist_rounded,
                onPressed: products == null ? null : onPick,
              ),
            ],
          ),
          if (state.isFailure)
            AppFailureView.fromState(state, onRetry: onRetry, compact: true)
          else if (products == null)
            const Padding(
              padding: EdgeInsets.all(AppSpacing.sm),
              child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
            )
          else if (chosen.isNotEmpty) ...[
            const Gap(AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xxs,
              children: [
                for (final p in chosen.take(8)) StatusBadge(label: p.name, tone: StatusTone.neutral),
                if (chosen.length > 8) StatusBadge(label: '+${chosen.length - 8}', tone: StatusTone.neutral),
              ],
            ),
          ],
          if (!required && selected.isEmpty)
            Text('Chọn sản phẩm nếu chỉ muốn mã dùng cho một số sản phẩm.', style: AppTextStyles.caption),
        ],
      ),
    );
  }
}

class _DateField extends StatelessWidget {
  const _DateField({required this.label, required this.value, required this.onTap, required this.onClear});

  final String label;
  final DateTime? value;
  final VoidCallback onTap;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: AppTextStyles.caption),
                Text(value == null ? 'Không giới hạn' : Fmt.date(value), style: AppTextStyles.bodyMedium),
              ],
            ),
          ),
          if (value != null)
            IconButton(
              tooltip: 'Bỏ ngày',
              visualDensity: VisualDensity.compact,
              icon: const Icon(Icons.close_rounded, size: 18),
              onPressed: onClear,
            )
          else
            const Padding(
              padding: EdgeInsets.all(8),
              child: Icon(Icons.event_rounded, size: 18, color: AppColors.inkTertiary),
            ),
        ],
      ),
    );
  }
}

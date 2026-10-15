import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/bloc/load_state.dart';
import '../../../core/color/app_colors.dart';
import '../../../core/color/status_colors.dart';
import '../../../core/component/component.dart';
import '../../../core/di/injector.dart';
import '../../../core/navigation/app_router.dart';
import '../../../core/style/style.dart';
import '../../../core/utils/formatters.dart';
import '../domain/entities/inventory.dart';
import 'purchase_editor_cubit.dart';
import 'widgets/variant_picker_sheet.dart';

/// Tạo hoặc sửa phiếu nhập nháp. Lưu xong phiếu vẫn là nháp — tồn kho chỉ đổi khi bấm "Nhập kho" ở màn chi tiết.
@RoutePage()
class PurchaseOrderEditorScreen extends StatelessWidget {
  const PurchaseOrderEditorScreen({super.key, this.purchaseOrderId});

  /// `null` = tạo phiếu mới.
  final int? purchaseOrderId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<PurchaseEditorCubit>().init(id: purchaseOrderId)..load(),
      child: const _EditorView(),
    );
  }
}

class _EditorView extends StatelessWidget {
  const _EditorView();

  Future<void> _pickSupplier(BuildContext context, PurchaseEditorState state) async {
    final cubit = context.read<PurchaseEditorCubit>();
    final picked = await AppDialogs.choose<int>(
      context,
      title: 'Nhà cung cấp',
      choices: [
        const AppChoice(value: -1, label: 'Không ghi nhà cung cấp', icon: Icons.remove_circle_outline_rounded),
        for (final s in state.suppliers)
          AppChoice(value: s.id, label: s.name, description: s.phone, icon: Icons.local_shipping_outlined),
      ],
    );
    if (picked != null) cubit.selectSupplier(picked == -1 ? null : picked);
  }

  Future<void> _addItem(BuildContext context, PurchaseEditorState state) async {
    final cubit = context.read<PurchaseEditorCubit>();
    final item = await VariantPickerSheet.show(context, selected: {for (final l in state.lines) l.variantId});
    if (item != null) cubit.addItem(item);
  }

  Future<void> _save(BuildContext context) async {
    final cubit = context.read<PurchaseEditorCubit>();
    final result = await AppAction.run(context, cubit.save, successMessage: 'Đã lưu phiếu nháp');
    if (!result.isSuccess || !context.mounted) return;
    if (cubit.editing) {
      context.router.maybePop(true);
    } else {
      context.router.replace(PurchaseOrderDetailRoute(purchaseOrderId: result.value!.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<PurchaseEditorCubit>();
    return BlocBuilder<PurchaseEditorCubit, PurchaseEditorState>(
      builder: (context, state) {
        return AppPage(
          title: cubit.editing ? 'Sửa phiếu nhập' : 'Phiếu nhập mới',
          bottomBar: state.status != ViewStatus.success
              ? null
              : SafeArea(
                  top: false,
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.sm, AppSpacing.md, AppSpacing.sm),
                    decoration: const BoxDecoration(
                      color: AppColors.surface,
                      border: Border(top: BorderSide(color: AppColors.lineSoft)),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('${Fmt.number(state.draft.totalQuantity)} sản phẩm', style: AppTextStyles.caption),
                              Text(Fmt.money(state.draft.total), style: AppTextStyles.money.colored(AppColors.primary)),
                            ],
                          ),
                        ),
                        AppButton(
                          label: 'Lưu phiếu nháp',
                          icon: Icons.save_outlined,
                          loading: state.saving,
                          onPressed: state.canSave ? () => _save(context) : null,
                        ),
                      ],
                    ),
                  ),
                ),
          body: switch (state.status) {
            ViewStatus.failure => AppFailureView(message: state.error ?? '', onRetry: cubit.load),
            ViewStatus.success => ListView(
                padding: AppSpacing.page,
                children: [
                  AppCard(
                    onTap: () => _pickSupplier(context, state),
                    child: Row(
                      children: [
                        const Icon(Icons.local_shipping_outlined, color: AppColors.primary),
                        const Gap(AppSpacing.sm),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Nhà cung cấp', style: AppTextStyles.caption),
                              Text(state.supplier?.name ?? 'Không ghi nhà cung cấp', style: AppTextStyles.bodyStrong),
                            ],
                          ),
                        ),
                        const Icon(Icons.chevron_right_rounded, color: AppColors.inkTertiary),
                      ],
                    ),
                  ),
                  if (state.suppliers.isEmpty) ...[
                    const Gap(AppSpacing.xs),
                    const NoticeBanner(
                      text: 'Cửa hàng chưa có nhà cung cấp nào. Có thể thêm ở mục Nhà cung cấp (không bắt buộc).',
                      tone: StatusTone.neutral,
                    ),
                  ],
                  const Gap(AppSpacing.md),
                  Row(
                    children: [
                      Expanded(child: Text('Hàng nhập (${state.lines.length})', style: AppTextStyles.subtitle)),
                      AppButton.text(
                        label: 'Thêm sản phẩm',
                        icon: Icons.add_rounded,
                        onPressed: () => _addItem(context, state),
                      ),
                    ],
                  ),
                  const Gap(AppSpacing.xs),
                  if (state.lines.isEmpty)
                    AppCard(
                      onTap: () => _addItem(context, state),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
                        child: Column(
                          children: [
                            const Icon(Icons.add_shopping_cart_rounded, size: 36, color: AppColors.inkTertiary),
                            const Gap(AppSpacing.xs),
                            Text('Chạm để chọn sản phẩm cần nhập', style: AppTextStyles.bodySmall),
                          ],
                        ),
                      ),
                    )
                  else
                    for (final line in state.lines) ...[
                      _LineEditor(key: ValueKey(line.variantId), line: line),
                      const Gap(AppSpacing.xs),
                    ],
                  const Gap(AppSpacing.md),
                  _NoteField(initial: state.note, onChanged: cubit.setNote),
                  const Gap(AppSpacing.sm),
                  const NoticeBanner(
                    text: 'Lưu xong phiếu vẫn là nháp, chưa cộng kho. Mở phiếu và bấm "Nhập kho" khi đã nhận đủ hàng.',
                  ),
                ],
              ),
            _ => const AppLoadingView(),
          },
        );
      },
    );
  }
}

class _NoteField extends StatefulWidget {
  const _NoteField({required this.initial, required this.onChanged});

  final String initial;
  final ValueChanged<String> onChanged;

  @override
  State<_NoteField> createState() => _NoteFieldState();
}

class _NoteFieldState extends State<_NoteField> {
  late final _controller = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AppTextField(
        label: 'Ghi chú',
        hint: 'Số hoá đơn, đợt hàng…',
        controller: _controller,
        maxLines: 2,
        maxLength: 500,
        prefixIcon: Icons.sticky_note_2_outlined,
        onChanged: widget.onChanged,
      );
}

/// Một dòng hàng: số lượng và giá nhập sửa trực tiếp; giá nhập gợi ý là giá vốn hiện tại.
class _LineEditor extends StatefulWidget {
  const _LineEditor({super.key, required this.line});

  final PurchaseLine line;

  @override
  State<_LineEditor> createState() => _LineEditorState();
}

class _LineEditorState extends State<_LineEditor> {
  late final _quantity = TextEditingController(text: '${widget.line.quantity}');
  late final _price = TextEditingController(text: widget.line.unitPrice.round().toString());

  @override
  void didUpdateWidget(covariant _LineEditor oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Chọn lại cùng biến thể ở sheet thì số lượng tăng từ ngoài — đồng bộ ô nhập.
    final quantity = '${widget.line.quantity}';
    if (int.tryParse(_quantity.text) != widget.line.quantity) _quantity.text = quantity;
  }

  @override
  void dispose() {
    _quantity.dispose();
    _price.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<PurchaseEditorCubit>();
    final line = widget.line;
    final digits = [FilteringTextInputFormatter.digitsOnly];
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              NetworkThumb(path: line.imageUrl, size: 44),
              const Gap(AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(line.productName, style: AppTextStyles.bodyStrong, maxLines: 1, overflow: TextOverflow.ellipsis),
                    Text(
                      [
                        if (line.options.isNotEmpty) line.options,
                        line.currentStock == null ? 'Chưa theo dõi kho' : 'Đang tồn ${Fmt.number(line.currentStock)}',
                        if (line.costPrice != null) 'giá vốn ${Fmt.money(line.costPrice)}',
                      ].join(' · '),
                      style: AppTextStyles.caption,
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Bỏ dòng này',
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.close_rounded, color: AppColors.inkTertiary),
                onPressed: () => cubit.remove(line.variantId),
              ),
            ],
          ),
          const Gap(AppSpacing.xs),
          Row(
            children: [
              Expanded(
                child: AppTextField(
                  label: 'Số lượng',
                  controller: _quantity,
                  keyboardType: TextInputType.number,
                  inputFormatters: digits,
                  onChanged: (v) => cubit.setQuantity(line.variantId, int.tryParse(v) ?? 0),
                ),
              ),
              const Gap(AppSpacing.sm),
              Expanded(
                flex: 2,
                child: AppTextField(
                  label: 'Giá nhập (đ)',
                  controller: _price,
                  keyboardType: TextInputType.number,
                  inputFormatters: digits,
                  onChanged: (v) => cubit.setUnitPrice(line.variantId, (int.tryParse(v) ?? 0).toDouble()),
                ),
              ),
            ],
          ),
          const Gap(AppSpacing.xxs),
          Align(
            alignment: Alignment.centerRight,
            child: Text('Thành tiền ${Fmt.money(line.lineTotal)}', style: AppTextStyles.bodySmall),
          ),
        ],
      ),
    );
  }
}

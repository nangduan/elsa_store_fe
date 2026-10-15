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
import '../domain/return_request.dart';
import 'return_cubits.dart';
import 'widgets/return_tile.dart';

/// Chi tiết yêu cầu trả hàng và các nút theo người xem (BE gửi sẵn `allowedActions`): khách huỷ khi còn chờ duyệt; cửa
/// hàng duyệt / từ chối (kèm lý do); chủ / quản lý xác nhận đã nhận hàng và hoàn tiền.
@RoutePage()
class ReturnDetailScreen extends StatelessWidget {
  const ReturnDetailScreen({super.key, @PathParam('id') required this.id});

  final int id;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<ReturnDetailCubit>().init(id)..load(),
      child: const _DetailView(),
    );
  }
}

class _DetailView extends StatelessWidget {
  const _DetailView();

  Future<void> _cancel(BuildContext context) async {
    final ok = await AppDialogs.confirm(
      context,
      title: 'Huỷ yêu cầu trả hàng?',
      message: 'Bạn vẫn gửi lại được yêu cầu khác nếu còn trong hạn.',
      destructive: true,
    );
    if (ok && context.mounted) {
      await AppAction.run(context, () => context.read<ReturnDetailCubit>().cancel(), successMessage: 'Đã huỷ yêu cầu');
    }
  }

  Future<void> _approve(BuildContext context) async {
    final note = await _NoteSheet.show(
      context,
      title: 'Duyệt yêu cầu trả hàng',
      label: 'Nhắn khách cách gửi hàng (không bắt buộc)',
      hint: 'Ví dụ: gửi về 1 Nguyễn Huệ, Q1, ghi mã yêu cầu trên gói hàng',
      action: 'Duyệt',
      required: false,
    );
    if (note == null || !context.mounted) return;
    await AppAction.run(context, () => context.read<ReturnDetailCubit>().approve(note), successMessage: 'Đã duyệt');
  }

  Future<void> _reject(BuildContext context) async {
    final note = await _NoteSheet.show(
      context,
      title: 'Từ chối trả hàng',
      label: 'Lý do từ chối (khách sẽ thấy)',
      hint: 'Ví dụ: sản phẩm đã qua sử dụng',
      action: 'Từ chối',
      required: true,
      destructive: true,
    );
    if (note == null || !context.mounted) return;
    await AppAction.run(context, () => context.read<ReturnDetailCubit>().reject(note), successMessage: 'Đã từ chối');
  }

  Future<void> _refund(BuildContext context, ReturnRequest request) async {
    final input = await AppDialogs.sheet<({double amount, String note})>(
      context,
      title: 'Đã nhận hàng và hoàn tiền',
      builder: (_) => _RefundForm(suggested: request.suggestedRefund ?? 0),
    );
    if (input == null || !context.mounted) return;
    await AppAction.run(
      context,
      () => context.read<ReturnDetailCubit>().refund(amount: input.amount, note: input.note),
      successMessage: 'Đã ghi nhận hoàn tiền, hàng đã về kho',
    );
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ReturnDetailCubit>();
    return BlocBuilder<ReturnDetailCubit, LoadState<ReturnRequest>>(
      builder: (context, state) => AppPage(
        title: state.data?.code ?? 'Yêu cầu trả hàng',
        body: LoadStateView<ReturnRequest>(
          state: state,
          onRetry: cubit.load,
          builder: (context, r) => RefreshIndicator(
            onRefresh: cubit.load,
            child: ListView(
              padding: AppSpacing.page,
              children: [
                Align(alignment: Alignment.centerLeft, child: ReturnStatusBadge(r.status)),
                if ((r.storeNote ?? '').isNotEmpty) ...[
                  const Gap(AppSpacing.sm),
                  NoticeBanner(
                    text: 'Cửa hàng: ${r.storeNote}',
                    icon: r.status == ReturnStatus.rejected ? Icons.block_rounded : Icons.storefront_outlined,
                    tone: r.status == ReturnStatus.rejected ? StatusTone.danger : StatusTone.info,
                  ),
                ],
                const Gap(AppSpacing.md),
                AppCard(
                  child: Column(
                    children: [
                      InkWell(
                        onTap: () => context.router.push(OrderDetailRoute(orderId: r.orderId)),
                        child: InfoRow(
                          label: 'Đơn hàng',
                          value: '${r.orderCode ?? '#${r.orderId}'}  ›',
                          icon: Icons.receipt_long_outlined,
                        ),
                      ),
                      InfoRow(label: 'Cửa hàng', value: r.storeName, icon: Icons.storefront_outlined),
                      InfoRow(label: 'Khách hàng', value: r.customerName, icon: Icons.person_outline_rounded),
                      InfoRow(label: 'Điện thoại', value: r.customerPhone, icon: Icons.phone_outlined),
                      InfoRow(label: 'Lý do', value: r.reason, icon: Icons.help_outline_rounded),
                      if ((r.note ?? '').isNotEmpty) InfoRow(label: 'Mô tả', value: r.note, icon: Icons.notes_rounded),
                      InfoRow(
                        label: 'Gửi lúc',
                        value: r.createdAt == null ? null : Fmt.dateTime(r.createdAt!),
                        icon: Icons.schedule_rounded,
                      ),
                      if (r.decidedAt != null)
                        InfoRow(
                          label: 'Xử lý lúc',
                          value: [Fmt.dateTime(r.decidedAt!), if (r.decidedByName != null) r.decidedByName!].join(' · '),
                          icon: Icons.how_to_reg_outlined,
                        ),
                      if (r.refundedAt != null)
                        InfoRow(label: 'Hoàn tiền lúc', value: Fmt.dateTime(r.refundedAt!), icon: Icons.payments_outlined),
                    ],
                  ),
                ),
                const Gap(AppSpacing.md),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Sản phẩm trả', style: AppTextStyles.subtitle),
                      const Gap(AppSpacing.xs),
                      for (final line in r.items)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Row(
                            children: [
                              NetworkThumb(path: line.imageUrl, size: 48),
                              const Gap(AppSpacing.sm),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(line.productName ?? '-', style: AppTextStyles.bodyMedium),
                                    Text(
                                      [if (line.options != null) line.options!, 'SL ${line.quantity}'].join(' · '),
                                      style: AppTextStyles.caption,
                                    ),
                                  ],
                                ),
                              ),
                              Text(Fmt.money(line.lineRefund), style: AppTextStyles.bodyStrong),
                            ],
                          ),
                        ),
                      const Divider(height: 24),
                      _MoneyRow(label: 'Dự kiến hoàn (không gồm phí giao)', value: Fmt.money(r.suggestedRefund)),
                      if (r.refundAmount != null)
                        _MoneyRow(label: 'Đã hoàn', value: Fmt.money(r.refundAmount), strong: true),
                    ],
                  ),
                ),
                const Gap(AppSpacing.lg),
                if (r.can(ReturnAction.refund)) ...[
                  AppButton(
                    label: 'Đã nhận hàng và hoàn tiền',
                    icon: Icons.payments_outlined,
                    expand: true,
                    onPressed: () => _refund(context, r),
                  ),
                  const Gap(AppSpacing.xs),
                ],
                if (r.can(ReturnAction.approve)) ...[
                  AppButton.secondary(
                    label: 'Duyệt yêu cầu',
                    icon: Icons.check_rounded,
                    expand: true,
                    onPressed: () => _approve(context),
                  ),
                  const Gap(AppSpacing.xs),
                ],
                if (r.can(ReturnAction.reject)) ...[
                  AppButton(
                    label: 'Từ chối',
                    variant: AppButtonVariant.dangerOutline,
                    expand: true,
                    onPressed: () => _reject(context),
                  ),
                  const Gap(AppSpacing.xs),
                ],
                if (r.can(ReturnAction.cancel))
                  AppButton(
                    label: 'Huỷ yêu cầu',
                    variant: AppButtonVariant.dangerOutline,
                    expand: true,
                    onPressed: () => _cancel(context),
                  ),
                const Gap(AppSpacing.lg),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MoneyRow extends StatelessWidget {
  const _MoneyRow({required this.label, required this.value, this.strong = false});

  final String label;
  final String value;
  final bool strong;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Row(
          children: [
            Expanded(child: Text(label, style: AppTextStyles.bodySmall)),
            Text(value, style: strong ? AppTextStyles.money : AppTextStyles.bodyMedium),
          ],
        ),
      );
}

/// Ô nhập lời nhắn / lý do; trả chuỗi (có thể rỗng khi không bắt buộc) hoặc `null` khi đóng.
class _NoteSheet extends StatefulWidget {
  const _NoteSheet({
    required this.label,
    required this.hint,
    required this.action,
    required this.required,
    this.destructive = false,
  });

  final String label;
  final String hint;
  final String action;
  final bool required;
  final bool destructive;

  static Future<String?> show(
    BuildContext context, {
    required String title,
    required String label,
    required String hint,
    required String action,
    required bool required,
    bool destructive = false,
  }) =>
      AppDialogs.sheet<String>(
        context,
        title: title,
        builder: (_) => _NoteSheet(label: label, hint: hint, action: action, required: required, destructive: destructive),
      );

  @override
  State<_NoteSheet> createState() => _NoteSheetState();
}

class _NoteSheetState extends State<_NoteSheet> {
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final empty = _text.text.trim().isEmpty;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppTextField(
          label: widget.label,
          hint: widget.hint,
          controller: _text,
          maxLines: 3,
          maxLength: 500,
          onChanged: (_) => setState(() {}),
        ),
        const Gap(AppSpacing.sm),
        AppButton(
          label: widget.action,
          expand: true,
          variant: widget.destructive ? AppButtonVariant.danger : AppButtonVariant.primary,
          onPressed: widget.required && empty ? null : () => Navigator.of(context).pop(_text.text.trim()),
        ),
      ],
    );
  }
}

/// Nhập số tiền hoàn (mặc định số gợi ý) và ghi chú.
class _RefundForm extends StatefulWidget {
  const _RefundForm({required this.suggested});

  final double suggested;

  @override
  State<_RefundForm> createState() => _RefundFormState();
}

class _RefundFormState extends State<_RefundForm> {
  late final _amount = TextEditingController(text: widget.suggested.round().toString());
  final _note = TextEditingController();

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final amount = double.tryParse(_amount.text);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Xác nhận khi đã nhận lại hàng và trả tiền cho khách. Sản phẩm sẽ được cộng lại vào kho.',
          style: AppTextStyles.bodySmall.colored(AppColors.inkSecondary),
        ),
        const Gap(AppSpacing.sm),
        AppTextField(
          label: 'Số tiền hoàn (đ)',
          hint: 'Gợi ý ${Fmt.money(widget.suggested)}',
          controller: _amount,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(12)],
          prefixIcon: Icons.payments_outlined,
          onChanged: (_) => setState(() {}),
        ),
        const Gap(AppSpacing.sm),
        AppTextField(
          label: 'Ghi chú (không bắt buộc)',
          hint: 'Ví dụ: đã chuyển khoản',
          controller: _note,
          maxLength: 500,
        ),
        const Gap(AppSpacing.sm),
        AppButton(
          label: 'Xác nhận hoàn tiền',
          icon: Icons.check_rounded,
          expand: true,
          onPressed: amount == null ? null : () => Navigator.of(context).pop((amount: amount, note: _note.text.trim())),
        ),
      ],
    );
  }
}

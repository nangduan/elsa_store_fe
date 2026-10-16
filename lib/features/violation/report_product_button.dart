import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

import '../../core/bloc/load_state.dart';
import '../../core/component/component.dart';
import '../../core/di/injector.dart';
import '../../core/enums/app_enums.dart';
import '../../core/navigation/app_router.dart';
import '../../core/style/style.dart';
import '../auth/presentation/session/session_cubit.dart';
import 'violation_reports.dart';

/// Nút "⋮" trên trang sản phẩm: khách báo cáo vi phạm (chưa đăng nhập thì mở màn đăng nhập); tài khoản cửa hàng / ADMIN
/// không thấy nút.
class ReportProductButton extends StatelessWidget {
  const ReportProductButton({super.key, required this.productId, this.productName});

  final int productId;
  final String? productName;

  Future<void> _report(BuildContext context) async {
    if (getIt<SessionCubit>().session == null) {
      await context.router.push(LoginRoute());
      return;
    }
    final draft = await AppDialogs.sheet<(ViolationReason, String)>(
      context,
      title: 'Báo cáo vi phạm',
      builder: (_) => ReportProductForm(productName: productName),
    );
    if (draft == null || !context.mounted) return;
    await AppAction.run(
      context,
      () => runAction(() => getIt<ViolationRepository>().report(productId, draft.$1, note: draft.$2)),
      successMessage: 'Đã gửi báo cáo — cảm ơn bạn, Elsa Store sẽ xem xét sớm',
    );
  }

  @override
  Widget build(BuildContext context) {
    final session = getIt<SessionCubit>().session;
    if (session != null && session.role != Role.user) return const SizedBox.shrink();
    return PopupMenuButton<String>(
      tooltip: 'Thêm',
      icon: const Icon(Icons.more_vert_rounded),
      onSelected: (_) => _report(context),
      itemBuilder: (_) => const [
        PopupMenuItem(
          value: 'report',
          child: ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(Icons.flag_outlined),
            title: Text('Báo cáo vi phạm'),
          ),
        ),
      ],
    );
  }
}

/// Chọn lý do và ghi thêm (không bắt buộc); bấm gửi thì trả `(lý do, ghi chú)`.
class ReportProductForm extends StatefulWidget {
  const ReportProductForm({super.key, this.productName});

  final String? productName;

  @override
  State<ReportProductForm> createState() => _ReportProductFormState();
}

class _ReportProductFormState extends State<ReportProductForm> {
  ViolationReason? _reason;
  final _note = TextEditingController();

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.productName != null) Text('Sản phẩm: ${widget.productName}', style: AppTextStyles.bodySmall),
        const Gap(AppSpacing.xs),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: [
            for (final reason in ViolationReason.values)
              ChoiceChip(
                label: Text(reason.label),
                selected: _reason == reason,
                onSelected: (_) => setState(() => _reason = reason),
              ),
          ],
        ),
        const Gap(AppSpacing.sm),
        AppTextField(
          label: 'Mô tả thêm (không bắt buộc)',
          controller: _note,
          maxLines: 3,
          maxLength: 500,
        ),
        const Gap(AppSpacing.sm),
        AppButton.danger(
          label: 'Gửi báo cáo',
          expand: true,
          onPressed: _reason == null ? null : () => Navigator.of(context).pop((_reason!, _note.text.trim())),
        ),
      ],
    );
  }
}

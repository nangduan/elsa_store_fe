import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/color/app_colors.dart';
import '../../../../core/component/component.dart';
import '../../../../core/style/style.dart';
import '../../../../core/utils/formatters.dart';
import '../../domain/entities/report.dart';
import '../dashboard_tab.dart';

/// Mục tiêu doanh thu tháng: tiến độ, dự báo cuối tháng, cần bán mỗi ngày; chủ / quản lý đặt hoặc sửa.
class MonthTargetCard extends StatelessWidget {
  const MonthTargetCard({super.key, required this.stats});

  final DashboardStats stats;

  Future<void> _edit(BuildContext context) async {
    final cubit = context.read<DashboardCubit>();
    final value = await AppDialogs.sheet<double>(
      context,
      title: 'Mục tiêu doanh thu tháng',
      builder: (_) => _TargetForm(current: stats.monthTarget, forecast: stats.monthForecast),
    );
    if (value == null || !context.mounted) return;
    await AppAction.run(
      context,
      () => cubit.setTarget(value <= 0 ? null : value),
      successMessage: value <= 0 ? 'Đã bỏ mục tiêu' : 'Đã lưu mục tiêu',
    );
  }

  @override
  Widget build(BuildContext context) {
    final target = stats.monthTarget;
    final progress = stats.targetProgress;
    final forecast = stats.monthForecast;
    final reached = progress != null && progress >= 1;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(Icons.flag_outlined, color: AppColors.primary),
              const Gap(AppSpacing.xs),
              Expanded(child: Text('Mục tiêu tháng ${DateTime.now().month}', style: AppTextStyles.subtitle)),
              TextButton.icon(
                onPressed: () => _edit(context),
                icon: Icon(target == null ? Icons.add_rounded : Icons.edit_outlined, size: 18),
                label: Text(target == null ? 'Đặt mục tiêu' : 'Sửa'),
              ),
            ],
          ),
          if (target != null && progress != null) ...[
            const Gap(AppSpacing.xs),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: progress.clamp(0, 1).toDouble(),
                minHeight: 10,
                backgroundColor: AppColors.surfaceSunk,
                color: reached ? AppColors.success : AppColors.primary,
              ),
            ),
            const Gap(AppSpacing.xs),
            Text(
              'Đạt ${Fmt.percent(progress * 100)} · ${Fmt.money(stats.monthRevenue)} / ${Fmt.money(target)}',
              style: AppTextStyles.bodyMedium,
            ),
            const Gap(AppSpacing.xxs),
            Text(
              reached
                  ? 'Đã đạt mục tiêu tháng này.'
                  : 'Cần khoảng ${Fmt.money(stats.neededPerDay)} mỗi ngày trong ${stats.daysLeftInMonth ?? 0} ngày còn lại.',
              style: AppTextStyles.bodySmall.colored(reached ? AppColors.success : AppColors.inkSecondary),
            ),
          ],
          if (forecast != null) ...[
            const Gap(AppSpacing.xxs),
            Text(
              'Dự báo cả tháng: ${Fmt.money(forecast)}'
              '${target == null ? '' : forecast >= target ? ' — kịp mục tiêu' : ' — thiếu ${Fmt.money(target - forecast)}'}',
              style: AppTextStyles.caption,
            ),
          ],
          if (target == null)
            Text('Đặt mục tiêu để theo dõi tiến độ và biết mỗi ngày cần bán bao nhiêu.', style: AppTextStyles.caption),
        ],
      ),
    );
  }
}

/// Nhập mục tiêu (đồng); trả số đã nhập, 0 = bỏ mục tiêu, null khi đóng.
class _TargetForm extends StatefulWidget {
  const _TargetForm({this.current, this.forecast});

  final double? current;
  final double? forecast;

  @override
  State<_TargetForm> createState() => _TargetFormState();
}

class _TargetFormState extends State<_TargetForm> {
  late final _value = TextEditingController(text: widget.current == null ? '' : widget.current!.round().toString());

  @override
  void dispose() {
    _value.dispose();
    super.dispose();
  }

  double? get _parsed {
    final digits = _value.text.replaceAll(RegExp(r'[^0-9]'), '');
    return digits.isEmpty ? null : double.tryParse(digits);
  }

  @override
  Widget build(BuildContext context) {
    final value = _parsed;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.forecast != null)
          Text('Theo tốc độ hiện tại, tháng này dự kiến đạt ${Fmt.money(widget.forecast)}.', style: AppTextStyles.bodySmall),
        const Gap(AppSpacing.sm),
        AppTextField(
          label: 'Mục tiêu (đồng)',
          hint: 'VD: 50000000',
          controller: _value,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          onChanged: (_) => setState(() {}),
        ),
        if (value != null && value > 0) Text(Fmt.money(value), style: AppTextStyles.caption),
        const Gap(AppSpacing.md),
        AppButton(
          label: 'Lưu mục tiêu',
          icon: Icons.check_rounded,
          expand: true,
          onPressed: value == null || value <= 0 || value > 100000000000 ? null : () => Navigator.of(context).pop(value),
        ),
        if (widget.current != null)
          AppButton.text(label: 'Bỏ mục tiêu', onPressed: () => Navigator.of(context).pop(0.0)),
      ],
    );
  }
}

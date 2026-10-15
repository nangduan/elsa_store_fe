import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../core/color/app_colors.dart';
import '../../../../core/component/component.dart';
import '../../../../core/style/style.dart';
import '../../../../core/utils/formatters.dart';

/// Thời gian còn lại của khuyến mãi: còn dưới [countdownWindow] thì đếm ngược từng giây, xa hơn thì ghi ngày kết thúc.
class PromotionCountdown extends StatefulWidget {
  const PromotionCountdown({super.key, required this.endsAt, this.now = DateTime.now});

  final DateTime endsAt;

  /// Đồng hồ (thay được trong test).
  final DateTime Function() now;

  static const countdownWindow = Duration(days: 3);

  /// "2 ngày 05:12:30", "05:12:30".
  static String format(Duration left) {
    final days = left.inDays;
    String two(int v) => v.toString().padLeft(2, '0');
    final clock = '${two(left.inHours % 24)}:${two(left.inMinutes % 60)}:${two(left.inSeconds % 60)}';
    return days > 0 ? '$days ngày $clock' : clock;
  }

  @override
  State<PromotionCountdown> createState() => _PromotionCountdownState();
}

class _PromotionCountdownState extends State<PromotionCountdown> {
  Timer? _timer;

  Duration get _left => widget.endsAt.difference(widget.now());

  @override
  void initState() {
    super.initState();
    _schedule();
  }

  @override
  void didUpdateWidget(PromotionCountdown oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.endsAt != widget.endsAt) _schedule();
  }

  void _schedule() {
    _timer?.cancel();
    final left = _left;
    if (left > Duration.zero && left <= PromotionCountdown.countdownWindow) {
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (!mounted) return;
        setState(() {});
        if (_left <= Duration.zero) _timer?.cancel();
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final left = _left;
    final (icon, text) = left <= Duration.zero
        ? (Icons.timer_off_outlined, 'Khuyến mãi đã kết thúc')
        : left <= PromotionCountdown.countdownWindow
            ? (Icons.timer_outlined, 'Kết thúc sau ${PromotionCountdown.format(left)}')
            // Ngày cuối cùng còn áp dụng là hôm trước thời điểm kết thúc (00:00).
            : (Icons.event_outlined, 'Áp dụng đến hết ${Fmt.date(widget.endsAt.subtract(const Duration(seconds: 1)))}');
    return Row(
      children: [
        Icon(icon, size: 16, color: AppColors.danger),
        const Gap(AppSpacing.xxs),
        Expanded(
          child: Text(
            text,
            style: AppTextStyles.bodySmall.colored(AppColors.danger),
            semanticsLabel: text,
          ),
        ),
      ],
    );
  }
}

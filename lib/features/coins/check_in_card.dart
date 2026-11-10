import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../core/bloc/load_state.dart';
import '../../core/color/app_colors.dart';
import '../../core/component/component.dart';
import '../../core/style/style.dart';
import '../../core/utils/formatters.dart';
import 'coin_wallet.dart';

@injectable
class CheckInCubit extends LoadCubit<CheckInStatus> {
  CheckInCubit(this._repository);

  final CoinRepository _repository;

  @override
  Future<void> load() => guard(_repository.checkInStatus);

  Future<ActionResult<CheckInStatus>> checkIn() async {
    final result = await runAction(_repository.checkIn);
    if (result.isSuccess && !isClosed) emit(state.toSuccess(result.value!));
    return result;
  }
}

/// Dải điểm danh 7 ngày ở "Xu của tôi". [onCheckedIn] chạy sau khi nhận xu (để tải lại số dư / lịch sử).
class CheckInCard extends StatelessWidget {
  const CheckInCard({super.key, this.onCheckedIn});

  final VoidCallback? onCheckedIn;

  Future<void> _checkIn(BuildContext context) async {
    final result = await AppAction.run(context, context.read<CheckInCubit>().checkIn, blocking: false);
    final awarded = result.value?.awarded;
    if (result.isSuccess && context.mounted) {
      if (awarded != null) AppToast.success(context, 'Điểm danh thành công, +${Fmt.number(awarded)} xu');
      onCheckedIn?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CheckInCubit, LoadState<CheckInStatus>>(
      builder: (context, state) {
        final status = state.data;
        // Lỗi tải (mất mạng…) thì ẩn khối này, phần còn lại của màn vẫn dùng được.
        if (status == null || status.rewards.isEmpty) return const SizedBox.shrink();
        return AppCard(
          margin: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.md, AppSpacing.md, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Icon(Icons.event_available_rounded, color: AppColors.primary),
                  const Gap(AppSpacing.xs),
                  Expanded(child: Text('Điểm danh nhận xu', style: AppTextStyles.subtitle)),
                  if (status.streak > 0)
                    Text('Chuỗi ${status.streak} ngày', style: AppTextStyles.caption.colored(AppColors.primary)),
                ],
              ),
              const Gap(AppSpacing.sm),
              Row(
                children: [
                  for (var day = 1; day <= status.rewards.length; day++) ...[
                    if (day > 1) const Gap(AppSpacing.xxs),
                    Expanded(
                      child: _DayTile(
                        day: day,
                        coins: status.rewards[day - 1],
                        done: day <= status.doneDays,
                        today: day == status.todayDay,
                      ),
                    ),
                  ],
                ],
              ),
              const Gap(AppSpacing.sm),
              if (status.checkedInToday)
                Text(
                  'Hôm nay đã điểm danh. Quay lại ngày mai để nhận +${Fmt.number(status.nextReward)}\u00A0xu.',
                  style: AppTextStyles.bodySmall,
                  textAlign: TextAlign.center,
                )
              else
                AppButton(
                  label: 'Điểm danh +${Fmt.number(status.nextReward)} xu',
                  icon: Icons.touch_app_outlined,
                  expand: true,
                  loading: state.isLoading,
                  onPressed: () => _checkIn(context),
                ),
              const Gap(AppSpacing.xxs),
              Text(
                'Điểm danh 7 ngày liên tiếp, ngày thứ 7 nhận ${Fmt.number(status.rewards.last)}\u00A0xu. Bỏ lỡ một ngày thì bắt đầu lại.',
                style: AppTextStyles.caption,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        );
      },
    );
  }
}

class _DayTile extends StatelessWidget {
  const _DayTile({required this.day, required this.coins, required this.done, required this.today});

  final int day;
  final int coins;
  final bool done;
  final bool today;

  @override
  Widget build(BuildContext context) {
    final color = done ? AppColors.primary : (today ? AppColors.primary : AppColors.inkTertiary);
    return Semantics(
      label: 'Ngày $day, $coins xu${done ? ', đã nhận' : today ? ', hôm nay' : ''}',
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
        decoration: BoxDecoration(
          color: done ? AppColors.primarySoft : null,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: today ? AppColors.primary : AppColors.line, width: today ? 1.5 : 1),
        ),
        child: Column(
          children: [
            Icon(done ? Icons.check_circle_rounded : Icons.monetization_on_outlined, size: 18, color: color),
            const Gap(2),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text('+$coins', style: AppTextStyles.captionStrong.colored(color)),
            ),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(today ? 'Hôm nay' : 'Ngày $day', style: AppTextStyles.caption),
            ),
          ],
        ),
      ),
    );
  }
}

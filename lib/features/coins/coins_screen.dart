import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../core/bloc/paged_cubit.dart';
import '../../core/color/app_colors.dart';
import '../../core/component/component.dart';
import '../../core/di/injector.dart';
import '../../core/network/paged.dart';
import '../../core/style/style.dart';
import '../../core/utils/formatters.dart';
import 'check_in_card.dart';
import 'coin_wallet.dart';

/// Lịch sử xu theo trang; [summary] giữ số dư và quy tắc của lần tải gần nhất.
@injectable
class CoinsCubit extends PagedCubit<CoinEntry> {
  CoinsCubit(this._repository) : super(pageSize: 20);

  final CoinRepository _repository;
  final summary = ValueNotifier<CoinWallet?>(null);

  @override
  Future<Paged<CoinEntry>> fetch({required int page, required int size}) async {
    final wallet = await _repository.wallet(page: page, size: size);
    summary.value = wallet;
    return wallet.history;
  }

  @override
  Future<void> close() {
    summary.dispose();
    return super.close();
  }
}

/// "Xu của tôi": số dư, cách nhận / dùng xu, lịch sử nhận – dùng – hoàn – thu lại.
@RoutePage()
class CoinsScreen extends StatelessWidget {
  const CoinsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => getIt<CoinsCubit>()..load()),
        BlocProvider(create: (_) => getIt<CheckInCubit>()..load()),
      ],
      child: Builder(
        builder: (context) {
          final cubit = context.read<CoinsCubit>();
          return AppPage(
            title: 'Xu của tôi',
            body: Column(
              children: [
                // Điểm danh xong thì tải lại số dư và lịch sử xu.
                CheckInCard(onCheckedIn: cubit.load),
                ValueListenableBuilder<CoinWallet?>(
                  valueListenable: cubit.summary,
                  builder: (context, wallet, _) => wallet == null
                      ? const SizedBox.shrink()
                      : Column(
                          children: [
                            _BalanceCard(wallet: wallet),
                            if (wallet.tier != null) TierCard(wallet: wallet),
                          ],
                        ),
                ),
                Expanded(
                  child: BlocBuilder<CoinsCubit, PagedState<CoinEntry>>(
                    builder: (context, state) => PagedListView<CoinEntry>(
                      state: state,
                      onRefresh: cubit.load,
                      onLoadMore: cubit.loadMore,
                      empty: const AppEmptyView(
                        title: 'Chưa có xu nào',
                        message: 'Hoàn thành đơn hàng để nhận xu, dùng xu giảm giá cho đơn sau.',
                        showButton: false,
                      ),
                      itemBuilder: (context, entry) => _EntryTile(entry: entry),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _BalanceCard extends StatelessWidget {
  const _BalanceCard({required this.wallet});

  final CoinWallet wallet;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.md, AppSpacing.md, 0),
      child: AppCard(
        child: Row(
          children: [
            const Icon(Icons.monetization_on_rounded, size: 40, color: AppColors.warning),
            const Gap(AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${Fmt.number(wallet.balance)} xu', style: AppTextStyles.headline),
                  Text(
                    'Nhận ${Fmt.percent(wallet.earnRate ?? wallet.earnPercent)} tiền hàng khi đơn hoàn thành · dùng tối đa '
                    '${wallet.maxRedeemPercent}% tiền hàng mỗi đơn, 1 xu = 1đ',
                    style: AppTextStyles.bodySmall.colored(AppColors.inkSecondary),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Hạng thành viên: hạng hiện tại, hệ số xu, tiến độ lên hạng kế tiếp; chạm "Quyền lợi" xem bảng các hạng.
class TierCard extends StatelessWidget {
  const TierCard({super.key, required this.wallet});

  final CoinWallet wallet;

  static Color colorOf(MemberTier tier) => switch (tier) {
        MemberTier.member => AppColors.inkSecondary,
        MemberTier.silver => const Color(0xFF78909C),
        MemberTier.gold => const Color(0xFFF9A825),
        MemberTier.diamond => const Color(0xFF26A69A),
      };

  Future<void> _showBenefits(BuildContext context) => AppDialogs.sheet<void>(
        context,
        title: 'Quyền lợi hạng thành viên',
        builder: (_) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Hạng tính theo tiền hàng của đơn hoàn thành trong 365 ngày gần nhất (trừ tiền hoàn do trả hàng). '
              'Số xu mỗi đơn tính theo hạng lúc đặt.',
              style: AppTextStyles.bodySmall,
            ),
            const Gap(AppSpacing.sm),
            for (final tier in MemberTier.values)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.workspace_premium_rounded, color: colorOf(tier)),
                title: Text(tier.label, style: tier == wallet.tier ? AppTextStyles.bodyStrong : null),
                subtitle: Text(tier.minSpending == 0 ? 'Mặc định' : 'Từ ${Fmt.money(tier.minSpending)}'),
                trailing: Text('Xu ${tier.multiplierText}', style: AppTextStyles.bodyMedium),
              ),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    final tier = wallet.tier!;
    final color = colorOf(tier);
    final next = wallet.nextTier;
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.sm, AppSpacing.md, 0),
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.workspace_premium_rounded, size: 32, color: color),
                const Gap(AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Hạng ${tier.label}', style: AppTextStyles.subtitle.colored(color)),
                      Text('Nhận xu ${tier.multiplierText} cho mỗi đơn', style: AppTextStyles.bodySmall),
                    ],
                  ),
                ),
                AppButton.text(label: 'Quyền lợi', onPressed: () => _showBenefits(context)),
              ],
            ),
            const Gap(AppSpacing.sm),
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.pill),
              child: LinearProgressIndicator(
                minHeight: 6,
                value: wallet.tierProgress,
                color: next == null ? color : colorOf(next),
                backgroundColor: AppColors.surfaceSunk,
              ),
            ),
            const Gap(AppSpacing.xs),
            Text(
              next == null
                  ? 'Bạn đang ở hạng cao nhất · chi tiêu 365 ngày ${Fmt.money(wallet.spending)}'
                  : 'Chi tiêu 365 ngày ${Fmt.money(wallet.spending)} · còn ${Fmt.money(wallet.toNextTier)} để lên ${next.label}',
              style: AppTextStyles.caption,
            ),
          ],
        ),
      ),
    );
  }
}

class _EntryTile extends StatelessWidget {
  const _EntryTile({required this.entry});

  final CoinEntry entry;

  @override
  Widget build(BuildContext context) {
    final plus = entry.amount > 0;
    final meta = [
      if (entry.createdAt != null) Fmt.dateTime(entry.createdAt),
      'Số dư ${Fmt.number(entry.balanceAfter)}',
    ].join(' · ');
    return AppCard(
      child: Row(
        children: [
          Icon(
            switch (entry.type) {
              CoinEntryType.earn => Icons.add_circle_outline_rounded,
              CoinEntryType.redeem => Icons.shopping_bag_outlined,
              CoinEntryType.refund => Icons.undo_rounded,
              CoinEntryType.revoke => Icons.assignment_return_outlined,
              CoinEntryType.reviewReward => Icons.rate_review_outlined,
              CoinEntryType.photoReward => Icons.add_a_photo_outlined,
              CoinEntryType.dailyCheckIn => Icons.event_available_rounded,
              CoinEntryType.referralReward || CoinEntryType.referralWelcome => Icons.card_giftcard_rounded,
              CoinEntryType.other => Icons.monetization_on_outlined,
            },
            color: plus ? AppColors.success : AppColors.danger,
          ),
          const Gap(AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(entry.type.label, style: AppTextStyles.bodyMedium),
                if ((entry.note ?? '').isNotEmpty)
                  Text(entry.note!, style: AppTextStyles.bodySmall, maxLines: 2, overflow: TextOverflow.ellipsis),
                Text(meta, style: AppTextStyles.caption),
              ],
            ),
          ),
          const Gap(AppSpacing.xs),
          Text(
            '${plus ? '+' : ''}${Fmt.number(entry.amount)}',
            style: AppTextStyles.bodyStrong.colored(plus ? AppColors.success : AppColors.danger),
          ),
        ],
      ),
    );
  }
}

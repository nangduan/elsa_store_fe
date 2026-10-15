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
    return BlocProvider(
      create: (_) => getIt<CoinsCubit>()..load(),
      child: Builder(
        builder: (context) {
          final cubit = context.read<CoinsCubit>();
          return AppPage(
            title: 'Xu của tôi',
            body: Column(
              children: [
                ValueListenableBuilder<CoinWallet?>(
                  valueListenable: cubit.summary,
                  builder: (context, wallet, _) => wallet == null ? const SizedBox.shrink() : _BalanceCard(wallet: wallet),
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
                    'Nhận ${wallet.earnPercent}% tiền hàng khi đơn hoàn thành · dùng tối đa '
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

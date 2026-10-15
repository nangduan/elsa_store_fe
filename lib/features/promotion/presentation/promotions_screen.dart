import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/bloc/load_state.dart';
import '../../../core/color/app_colors.dart';
import '../../../core/color/status_colors.dart';
import '../../../core/component/component.dart';
import '../../../core/di/injector.dart';
import '../../../core/navigation/app_router.dart';
import '../../../core/style/style.dart';
import '../../../core/text/text.dart';
import '../../../core/utils/formatters.dart';
import '../domain/entities/promotion.dart';
import 'promotion_cubits.dart';

/// Khuyến mãi của cửa hàng: giảm giá sản phẩm, giảm cả đơn, mã giảm giá. Chủ / quản lý tạo, sửa, tạm dừng, xoá.
@RoutePage()
class PromotionManagementScreen extends StatelessWidget {
  const PromotionManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<PromotionsCubit>()..load(),
      child: const _PromotionsView(),
    );
  }
}

class _PromotionsView extends StatefulWidget {
  const _PromotionsView();

  @override
  State<_PromotionsView> createState() => _PromotionsViewState();
}

class _PromotionsViewState extends State<_PromotionsView> {
  /// `null` = tất cả.
  PromotionPhase? _phase;

  Future<void> _open([Promotion? promotion]) async {
    final saved = await context.router.push<bool>(PromotionFormRoute(promotion: promotion));
    if (saved == true && mounted) context.read<PromotionsCubit>().load();
  }

  Future<void> _more(Promotion promotion) async {
    final action = await AppDialogs.choose<String>(
      context,
      title: promotion.name,
      choices: [
        const AppChoice(value: 'edit', label: 'Sửa', icon: Icons.edit_outlined),
        AppChoice(
          value: 'toggle',
          label: promotion.enabled ? 'Tạm dừng' : 'Chạy lại',
          description: promotion.enabled ? 'Ngừng áp dụng nhưng vẫn giữ khuyến mãi' : 'Áp dụng lại theo thời gian đã đặt',
          icon: promotion.enabled ? Icons.pause_circle_outline_rounded : Icons.play_circle_outline_rounded,
        ),
        const AppChoice(value: 'delete', label: AppStrings.delete, icon: Icons.delete_outline_rounded, destructive: true),
      ],
    );
    if (!mounted || action == null) return;
    final cubit = context.read<PromotionsCubit>();
    switch (action) {
      case 'edit':
        await _open(promotion);
      case 'toggle':
        await AppAction.run(
          context,
          () => cubit.toggle(promotion),
          successMessage: promotion.enabled ? 'Đã tạm dừng khuyến mãi' : 'Đã chạy lại khuyến mãi',
        );
      case 'delete':
        final ok = await AppDialogs.confirm(
          context,
          title: 'Xoá khuyến mãi?',
          message: 'Đơn đã đặt vẫn giữ nguyên số tiền được giảm. Muốn dừng tạm thời thì chọn "Tạm dừng".',
          confirmLabel: AppStrings.delete,
          destructive: true,
          icon: Icons.delete_outline_rounded,
        );
        if (ok && mounted) {
          await AppAction.run(context, () => cubit.remove(promotion), successMessage: 'Đã xoá khuyến mãi');
        }
    }
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<PromotionsCubit>();
    final now = DateTime.now();
    return AppPage(
      title: 'Khuyến mãi',
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _open,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Tạo khuyến mãi'),
      ),
      body: BlocBuilder<PromotionsCubit, LoadState<List<Promotion>>>(
        builder: (context, state) {
          final all = state.data ?? const <Promotion>[];
          int count(PromotionPhase phase) => all.where((p) => p.phase(now) == phase).length;
          return Column(
            children: [
              SizedBox(
                height: 52,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  children: [
                    for (final phase in <PromotionPhase?>[null, ...PromotionPhase.values])
                      Padding(
                        padding: const EdgeInsets.only(right: AppSpacing.xs),
                        child: ChoiceChip(
                          label: Text(phase == null
                              ? 'Tất cả'
                              : count(phase) == 0
                                  ? phase.label
                                  : '${phase.label} (${count(phase)})'),
                          selected: _phase == phase,
                          onSelected: (_) => setState(() => _phase = phase),
                        ),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: LoadStateView<List<Promotion>>(
                  state: state,
                  onRetry: cubit.load,
                  isEmpty: (items) => items.isEmpty,
                  empty: AppEmptyView(
                    title: 'Chưa có khuyến mãi',
                    message: 'Giảm giá sản phẩm, giảm cả đơn hoặc tạo mã giảm giá để kích cầu.',
                    onAdd: _open,
                    addLabel: 'Tạo khuyến mãi',
                  ),
                  builder: (context, items) {
                    final visible = _phase == null ? items : items.where((p) => p.phase(now) == _phase).toList();
                    return RefreshIndicator(
                      onRefresh: cubit.load,
                      child: visible.isEmpty
                          ? ListView(
                              children: [
                                const Gap(AppSpacing.xxl),
                                AppEmptyView(title: 'Không có khuyến mãi "${_phase!.label.toLowerCase()}"', showButton: false),
                              ],
                            )
                          : ListView.separated(
                              padding: const EdgeInsets.fromLTRB(16, 8, 16, AppSpacing.bottomBarClearance),
                              itemCount: visible.length,
                              separatorBuilder: (_, __) => const Gap(AppSpacing.xs),
                              itemBuilder: (context, index) => _PromotionTile(
                                promotion: visible[index],
                                phase: visible[index].phase(now),
                                onTap: () => _open(visible[index]),
                                onMore: () => _more(visible[index]),
                              ),
                            ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _PromotionTile extends StatelessWidget {
  const _PromotionTile({required this.promotion, required this.phase, required this.onTap, required this.onMore});

  final Promotion promotion;
  final PromotionPhase phase;
  final VoidCallback onTap;
  final VoidCallback onMore;

  @override
  Widget build(BuildContext context) {
    final p = promotion;
    final scopeDetail = switch (p.scope) {
      PromotionScope.products => '${p.productIds.length} sản phẩm',
      PromotionScope.order => p.minOrderValue == null || p.minOrderValue == 0
          ? 'Mọi đơn hàng'
          : 'Đơn từ ${Fmt.money(p.minOrderValue)}',
      PromotionScope.coupon => [
          if (p.productIds.isNotEmpty) '${p.productIds.length} sản phẩm' else 'Mọi sản phẩm',
          if ((p.minOrderValue ?? 0) > 0) 'đơn từ ${Fmt.money(p.minOrderValue)}',
        ].join(' · '),
    };
    return AppCard(
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(color: AppColors.primarySoft, borderRadius: AppRadius.smAll),
            child: Icon(
              switch (p.scope) {
                PromotionScope.products => Icons.sell_outlined,
                PromotionScope.order => Icons.shopping_bag_outlined,
                PromotionScope.coupon => Icons.confirmation_number_outlined,
              },
              color: AppColors.primary,
            ),
          ),
          const Gap(AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(p.name, style: AppTextStyles.bodyStrong, maxLines: 2, overflow: TextOverflow.ellipsis),
                const Gap(2),
                Text(p.valueLabel, style: AppTextStyles.bodyMedium.colored(AppColors.primary)),
                Text('${p.scope.label} · $scopeDetail', style: AppTextStyles.caption),
                Text(p.periodLabel, style: AppTextStyles.caption),
                if (p.hasCoupon) ...[
                  const Gap(AppSpacing.xxs),
                  StatusBadge(label: 'Mã ${p.couponCode}', tone: StatusTone.brand, icon: Icons.confirmation_number_outlined),
                ],
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              StatusBadge(label: phase.label, tone: phase.tone),
              IconButton(
                tooltip: 'Thao tác',
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.more_horiz_rounded),
                onPressed: onMore,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

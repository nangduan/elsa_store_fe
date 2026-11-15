import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../core/bloc/load_state.dart';
import '../../../core/color/app_colors.dart';
import '../../../core/color/status_colors.dart';
import '../../../core/component/app_charts.dart';
import '../../../core/component/component.dart';
import '../../../core/di/injector.dart';
import '../../../core/enums/app_enums.dart';
import '../../../core/navigation/app_router.dart';
import '../../../core/style/style.dart';
import '../../../core/utils/formatters.dart';
import '../../auth/presentation/session/session_cubit.dart';
import '../../chat/presentation/chat_entry.dart';
import '../../inventory/domain/entities/inventory.dart';
import '../../notification/presentation/notification_bell.dart';
import '../../notification/services/notification_events.dart';
import '../../store/domain/usecases/store_usecases.dart';
import '../domain/entities/report.dart';
import '../domain/usecases/report_usecases.dart';
import 'widgets/growth_chip.dart';
import 'widgets/month_target_card.dart';

/// Số liệu nhanh: doanh thu hôm nay / tháng này (kèm so sánh), lợi nhuận gộp, việc cần làm, doanh thu 7 ngày.
@injectable
class DashboardCubit extends LoadCubit<DashboardStats> {
  DashboardCubit(this._dashboard, this._setTarget);

  final GetDashboard _dashboard;
  final SetRevenueTarget _setTarget;

  @override
  Future<void> load() => guard(_dashboard.call);

  /// Đặt / bỏ ([target] null) mục tiêu doanh thu tháng.
  Future<ActionResult<DashboardStats>> setTarget(double? target) async {
    final result = await runAction(() => _setTarget(target));
    if (result.isSuccess && !isClosed) emit(state.toSuccess(result.value!));
    return result;
  }
}

/// Số hồ sơ mở cửa hàng đang chờ ADMIN duyệt.
@injectable
class PendingStoresCubit extends LoadCubit<int> {
  PendingStoresCubit(this._registrations);

  final GetStoreRegistrations _registrations;

  @override
  Future<void> load() => guard(() async {
        final page = await _registrations(status: ApprovalStatus.pending, page: 0, size: 1);
        return page.totalElements;
      });
}

/// Tab tổng quan của khung làm việc: chủ / quản lý xem doanh thu cửa hàng, ADMIN xem toàn hệ thống và hồ sơ chờ duyệt.
class DashboardTab extends StatelessWidget {
  const DashboardTab({super.key, required this.admin, required this.onOpenApprovals});

  final bool admin;

  /// Chuyển sang tab xét duyệt (chỉ ADMIN dùng).
  final VoidCallback onOpenApprovals;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => getIt<DashboardCubit>()..load()),
        if (admin) BlocProvider(create: (_) => getIt<PendingStoresCubit>()..load()),
      ],
      child: _DashboardBody(admin: admin, onOpenApprovals: onOpenApprovals),
    );
  }
}

class _DashboardBody extends StatefulWidget {
  const _DashboardBody({required this.admin, required this.onOpenApprovals});

  final bool admin;
  final VoidCallback onOpenApprovals;

  @override
  State<_DashboardBody> createState() => _DashboardBodyState();
}

class _DashboardBodyState extends State<_DashboardBody> {
  StreamSubscription<void>? _events;

  @override
  void initState() {
    super.initState();
    // Có thông báo mới (đơn mới, hồ sơ mới) thì làm mới số liệu.
    _events = getIt<NotificationEvents>().onChanged.listen((_) => _refresh());
  }

  @override
  void dispose() {
    _events?.cancel();
    super.dispose();
  }

  Future<void> _refresh() async {
    if (!mounted) return;
    context.read<DashboardCubit>().load();
    if (widget.admin) context.read<PendingStoresCubit>().load();
  }

  /// Mở một màn rồi làm mới số liệu khi quay lại (đã xử lý đơn, đã nhập hàng…).
  Future<void> _open(PageRouteInfo route) async {
    await context.router.root.push(route);
    if (mounted) unawaited(_refresh());
  }

  @override
  Widget build(BuildContext context) {
    final session = getIt<SessionCubit>().session;
    final title = widget.admin ? 'Tổng quan hệ thống' : (session?.store?.name ?? 'Tổng quan');
    final role = session?.role ?? Role.unknown;
    return AppPage(
      title: title,
      subtitle: session == null ? null : 'Xin chào, ${session.displayName}',
      actions: [if (!widget.admin) const ChatInboxButton(), const NotificationBell()],
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: ListView(
          padding: AppSpacing.page,
          children: [
            if (widget.admin) _PendingBanner(onTap: widget.onOpenApprovals),
            BlocBuilder<DashboardCubit, LoadState<DashboardStats>>(
              builder: (context, state) => LoadStateView<DashboardStats>(
                state: state,
                onRetry: context.read<DashboardCubit>().load,
                loading: const SizedBox(height: 200, child: AppLoadingView()),
                builder: (context, stats) => Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (stats.suspendReason != null) ...[
                      NoticeBanner(
                        text: 'Cửa hàng đang bị quản trị viên đình chỉ: ${stats.suspendReason}. Khách không thấy cửa '
                            'hàng và không đặt được đơn mới; bạn vẫn xử lý các đơn đang có.',
                        icon: Icons.block_rounded,
                        tone: StatusTone.danger,
                      ),
                      const Gap(AppSpacing.md),
                    ],
                    _StatsGrid(stats: stats),
                    if (!widget.admin && role.isStoreManager) ...[
                      const Gap(AppSpacing.md),
                      MonthTargetCard(stats: stats),
                    ],
                    const Gap(AppSpacing.md),
                    _TodoCard(stats: stats, canManageStock: role.isStoreManager, onOpen: _open),
                    const Gap(AppSpacing.md),
                    _WeekCard(points: stats.last7Days),
                  ],
                ),
              ),
            ),
            const Gap(AppSpacing.lg),
            Text('Truy cập nhanh', style: AppTextStyles.subtitle),
            const Gap(AppSpacing.xs),
            _QuickActions(role: role, onOpen: _open),
          ],
        ),
      ),
    );
  }
}

class _PendingBanner extends StatelessWidget {
  const _PendingBanner({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PendingStoresCubit, LoadState<int>>(
      builder: (context, state) {
        final count = state.data ?? 0;
        if (count == 0) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.md),
          child: AppCard(
            color: AppColors.warningSoft,
            borderColor: AppColors.warning.withValues(alpha: 0.3),
            onTap: onTap,
            child: Row(
              children: [
                const Icon(Icons.pending_actions_rounded, color: AppColors.warning),
                const Gap(AppSpacing.sm),
                Expanded(
                  child: Text(
                    '$count hồ sơ mở cửa hàng đang chờ duyệt',
                    style: AppTextStyles.bodyStrong,
                  ),
                ),
                const Icon(Icons.chevron_right_rounded),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _StatsGrid extends StatelessWidget {
  const _StatsGrid({required this.stats});

  final DashboardStats stats;

  @override
  Widget build(BuildContext context) {
    final profit = stats.monthGrossProfit;
    final cards = <Widget>[
      _StatCard(
        label: 'Doanh thu hôm nay',
        value: Fmt.money(stats.todayRevenue),
        icon: Icons.today_rounded,
        color: AppColors.primary,
        footer: GrowthChip(percent: stats.todayGrowth, against: 'hôm qua', previous: stats.yesterdayRevenue),
      ),
      _StatCard(
        label: 'Doanh thu tháng này',
        value: Fmt.money(stats.monthRevenue),
        icon: Icons.calendar_month_rounded,
        color: AppColors.info,
        footer: GrowthChip(
          percent: stats.monthGrowth,
          against: 'cùng kỳ tháng trước',
          previous: stats.lastMonthSamePeriodRevenue,
        ),
      ),
      _StatCard(
        label: 'Lợi nhuận gộp tháng',
        value: profit == null ? '—' : Fmt.money(profit),
        icon: Icons.savings_outlined,
        color: profit != null && profit < 0 ? AppColors.danger : AppColors.success,
        footer: Text(
          stats.monthUncostedQuantity > 0
              ? '${stats.monthUncostedQuantity} sản phẩm bán ra chưa có giá vốn'
              : 'Doanh thu trừ giá vốn',
          style: AppTextStyles.caption.colored(
            stats.monthUncostedQuantity > 0 ? AppColors.warning : AppColors.inkSecondary,
          ),
          maxLines: 2,
        ),
      ),
      _StatCard(
        label: 'Đơn đặt hôm nay',
        value: Fmt.number(stats.todayOrders),
        icon: Icons.receipt_long_rounded,
        color: AppColors.warning,
        footer: Text('${Fmt.number(stats.completedOrders)} đơn đã hoàn thành', style: AppTextStyles.caption),
      ),
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = (constraints.maxWidth - AppSpacing.sm) / 2;
        return Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [for (final card in cards) SizedBox(width: width, child: card)],
        );
      },
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    required this.footer,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final Widget footer;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 22),
          const Gap(AppSpacing.xs),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(value, style: AppTextStyles.money.copyWith(fontSize: 18)),
          ),
          const Gap(2),
          Text(label, style: AppTextStyles.caption),
          const Gap(AppSpacing.xxs),
          footer,
        ],
      ),
    );
  }
}

/// Việc cần xử lý: đơn chờ xác nhận / cần giao / đang giao, trả hàng, đánh giá chưa trả lời, hàng hết / sắp hết.
class _TodoCard extends StatelessWidget {
  const _TodoCard({required this.stats, required this.canManageStock, required this.onOpen});

  final DashboardStats stats;
  final bool canManageStock;
  final Future<void> Function(PageRouteInfo route) onOpen;

  @override
  Widget build(BuildContext context) {
    final rows = <(IconData, Color, String, int, PageRouteInfo)>[
      (Icons.flag_outlined, AppColors.danger, 'Báo cáo vi phạm chờ xử lý', stats.pendingViolations ?? 0,
          const ViolationsRoute()),
      (Icons.alarm_rounded, AppColors.danger, 'Đơn chờ quá ${stats.overdueHours ?? 12} giờ', stats.overdueOrders ?? 0,
          OrdersRoute(initialFilter: 1)),
      (Icons.hourglass_top_rounded, AppColors.warning, 'Đơn chờ xác nhận', stats.processingOrders,
          OrdersRoute(initialFilter: 1)),
      (Icons.inventory_2_outlined, AppColors.info, 'Đơn đã xác nhận, cần giao', stats.confirmedOrders,
          OrdersRoute(initialFilter: 2)),
      (Icons.local_shipping_outlined, AppColors.transit, 'Đơn đang giao', stats.shippingOrders,
          OrdersRoute(initialFilter: 3)),
      (Icons.assignment_return_outlined, AppColors.danger, 'Yêu cầu trả hàng chờ duyệt', stats.pendingReturns ?? 0,
          const ReturnsRoute()),
      (Icons.rate_review_outlined, AppColors.info, 'Đánh giá chưa trả lời', stats.unrepliedReviews ?? 0,
          const StoreReviewsRoute()),
      (Icons.contact_support_outlined, AppColors.info, 'Câu hỏi chưa trả lời', stats.unansweredQuestions ?? 0,
          const StoreQuestionsRoute()),
      if (canManageStock) ...[
        (Icons.remove_shopping_cart_outlined, AppColors.danger, 'Sản phẩm hết hàng', stats.outOfStockVariants ?? 0,
            InventoryRoute(initialFilter: StockFilter.out)),
        (Icons.inventory_outlined, AppColors.warning, 'Sản phẩm sắp hết hàng', stats.lowStockVariants ?? 0,
            InventoryRoute(initialFilter: StockFilter.low)),
      ],
    ].where((row) => row.$4 > 0).toList();
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
            child: Text('Việc cần làm', style: AppTextStyles.subtitle),
          ),
          if (rows.isEmpty)
            const ListTile(
              leading: Icon(Icons.task_alt_rounded, color: AppColors.success),
              title: Text('Không có việc nào đang chờ'),
              subtitle: Text('Đơn mới và cảnh báo kho sẽ hiện ở đây.'),
            )
          else
            for (var i = 0; i < rows.length; i++) ...[
              if (i > 0) const Divider(height: 1, indent: 56),
              ListTile(
                leading: Icon(rows[i].$1, color: rows[i].$2),
                title: Text(rows[i].$3),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(Fmt.number(rows[i].$4), style: AppTextStyles.title.colored(rows[i].$2)),
                    const Icon(Icons.chevron_right_rounded, color: AppColors.inkTertiary),
                  ],
                ),
                onTap: () => onOpen(rows[i].$5),
              ),
            ],
        ],
      ),
    );
  }
}

class _WeekCard extends StatelessWidget {
  const _WeekCard({required this.points});

  final List<RevenuePoint> points;

  @override
  Widget build(BuildContext context) {
    if (points.isEmpty) return const SizedBox.shrink();
    final total = points.fold<double>(0, (sum, p) => sum + p.netRevenue);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text('Doanh thu 7 ngày qua', style: AppTextStyles.subtitle)),
              Text(Fmt.money(total), style: AppTextStyles.bodyStrong),
            ],
          ),
          const Gap(AppSpacing.sm),
          AppBarChart(
            height: 160,
            highlightLast: true,
            points: [
              for (final p in points)
                ChartPoint(
                  _dayLabel(p.period),
                  p.netRevenue,
                  tooltip: '${_dayLabel(p.period)} · ${Fmt.number(p.ordersCount)} đơn',
                ),
            ],
          ),
        ],
      ),
    );
  }

  static String _dayLabel(String period) {
    final day = DateTime.tryParse(period);
    return day == null ? period : Fmt.dayMonth(day);
  }
}

class _QuickActions extends StatelessWidget {
  const _QuickActions({required this.role, required this.onOpen});

  final Role role;
  final Future<void> Function(PageRouteInfo route) onOpen;

  @override
  Widget build(BuildContext context) {
    final actions = <(String, IconData, PageRouteInfo)>[
      if (role.isStoreRole) ('Tạo đơn mới', Icons.add_shopping_cart_rounded, const CreateOrderRoute()),
      if (role.canViewReports) ('Báo cáo', Icons.insights_rounded, ReportsRoute()),
      if (role.isStoreManager) ('Kho hàng', Icons.warehouse_outlined, InventoryRoute()),
      if (role.isStoreManager) ('Nhập hàng', Icons.move_to_inbox_outlined, const PurchaseOrdersRoute()),
      if (role.isStoreManager) ('Nhà cung cấp', Icons.local_shipping_outlined, const SupplierManagementRoute()),
      if (role.isStoreManager) ('Khuyến mãi', Icons.local_offer_outlined, const PromotionManagementRoute()),
      if (role.isStoreManager) ('Danh mục', Icons.category_outlined, const CategoryManagementRoute()),
      if (role.isAdmin) ('Đơn hàng', Icons.receipt_long_rounded, OrdersRoute()),
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = (constraints.maxWidth - AppSpacing.sm) / 2;
        return Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            for (final action in actions)
              SizedBox(
                width: width,
                child: AppCard(
                  onTap: () => onOpen(action.$3),
                  child: Row(
                    children: [
                      Icon(action.$2, color: AppColors.primary),
                      const Gap(AppSpacing.xs),
                      Expanded(child: Text(action.$1, style: AppTextStyles.bodyMedium)),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

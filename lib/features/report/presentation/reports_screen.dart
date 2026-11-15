import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/bloc/load_state.dart';
import '../../../core/color/app_colors.dart';
import '../../../core/color/status_colors.dart';
import '../../../core/component/app_charts.dart';
import '../../../core/component/component.dart';
import '../../../core/di/injector.dart';
import '../../../core/network/app_exception.dart';
import '../../../core/style/style.dart';
import '../../../core/enums/app_enums.dart';
import '../../../core/navigation/app_router.dart';
import '../../../core/utils/formatters.dart';
import 'widgets/report_insight_card.dart';
import 'widgets/sales_heatmap.dart';
import '../../auth/presentation/session/session_cubit.dart';
import '../domain/entities/report.dart';
import 'reports_cubit.dart';
import 'widgets/growth_chip.dart';

/// Báo cáo doanh thu và sản phẩm: chủ / quản lý xem của cửa hàng mình, ADMIN chỉ xem (chọn [storeId] nếu cần).
@RoutePage()
class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key, this.storeId, this.embedded = false});

  final int? storeId;

  /// Nhúng làm một tab của khung làm việc (không có nút quay lại).
  final bool embedded;

  @override
  Widget build(BuildContext context) {
    final admin = getIt<SessionCubit>().session?.role.isAdmin ?? false;
    return BlocProvider(
      create: (_) => getIt<ReportsCubit>().init(storeId: storeId, storeRanking: admin)..load(),
      child: _ReportsView(embedded: embedded),
    );
  }
}

class _ReportsView extends StatefulWidget {
  const _ReportsView({required this.embedded});

  final bool embedded;

  @override
  State<_ReportsView> createState() => _ReportsViewState();
}

class _ReportsViewState extends State<_ReportsView> {
  bool _exporting = false;

  Future<void> _pickRange(ReportsCubit cubit) async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(now.year - 5),
      lastDate: now,
      initialDateRange: DateTimeRange(start: cubit.range.from, end: cubit.range.to),
      helpText: 'Chọn khoảng thời gian',
      saveText: 'Áp dụng',
    );
    if (picked != null) await cubit.selectRange(picked.start, picked.end);
  }

  Future<void> _export(ReportsCubit cubit) async {
    if (_exporting) return;
    setState(() => _exporting = true);
    try {
      final name = await cubit.exportExcel();
      if (!mounted) return;
      if (name == null) {
        AppToast.info(context, 'Đã huỷ lưu tệp');
      } else {
        AppToast.success(context, 'Đã lưu $name');
      }
    } catch (error) {
      if (mounted) AppToast.error(context, AppException.from(error).message);
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ReportsCubit>();
    return AppPage(
      title: 'Báo cáo',
      automaticallyImplyLeading: !widget.embedded,
      actions: [
        IconButton(
          tooltip: 'Xuất Excel',
          onPressed: _exporting ? null : () => _export(cubit),
          icon: _exporting
              ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
              : const Icon(Icons.download_rounded),
        ),
      ],
      body: BlocBuilder<ReportsCubit, LoadState<ReportBundle>>(
        builder: (context, state) {
          final bundle = state.data;
          return RefreshIndicator(
            onRefresh: cubit.load,
            child: ListView(
              padding: AppSpacing.page,
              children: [
                _PeriodCard(cubit: cubit, onPickRange: () => _pickRange(cubit)),
                const Gap(AppSpacing.md),
                if (bundle == null)
                  SizedBox(
                    height: 320,
                    child: state.isFailure
                        ? AppFailureView.fromState(state, onRetry: cubit.load)
                        : const AppLoadingView(),
                  )
                else ...[
                  _Metrics(summary: bundle.summary),
                  if (bundle.summary.hasUncostedSales) ...[
                    const Gap(AppSpacing.sm),
                    _UncostedNotice(quantity: bundle.summary.uncostedQuantity),
                  ],
                  const Gap(AppSpacing.md),
                  ReportInsightCard(
                    key: ValueKey('${cubit.range.from}|${cubit.range.to}|${cubit.storeId}'),
                    from: cubit.range.from,
                    to: cubit.range.to,
                    storeId: cubit.storeId,
                  ),
                  const Gap(AppSpacing.md),
                  _Section(
                    title: 'Doanh thu theo ${cubit.groupBy.label.toLowerCase()}',
                    child: AppBarChart(
                      points: [
                        for (final p in bundle.series)
                          ChartPoint(_periodLabel(p.period, cubit.groupBy), p.netRevenue, tooltip: p.period),
                      ],
                    ),
                  ),
                  if (bundle.stores.isNotEmpty)
                    _Section(
                      title: 'Xếp hạng cửa hàng',
                      note: 'Chạm một cửa hàng để xem báo cáo riêng.',
                      child: Column(
                        children: [for (final s in bundle.stores.take(10)) StoreRankingRow(store: s)],
                      ),
                    ),
                  _Section(
                    title: 'Sản phẩm bán chạy',
                    child: RankedBarList(
                      items: [
                        for (final p in bundle.topProducts)
                          RankedBar(
                            label: p.productName,
                            value: p.revenue,
                            caption: [
                              'Đã bán ${p.quantitySold}',
                              if (p.profit != null) 'lãi gộp ${Fmt.money(p.profit)}' else 'chưa đủ giá vốn',
                            ].join(' · '),
                          ),
                      ],
                    ),
                  ),
                  _Section(
                    title: 'Lượt xem & chuyển đổi',
                    note: 'Lượt khách mở trang sản phẩm trong kỳ; chuyển đổi = số đơn / lượt xem.',
                    child: RankedBarList(
                      items: [
                        for (final v in bundle.productViews)
                          RankedBar(
                            label: v.productName,
                            value: v.views.toDouble(),
                            caption: '${Fmt.number(v.orders)} đơn · chuyển đổi ${Fmt.percent(v.conversionRate)}',
                          ),
                      ],
                      valueFormatter: (value) => '${Fmt.number(value)} lượt',
                      color: AppColors.transit,
                    ),
                  ),
                  _Section(
                    title: 'Doanh thu theo danh mục',
                    child: RankedBarList(
                      items: [
                        for (final c in bundle.categories)
                          RankedBar(label: c.categoryName, value: c.revenue, caption: 'Đã bán ${c.quantitySold}'),
                      ],
                      color: AppColors.info,
                    ),
                  ),
                  if (!bundle.breakdown.isEmpty)
                    _Section(
                      title: 'Kênh bán & thanh toán',
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          RankedBarList(
                            items: [
                              for (final s in bundle.breakdown.byChannel)
                                RankedBar(
                                  label: s.label,
                                  value: s.revenue,
                                  caption: '${Fmt.number(s.ordersCount)} đơn · ${Fmt.percent(s.share)} doanh thu',
                                ),
                            ],
                            color: AppColors.primary,
                          ),
                          const Divider(height: AppSpacing.lg),
                          RankedBarList(
                            items: [
                              for (final s in bundle.breakdown.byPaymentMethod)
                                RankedBar(
                                  label: s.label,
                                  value: s.revenue,
                                  caption: '${Fmt.number(s.ordersCount)} đơn · ${Fmt.percent(s.share)} doanh thu',
                                ),
                            ],
                            color: AppColors.info,
                          ),
                        ],
                      ),
                    ),
                  _Section(
                    title: 'Khách hàng mua nhiều nhất',
                    child: RankedBarList(
                      items: [
                        for (final c in bundle.topCustomers)
                          RankedBar(
                            label: c.name,
                            value: c.totalSpent,
                            caption: [
                              '${c.ordersCount} đơn',
                              if ((c.phone ?? '').isNotEmpty) c.phone!,
                            ].join(' · '),
                          ),
                      ],
                      color: AppColors.success,
                    ),
                  ),
                  if (bundle.staff.isNotEmpty)
                    _Section(
                      title: 'Hiệu suất nhân viên',
                      note: 'Chỉ tính đơn tạo tại quầy.',
                      child: RankedBarList(
                        items: [
                          for (final s in bundle.staff)
                            RankedBar(
                              label: '${s.name} (${s.role.label})',
                              value: s.revenue,
                              caption: '${s.ordersCount} đơn',
                            ),
                        ],
                        color: AppColors.warning,
                      ),
                    ),
                  _Section(
                    title: 'Tỷ lệ huỷ đơn',
                    child: Row(
                      children: [
                        PercentRing(percent: bundle.cancellation.rate, size: 96, color: AppColors.danger),
                        const Gap(AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Tổng đơn: ${Fmt.number(bundle.cancellation.totalOrders)}', style: AppTextStyles.body),
                              const Gap(4),
                              Text('Đã huỷ: ${Fmt.number(bundle.cancellation.cancelledOrders)}', style: AppTextStyles.body),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  _Section(
                    title: 'Khách mới & quay lại',
                    note: 'Theo đơn hoàn thành trong kỳ: khách mua lần đầu ở cửa hàng và khách đã từng mua trước kỳ.',
                    child: CustomerMixView(mix: bundle.customerMix),
                  ),
                  _Section(
                    title: 'Giờ vàng',
                    note: 'Đơn đặt trong kỳ (trừ đơn huỷ) theo thứ và giờ — chọn giờ chạy khuyến mãi, trực chat.',
                    child: SalesHeatmap(data: bundle.salesByTime),
                  ),
                  _Section(
                    title: 'Sắp hết hàng',
                    child: bundle.lowStock.isEmpty
                        ? Text('Tồn kho đang ổn định.', style: AppTextStyles.bodySmall)
                        : Column(children: [for (final item in bundle.lowStock) _LowStockRow(item: item)]),
                  ),
                  _Section(
                    title: 'Nên nhập thêm',
                    note: 'Theo tốc độ bán ${ReportBundle.restockDays} ngày qua (không theo kỳ đang chọn): hàng sẽ hết trong '
                        '2 tuần, số nên nhập để đủ bán ${ReportBundle.restockCoverDays} ngày, sắp hết trước.',
                    child: bundle.restock.isEmpty
                        ? Text('Chưa có mặt hàng nào cần nhập thêm.', style: AppTextStyles.bodySmall)
                        : Column(children: [for (final item in bundle.restock) RestockRow(item: item)]),
                  ),
                  _Section(
                    title: 'Hàng chậm bán',
                    note: 'Còn tồn kho mà ${ReportBundle.slowMoverDays} ngày qua không có đơn nào (không theo kỳ đang '
                        'chọn), vốn nằm trong kho nhiều nhất trước — cân nhắc giảm giá để xả hàng.',
                    child: bundle.slowMovers.isEmpty
                        ? Text('Không có hàng tồn lâu không bán.', style: AppTextStyles.bodySmall)
                        : Column(children: [for (final item in bundle.slowMovers) _SlowMoverRow(item: item)]),
                  ),
                  Text(
                    'Doanh thu tính trên các đơn đã hoàn thành, ghi nhận vào ngày hoàn thành. '
                    'Lợi nhuận gộp = doanh thu thực thu − giá vốn lúc bán.',
                    style: AppTextStyles.caption,
                    textAlign: TextAlign.center,
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  /// Rút gọn nhãn trục: "2026-09-19" → "19/09", "2026-09" → "T9", "2026-W38" → "Tuần 38".
  static String _periodLabel(String period, ReportGroupBy groupBy) {
    switch (groupBy) {
      case ReportGroupBy.day:
        final d = DateTime.tryParse(period);
        return d == null ? period : Fmt.dayMonth(d);
      case ReportGroupBy.week:
        final week = period.split('-W');
        return week.length == 2 ? 'Tuần ${int.tryParse(week[1]) ?? week[1]}' : period;
      case ReportGroupBy.month:
        final parts = period.split('-');
        return parts.length == 2 ? Fmt.monthShort(int.tryParse(parts[1]) ?? 0) : period;
      case ReportGroupBy.year:
        return period;
    }
  }
}

/// Một cửa hàng trong bảng xếp hạng: hạng, tên, doanh thu, thị phần, số đơn, tỉ lệ huỷ, điểm đánh giá.
class StoreRankingRow extends StatelessWidget {
  const StoreRankingRow({super.key, required this.store});

  final StoreRanking store;

  @override
  Widget build(BuildContext context) {
    final s = store;
    final caption = [
      '${Fmt.number(s.completedOrders)} đơn xong',
      if (s.placedOrders > 0) 'huỷ ${Fmt.percent(s.cancelRate)}',
      if (s.ratingAverage != null) '★ ${s.ratingAverage!.toStringAsFixed(1)}',
      if (s.suspended) 'bị đình chỉ' else if (s.paused) 'đang tạm nghỉ',
    ].join(' · ');
    return InkWell(
      borderRadius: AppRadius.smAll,
      onTap: () => context.router.push(ReportsRoute(storeId: s.storeId)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
        child: Row(
          children: [
            CircleAvatar(
              radius: 13,
              backgroundColor: s.rank <= 3 ? AppColors.primary : AppColors.surfaceSunk,
              child: Text(
                '${s.rank}',
                style: AppTextStyles.caption.colored(s.rank <= 3 ? Colors.white : AppColors.inkSecondary),
              ),
            ),
            const Gap(AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(s.name, style: AppTextStyles.bodyMedium, maxLines: 1, overflow: TextOverflow.ellipsis),
                  Text(caption, style: AppTextStyles.caption, maxLines: 1, overflow: TextOverflow.ellipsis),
                ],
              ),
            ),
            const Gap(AppSpacing.xs),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(Fmt.moneyCompact(s.revenue), style: AppTextStyles.bodyStrong),
                Text(Fmt.percent(s.revenueShare), style: AppTextStyles.caption),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _PeriodCard extends StatelessWidget {
  const _PeriodCard({required this.cubit, required this.onPickRange});

  final ReportsCubit cubit;
  final VoidCallback onPickRange;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ReportsCubit, LoadState<ReportBundle>>(
      buildWhen: (a, b) => a.status != b.status,
      builder: (context, _) {
        final range = cubit.range;
        return AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xxs,
                children: [
                  for (final preset in ReportPreset.values)
                    ChoiceChip(
                      label: Text(preset.label),
                      selected: cubit.preset == preset,
                      onSelected: (_) => preset == ReportPreset.custom ? onPickRange() : cubit.selectPreset(preset),
                    ),
                ],
              ),
              const Gap(AppSpacing.xs),
              InkWell(
                onTap: onPickRange,
                borderRadius: AppRadius.smAll,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    children: [
                      const Icon(Icons.date_range_rounded, size: 18, color: AppColors.inkTertiary),
                      const Gap(AppSpacing.xs),
                      Flexible(
                        child: Text(
                          '${Fmt.date(range.from)} – ${Fmt.date(range.to)} · ${range.days} ngày',
                          style: AppTextStyles.bodyMedium,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const Gap(AppSpacing.xxs),
              Wrap(
                spacing: AppSpacing.xs,
                children: [
                  for (final group in ReportGroupBy.values)
                    ChoiceChip(
                      label: Text('Theo ${group.label.toLowerCase()}'),
                      selected: cubit.groupBy == group,
                      onSelected: (_) => cubit.selectGroupBy(group),
                    ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Metrics extends StatelessWidget {
  const _Metrics({required this.summary});

  final RevenueSummary summary;

  @override
  Widget build(BuildContext context) {
    final previous = summary.previous;
    final profit = summary.grossProfit;
    final cards = [
      _MetricCard(
        label: 'Doanh thu',
        value: Fmt.money(summary.netRevenue),
        icon: Icons.payments_outlined,
        color: AppColors.primary,
        footer: previous == null
            ? null
            : GrowthChip(percent: summary.revenueGrowth, against: 'kỳ trước', previous: previous.netRevenue),
      ),
      _MetricCard(
        label: 'Lợi nhuận gộp',
        value: profit == null ? '—' : Fmt.money(profit),
        icon: Icons.savings_outlined,
        color: profit != null && profit < 0 ? AppColors.danger : AppColors.success,
        footer: previous == null
            ? null
            : GrowthChip(percent: summary.profitGrowth, against: 'kỳ trước', previous: previous.grossProfit),
      ),
      _MetricCard(
        label: 'Số đơn',
        value: Fmt.number(summary.ordersCount),
        icon: Icons.receipt_long_outlined,
        color: AppColors.info,
        footer: previous == null
            ? null
            : GrowthChip(
                percent: summary.ordersGrowth,
                against: 'kỳ trước',
                previous: previous.ordersCount.toDouble(),
                money: false,
              ),
      ),
      _MetricCard(
        label: 'Biên lợi nhuận gộp',
        value: summary.profitMargin == null ? '—' : Fmt.percent(summary.profitMargin),
        icon: Icons.pie_chart_outline_rounded,
        color: AppColors.success,
        footer: Text('Giá vốn ${Fmt.money(summary.costOfGoods)}', style: AppTextStyles.caption),
      ),
      _MetricCard(
        label: 'Giá trị TB / đơn',
        value: Fmt.money(summary.averageOrderValue),
        icon: Icons.trending_up_rounded,
        color: AppColors.info,
      ),
      if (summary.refundTotal > 0)
        _MetricCard(
          label: 'Hoàn tiền trả hàng',
          value: Fmt.money(summary.refundTotal),
          icon: Icons.assignment_return_outlined,
          color: AppColors.danger,
          footer: Text(
            '${summary.refundCount} yêu cầu · còn ${Fmt.money(summary.netAfterRefunds)}',
            style: AppTextStyles.caption,
          ),
        ),
      _MetricCard(
        label: 'Giảm giá',
        value: Fmt.money(summary.discountTotal),
        icon: Icons.local_offer_outlined,
        color: AppColors.warning,
        footer: Text(
          [
            'Tiền hàng gốc ${Fmt.money(summary.grossRevenue)}',
            if (summary.shippingTotal > 0) 'Phí giao khách trả ${Fmt.money(summary.shippingTotal)}',
            if (summary.coinsTotal > 0) 'Trong đó khách dùng xu ${Fmt.money(summary.coinsTotal)}',
          ].join('\n'),
          style: AppTextStyles.caption,
        ),
      ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final width = (constraints.maxWidth - AppSpacing.sm) / 2;
            return Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [for (final card in cards) SizedBox(width: width, child: card)],
            );
          },
        ),
        if (previous?.from != null && previous?.to != null) ...[
          const Gap(AppSpacing.xs),
          Text(
            'Kỳ trước để so: ${Fmt.date(previous!.from)} – ${Fmt.date(previous.to)}',
            style: AppTextStyles.caption,
          ),
        ],
      ],
    );
  }
}

/// Có món đã bán chưa có giá vốn: lợi nhuận đang cao hơn thực tế — chỉ chỗ cập nhật.
class _UncostedNotice extends StatelessWidget {
  const _UncostedNotice({required this.quantity});

  final int quantity;

  @override
  Widget build(BuildContext context) {
    final canFix = getIt<SessionCubit>().session?.role.isStoreManager ?? false;
    return InkWell(
      borderRadius: AppRadius.smAll,
      onTap: canFix ? () => context.router.push(InventoryRoute()) : null,
      child: NoticeBanner(
        text: '$quantity sản phẩm bán ra trong kỳ chưa có giá vốn nên lợi nhuận đang cao hơn thực tế.'
            '${canFix ? ' Chạm để cập nhật giá vốn ở Kho hàng.' : ''}',
        tone: StatusTone.warning,
        icon: Icons.warning_amber_rounded,
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    this.footer,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final Widget? footer;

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
          if (footer != null) ...[
            const Gap(AppSpacing.xxs),
            footer!,
          ],
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child, this.note});

  final String title;
  final String? note;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: AppTextStyles.subtitle),
            if (note != null) Text(note!, style: AppTextStyles.caption),
            const Gap(AppSpacing.sm),
            child,
          ],
        ),
      ),
    );
  }
}

/// Hai thanh khách mới / quay lại: số khách, doanh thu, tỉ lệ.
class CustomerMixView extends StatelessWidget {
  const CustomerMixView({super.key, required this.mix});

  final CustomerMix mix;

  @override
  Widget build(BuildContext context) {
    if (mix.customers == 0) return Text('Kỳ này chưa có khách nào hoàn thành đơn.', style: AppTextStyles.bodySmall);
    final total = mix.newRevenue + mix.returningRevenue;
    Widget bar(String label, int count, double revenue, Color color) => Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(child: Text('$label · ${Fmt.number(count)} khách', style: AppTextStyles.bodyMedium)),
                  Text(Fmt.money(revenue), style: AppTextStyles.bodyStrong),
                ],
              ),
              const Gap(AppSpacing.xxs),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: total <= 0 ? 0 : revenue / total,
                  minHeight: 8,
                  color: color,
                  backgroundColor: AppColors.surfaceSunk,
                ),
              ),
            ],
          ),
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        bar('Khách mới', mix.newCustomers, mix.newRevenue, AppColors.primary),
        bar('Khách quay lại', mix.returningCustomers, mix.returningRevenue, AppColors.success),
        Text(
          [
            if (mix.newShare != null) '${Fmt.percent(mix.newShare)} doanh thu từ khách mới',
            if (mix.returningRate != null) '${Fmt.percent(mix.returningRate)} khách là khách quay lại',
            if (mix.guestOrders > 0) '${mix.guestOrders} đơn tại quầy không gắn khách',
          ].join(' · '),
          style: AppTextStyles.caption,
        ),
      ],
    );
  }
}

/// Một dòng "Nên nhập thêm": tồn, tốc độ bán, còn bao lâu thì hết; bên phải số nên nhập và tiền nhập ước tính.
class RestockRow extends StatelessWidget {
  const RestockRow({super.key, required this.item});

  final RestockSuggestion item;

  @override
  Widget build(BuildContext context) {
    final urgent = item.daysLeft <= 3;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.productName, style: AppTextStyles.bodyMedium, maxLines: 1, overflow: TextOverflow.ellipsis),
                Text(
                  [
                    if (item.variantLabel.isNotEmpty) item.variantLabel,
                    'Tồn ${Fmt.number(item.quantity)}',
                    'bán ~${item.perDayText}/ngày',
                  ].join(' · '),
                  style: AppTextStyles.caption,
                ),
                Text(item.runOutText,
                    style: AppTextStyles.caption.colored(urgent ? AppColors.danger : AppColors.warning)),
              ],
            ),
          ),
          const Gap(AppSpacing.xs),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('+${Fmt.number(item.suggestedQuantity)}', style: AppTextStyles.bodyStrong),
              Text(item.estimatedCost == null ? 'chưa có giá vốn' : '≈ ${Fmt.money(item.estimatedCost)}',
                  style: AppTextStyles.caption),
            ],
          ),
        ],
      ),
    );
  }
}

class _SlowMoverRow extends StatelessWidget {
  const _SlowMoverRow({required this.item});

  final SlowMover item;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.productName, style: AppTextStyles.bodyMedium, maxLines: 1, overflow: TextOverflow.ellipsis),
                Text(
                  [if (item.variantLabel.isNotEmpty) item.variantLabel, 'Tồn ${Fmt.number(item.quantity)}', item.lastSaleText]
                      .join(' · '),
                  style: AppTextStyles.caption,
                ),
                if (item.hidden) Text('Đang ẩn với khách', style: AppTextStyles.caption.colored(AppColors.warning)),
              ],
            ),
          ),
          const Gap(AppSpacing.xs),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                item.stockValue > 0 ? Fmt.money(item.stockValue) : '—',
                style: AppTextStyles.bodyStrong,
              ),
              Text(item.stockValue > 0 ? 'vốn tồn' : 'chưa có giá vốn', style: AppTextStyles.caption),
            ],
          ),
        ],
      ),
    );
  }
}

class _LowStockRow extends StatelessWidget {
  const _LowStockRow({required this.item});

  final LowStockItem item;

  @override
  Widget build(BuildContext context) {
    final empty = item.quantity <= 0;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.productName, style: AppTextStyles.bodyMedium, maxLines: 1, overflow: TextOverflow.ellipsis),
                if (item.variantLabel.isNotEmpty) Text(item.variantLabel, style: AppTextStyles.caption),
              ],
            ),
          ),
          StatusBadge(
            label: empty ? 'Hết hàng' : 'Còn ${item.quantity} / tối thiểu ${item.minQuantity}',
            tone: empty ? StatusTone.danger : StatusTone.warning,
          ),
        ],
      ),
    );
  }
}

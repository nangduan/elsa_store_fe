import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../core/bloc/load_state.dart';
import '../../../core/bloc/paged_cubit.dart';
import '../../../core/color/app_colors.dart';
import '../../../core/color/status_colors.dart';
import '../../../core/component/component.dart';
import '../../../core/di/injector.dart';
import '../../../core/navigation/app_router.dart';
import '../../../core/network/paged.dart';
import '../../../core/style/style.dart';
import '../../../core/utils/formatters.dart';
import '../domain/entities/inventory.dart';
import '../domain/usecases/inventory_usecases.dart';
import 'widgets/stock_adjust_sheet.dart';

/// Danh sách kho: tìm theo tên / SKU / màu / size, lọc theo tình trạng.
@injectable
class StockListCubit extends PagedCubit<StockItem> {
  StockListCubit(this._stock, this._adjust, this._stopTracking) : super(pageSize: 20);

  final GetStock _stock;
  final AdjustStock _adjust;
  final StopTrackingStock _stopTracking;

  String keyword = '';
  StockFilter filter = StockFilter.all;

  @override
  Future<Paged<StockItem>> fetch({required int page, required int size}) =>
      _stock(keyword: keyword, filter: filter, page: page, size: size);

  Future<void> search(String value) {
    keyword = value.trim();
    return load();
  }

  Future<void> selectFilter(StockFilter value) {
    filter = value;
    return load();
  }

  Future<ActionResult<StockItem>> adjust(
    StockItem item, {
    int? quantity,
    int? minQuantity,
    double? costPrice,
    String? note,
  }) async {
    final result = await runAction(
      () => _adjust(item.variantId, quantity: quantity, minQuantity: minQuantity, costPrice: costPrice, note: note),
    );
    if (result.isSuccess) _replace(result.value!);
    return result;
  }

  Future<ActionResult<StockItem>> stopTracking(StockItem item) async {
    final result = await runAction(() => _stopTracking(item.variantId));
    if (result.isSuccess) _replace(result.value!);
    return result;
  }

  /// Cập nhật tại chỗ, không tải lại cả danh sách (giữ vị trí cuộn).
  void _replace(StockItem updated) {
    if (isClosed) return;
    emit(state.copyWith(
      items: [for (final item in state.items) item.variantId == updated.variantId ? updated : item],
    ));
  }
}

@injectable
class StockOverviewCubit extends LoadCubit<StockOverview> {
  StockOverviewCubit(this._overview);

  final GetStockOverview _overview;

  @override
  Future<void> load() => guard(_overview.call);
}

/// Kho hàng của cửa hàng (chủ / quản lý): tồn kho từng biến thể, giá vốn, giá trị kho; kiểm kê và xem thẻ kho.
@RoutePage()
class InventoryScreen extends StatelessWidget {
  const InventoryScreen({super.key, this.initialFilter = StockFilter.all});

  /// Mở sẵn một bộ lọc (ví dụ từ cảnh báo "sắp hết hàng" ở trang tổng quan).
  final StockFilter initialFilter;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => getIt<StockListCubit>()..selectFilter(initialFilter)),
        BlocProvider(create: (_) => getIt<StockOverviewCubit>()..load()),
      ],
      child: const _InventoryView(),
    );
  }
}

class _InventoryView extends StatefulWidget {
  const _InventoryView();

  @override
  State<_InventoryView> createState() => _InventoryViewState();
}

class _InventoryViewState extends State<_InventoryView> {
  final _search = TextEditingController();
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  void _onSearch(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      if (mounted) context.read<StockListCubit>().search(value);
    });
  }

  Future<void> _refresh() async {
    await Future.wait([
      context.read<StockListCubit>().load(),
      context.read<StockOverviewCubit>().load(),
    ]);
  }

  Future<void> _openItem(StockItem item) async {
    final action = await AppDialogs.choose<String>(
      context,
      title: [item.productName, if (item.options.isNotEmpty) item.options].join(' · '),
      choices: [
        AppChoice(
          value: 'adjust',
          label: item.tracked ? 'Kiểm kê / chỉnh tồn kho' : 'Bắt đầu theo dõi kho',
          description: 'Số lượng thực tế, mức cảnh báo, giá vốn',
          icon: Icons.fact_check_outlined,
        ),
        const AppChoice(value: 'history', label: 'Thẻ kho', description: 'Lịch sử nhập, bán, hoàn, kiểm kê', icon: Icons.history_rounded),
        if (item.tracked)
          const AppChoice(
            value: 'stop',
            label: 'Ngừng theo dõi kho',
            description: 'Biến thể sẽ bán không giới hạn số lượng',
            icon: Icons.do_not_disturb_on_outlined,
            destructive: true,
          ),
      ],
    );
    if (!mounted || action == null) return;
    switch (action) {
      case 'adjust':
        await _adjust(item);
      case 'history':
        await context.router.push(StockHistoryRoute(variantId: item.variantId, title: item.productName, options: item.options));
      case 'stop':
        await _stop(item);
    }
  }

  Future<void> _adjust(StockItem item) async {
    final values = await AppDialogs.sheet<StockAdjustValues>(
      context,
      title: item.tracked ? 'Kiểm kê' : 'Bắt đầu theo dõi kho',
      builder: (_) => StockAdjustSheet(item: item),
    );
    if (values == null || !mounted) return;
    final result = await AppAction.run(
      context,
      () => context.read<StockListCubit>().adjust(
            item,
            quantity: values.quantity,
            minQuantity: values.minQuantity,
            costPrice: values.costPrice,
            note: values.note,
          ),
      successMessage: 'Đã cập nhật kho',
    );
    if (result.isSuccess && mounted) context.read<StockOverviewCubit>().load();
  }

  Future<void> _stop(StockItem item) async {
    final ok = await AppDialogs.confirm(
      context,
      title: 'Ngừng theo dõi kho?',
      message: 'Biến thể này sẽ bán không giới hạn số lượng cho tới khi bạn nhập hàng hoặc kiểm kê lại. '
          'Thẻ kho vẫn được giữ.',
      confirmLabel: 'Ngừng theo dõi',
      destructive: true,
    );
    if (!ok || !mounted) return;
    final result = await AppAction.run(
      context,
      () => context.read<StockListCubit>().stopTracking(item),
      successMessage: 'Đã ngừng theo dõi kho',
    );
    if (result.isSuccess && mounted) context.read<StockOverviewCubit>().load();
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<StockListCubit>();
    return AppPage(
      title: 'Kho hàng',
      actions: [
        IconButton(
          tooltip: 'Phiếu nhập hàng',
          icon: const Icon(Icons.move_to_inbox_outlined),
          onPressed: () async {
            await context.router.push(const PurchaseOrdersRoute());
            if (mounted) unawaited(_refresh());
          },
        ),
      ],
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: BlocBuilder<StockOverviewCubit, LoadState<StockOverview>>(
              builder: (context, state) => _OverviewCard(overview: state.data),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: AppTextField(
              label: 'Tìm theo tên, SKU, màu, size',
              controller: _search,
              prefixIcon: Icons.search_rounded,
              textInputAction: TextInputAction.search,
              onChanged: _onSearch,
              onSubmitted: (value) => cubit.search(value),
            ),
          ),
          BlocBuilder<StockListCubit, PagedState<StockItem>>(
            buildWhen: (a, b) => a.status != b.status,
            builder: (context, _) => SizedBox(
              height: 48,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  for (final filter in StockFilter.values)
                    Padding(
                      padding: const EdgeInsets.only(right: AppSpacing.xs),
                      child: ChoiceChip(
                        label: Text(filter.label),
                        selected: cubit.filter == filter,
                        onSelected: (_) => cubit.selectFilter(filter),
                      ),
                    ),
                ],
              ),
            ),
          ),
          Expanded(
            child: BlocBuilder<StockListCubit, PagedState<StockItem>>(
              builder: (context, state) => PagedListView<StockItem>(
                state: state,
                onRefresh: _refresh,
                onLoadMore: cubit.loadMore,
                empty: AppEmptyView(
                  title: cubit.keyword.isEmpty ? 'Không có biến thể nào' : 'Không tìm thấy',
                  message: cubit.filter == StockFilter.all
                      ? 'Thêm sản phẩm và biến thể ở mục Sản phẩm để quản lý kho.'
                      : 'Không có biến thể nào ở mục "${cubit.filter.label}".',
                  showButton: false,
                ),
                itemBuilder: (context, item) => _StockTile(item: item, onTap: () => _openItem(item)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OverviewCard extends StatelessWidget {
  const _OverviewCard({required this.overview});

  final StockOverview? overview;

  @override
  Widget build(BuildContext context) {
    final o = overview;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: _Figure(
                  label: 'Giá trị tồn (giá vốn)',
                  value: o == null ? '—' : Fmt.money(o.stockValue),
                  emphasis: true,
                ),
              ),
              Expanded(
                child: _Figure(label: 'Theo giá bán', value: o == null ? '—' : Fmt.money(o.retailValue)),
              ),
            ],
          ),
          const Gap(AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xxs,
            children: [
              StatusBadge(label: '${Fmt.number(o?.totalUnits ?? 0)} sản phẩm trong kho', tone: StatusTone.brand),
              if ((o?.lowStockVariants ?? 0) > 0)
                StatusBadge(label: '${o!.lowStockVariants} sắp hết', tone: StatusTone.warning),
              if ((o?.outOfStockVariants ?? 0) > 0)
                StatusBadge(label: '${o!.outOfStockVariants} hết hàng', tone: StatusTone.danger),
              if ((o?.untrackedVariants ?? 0) > 0)
                StatusBadge(label: '${o!.untrackedVariants} chưa theo dõi', tone: StatusTone.neutral),
            ],
          ),
          if ((o?.uncostedVariants ?? 0) > 0) ...[
            const Gap(AppSpacing.sm),
            NoticeBanner(
              text: '${o!.uncostedVariants} biến thể còn hàng chưa có giá vốn — giá trị kho và lợi nhuận chưa đầy đủ. '
                  'Chạm vào biến thể để nhập giá vốn, hoặc nhập hàng qua phiếu nhập.',
              tone: StatusTone.warning,
              icon: Icons.warning_amber_rounded,
            ),
          ],
        ],
      ),
    );
  }
}

class _Figure extends StatelessWidget {
  const _Figure({required this.label, required this.value, this.emphasis = false});

  final String label;
  final String value;
  final bool emphasis;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyles.caption),
        const Gap(2),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            value,
            style: AppTextStyles.money.copyWith(fontSize: emphasis ? 18 : 15).colored(
                  emphasis ? AppColors.primary : AppColors.ink,
                ),
          ),
        ),
      ],
    );
  }
}

class _StockTile extends StatelessWidget {
  const _StockTile({required this.item, required this.onTap});

  final StockItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final details = [
      if (item.options.isNotEmpty) item.options,
      if ((item.sku ?? '').isNotEmpty) item.sku!,
    ].join(' · ');
    return AppCard(
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          NetworkThumb(path: item.imageUrl, size: 52),
          const Gap(AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.productName, style: AppTextStyles.bodyStrong, maxLines: 1, overflow: TextOverflow.ellipsis),
                if (details.isNotEmpty) Text(details, style: AppTextStyles.caption, maxLines: 1, overflow: TextOverflow.ellipsis),
                const Gap(AppSpacing.xxs),
                Text(
                  item.costPrice == null
                      ? 'Chưa có giá vốn · Giá bán ${Fmt.money(item.price)}'
                      : 'Giá vốn ${Fmt.money(item.costPrice)} · Giá bán ${Fmt.money(item.price)}',
                  style: AppTextStyles.caption.colored(item.costPrice == null ? AppColors.warning : AppColors.inkSecondary),
                ),
              ],
            ),
          ),
          const Gap(AppSpacing.xs),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                item.tracked ? Fmt.number(item.quantity) : '∞',
                style: AppTextStyles.title.colored(item.status.tone.colors.foreground),
              ),
              if (item.tracked && (item.minQuantity ?? 0) > 0)
                Text('tối thiểu ${item.minQuantity}', style: AppTextStyles.caption),
              const Gap(AppSpacing.xxs),
              StatusBadge(label: item.status.label, tone: item.status.tone),
            ],
          ),
        ],
      ),
    );
  }
}

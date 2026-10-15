import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/load_state.dart';
import '../../../../core/bloc/paged_cubit.dart';
import '../../../../core/component/component.dart';
import '../../../../core/di/injector.dart';
import '../../../../core/enums/app_enums.dart';
import '../../../../core/navigation/app_router.dart';
import '../../../../core/network/app_exception.dart';
import '../../../../core/style/style.dart';
import '../../../../core/utils/file_saver.dart';
import '../../../../core/utils/formatters.dart';
import '../../../auth/presentation/session/session_cubit.dart';
import '../../../chat/presentation/chat_entry.dart';
import '../../../notification/services/notification_events.dart';
import '../../data/models/order_response.dart';
import '../../domain/repositories/order_repository.dart';
import '../cubit/order_cubit.dart';
import '../widgets/order_widgets.dart';

/// Đơn hàng. Khách thấy đơn của mình; người của cửa hàng thấy đơn của cửa hàng (và lập đơn tại quầy);
/// ADMIN chỉ xem. [embedded]: nằm trong một tab nên không có nút quay lại. Danh sách tải theo trang từ BE, lọc theo
/// trạng thái và tìm theo mã đơn / tên / số điện thoại ngay trên BE.
@RoutePage()
class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key, this.embedded = false, this.initialFilter = 0});

  final bool embedded;

  /// Bộ lọc mở sẵn: 0 tất cả, 1 chờ xác nhận, 2 đã xác nhận, 3 đang giao, 4 hoàn thành, 5 đã huỷ.
  final int initialFilter;

  @override
  Widget build(BuildContext context) {
    final role = getIt<SessionCubit>().session?.role ?? Role.user;
    final filter = initialFilter.clamp(0, _OrdersViewState.filters.length - 1);
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => getIt<OrdersCubit>()..filter(status: () => _OrdersViewState.filters[filter].$2),
        ),
        BlocProvider(create: (_) => getIt<OrderCountsCubit>()..load()),
      ],
      child: _OrdersView(
        embedded: embedded,
        storeSide: role.isStoreRole || role.isAdmin,
        canCreate: role.isStoreRole,
        canExport: role.canViewReports,
        initialFilter: filter,
      ),
    );
  }
}

class _OrdersView extends StatefulWidget {
  const _OrdersView({
    required this.embedded,
    required this.storeSide,
    required this.canCreate,
    this.canExport = false,
    this.initialFilter = 0,
  });

  final bool embedded;
  final bool storeSide;
  final bool canCreate;

  /// Chủ / quản lý / ADMIN tải danh sách đơn ra Excel (có SĐT, địa chỉ khách nên nhân viên không có).
  final bool canExport;
  final int initialFilter;

  @override
  State<_OrdersView> createState() => _OrdersViewState();
}

class _OrdersViewState extends State<_OrdersView> {
  /// Nhãn và tên trạng thái của BE (`null` = tất cả).
  static const filters = <(String, String?)>[
    ('Tất cả', null),
    ('Chờ xác nhận', 'CHUA_XAC_NHAN'),
    ('Đã xác nhận', 'DA_XAC_NHAN'),
    ('Đang giao', 'DANG_GIAO'),
    ('Hoàn thành', 'HOAN_THANH'),
    ('Đã huỷ', 'DA_HUY'),
  ];

  late int _selected = widget.initialFilter;
  bool _exporting = false;
  final _search = TextEditingController();
  Timer? _debounce;
  StreamSubscription<void>? _events;

  @override
  void initState() {
    super.initState();
    // Có thông báo mới (đơn mới, đơn được xác nhận…) thì tải lại danh sách ngầm.
    _events = getIt<NotificationEvents>().onChanged.listen((_) {
      if (mounted) _refresh();
    });
  }

  @override
  void dispose() {
    _events?.cancel();
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  void _refresh() {
    context.read<OrdersCubit>().refresh();
    context.read<OrderCountsCubit>().load();
  }

  void _select(int index) {
    if (index == _selected) return;
    setState(() => _selected = index);
    context.read<OrdersCubit>().filter(status: () => filters[index].$2);
  }

  void _onSearch(String text) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      if (mounted) context.read<OrdersCubit>().filter(keyword: text);
    });
    setState(() {});
  }

  void _clearSearch() {
    _search.clear();
    _debounce?.cancel();
    context.read<OrdersCubit>().filter(keyword: '');
    setState(() {});
  }

  Future<void> _open(OrderResponse order) async {
    final id = order.id;
    if (id == null) return;
    await context.router.root.push<bool>(OrderDetailRoute(orderId: id));
    if (mounted) _refresh();
  }

  /// Xuất Excel theo trạng thái và từ khoá đang chọn, trong khoảng thời gian người dùng chọn.
  Future<void> _export() async {
    if (_exporting) return;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final range = await AppDialogs.choose<(DateTime?, DateTime?)>(
      context,
      title: 'Xuất Excel theo bộ lọc đang chọn',
      choices: [
        AppChoice(value: (today, today), label: 'Hôm nay', icon: Icons.today_outlined),
        AppChoice(
          value: (today.subtract(const Duration(days: 6)), today),
          label: '7 ngày qua',
          icon: Icons.date_range_outlined,
        ),
        AppChoice(value: (DateTime(now.year, now.month), today), label: 'Tháng này', icon: Icons.calendar_month_outlined),
        AppChoice(
          value: (DateTime(now.year, now.month - 1), DateTime(now.year, now.month, 0)),
          label: 'Tháng trước',
          icon: Icons.history_rounded,
        ),
        const AppChoice(
          value: (null, null),
          label: 'Tất cả thời gian',
          description: 'Tối đa 5.000 đơn mới nhất',
          icon: Icons.all_inclusive_rounded,
        ),
      ],
    );
    if (range == null || !mounted) return;
    final cubit = context.read<OrdersCubit>();
    setState(() => _exporting = true);
    try {
      final bytes = await getIt<OrderRepository>().exportExcel(
        status: cubit.status,
        keyword: cubit.keyword,
        from: range.$1,
        to: range.$2,
      );
      final (from, to) = range;
      final name = from == null || to == null
          ? 'don-hang.xlsx'
          : 'don-hang-${Fmt.apiDate(from)}_${Fmt.apiDate(to)}.xlsx';
      final saved = await FileSaver.save(bytes: bytes, fileName: name);
      if (!mounted) return;
      if (saved) {
        AppToast.success(context, 'Đã lưu $name');
      } else {
        AppToast.info(context, 'Đã huỷ lưu tệp');
      }
    } catch (error) {
      if (mounted) AppToast.error(context, AppException.from(error).message);
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  Future<void> _create() async {
    final created = await context.router.root.push<bool>(const CreateOrderRoute());
    if (created == true && mounted) {
      context.read<OrdersCubit>().load();
      context.read<OrderCountsCubit>().load();
    }
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<OrdersCubit>();
    final searching = _search.text.trim().isNotEmpty;
    return AppPage(
      title: widget.storeSide ? 'Đơn hàng cửa hàng' : 'Đơn hàng',
      automaticallyImplyLeading: !widget.embedded,
      // Nhân viên vào thẳng tab Đơn hàng nên hộp thư chat nằm ở đây.
      actions: [
        if (widget.canExport)
          IconButton(
            tooltip: 'Xuất Excel',
            onPressed: _exporting ? null : _export,
            icon: _exporting
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.file_download_outlined),
          ),
        if (widget.embedded && widget.canCreate) const ChatInboxButton(),
      ],
      floatingActionButton: widget.canCreate
          ? FloatingActionButton.extended(
              onPressed: _create,
              icon: const Icon(Icons.add_shopping_cart_rounded),
              label: const Text('Tạo đơn'),
            )
          : null,
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, 0),
            child: TextField(
              controller: _search,
              onChanged: _onSearch,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                isDense: true,
                prefixIcon: const Icon(Icons.search_rounded),
                hintText: widget.storeSide ? 'Mã đơn, tên hoặc số điện thoại khách' : 'Tìm theo mã đơn',
                suffixIcon: searching
                    ? IconButton(
                        tooltip: 'Xoá',
                        icon: const Icon(Icons.close_rounded),
                        onPressed: _clearSearch,
                      )
                    : null,
              ),
            ),
          ),
          SizedBox(
            height: 52,
            child: BlocBuilder<OrderCountsCubit, LoadState<Map<String, int>>>(
              builder: (context, state) {
                final counts = state.data;
                return ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 8),
                  itemCount: filters.length,
                  separatorBuilder: (_, __) => const Gap(AppSpacing.xs),
                  itemBuilder: (context, index) {
                    final (label, status) = filters[index];
                    // Đếm theo trạng thái (trừ "Tất cả") để thấy ngay còn bao nhiêu đơn cần xử lý.
                    final count = status == null ? null : counts?[status];
                    return ChoiceChip(
                      label: Text(count == null || count == 0 ? label : '$label ($count)'),
                      selected: _selected == index,
                      onSelected: (_) => _select(index),
                    );
                  },
                );
              },
            ),
          ),
          Expanded(
            child: BlocBuilder<OrdersCubit, PagedState<OrderResponse>>(
              builder: (context, state) => PagedListView<OrderResponse>(
                state: state,
                onRefresh: () async {
                  context.read<OrderCountsCubit>().load();
                  await cubit.load();
                },
                onLoadMore: cubit.loadMore,
                empty: AppEmptyView(
                  title: searching ? 'Không tìm thấy đơn phù hợp' : 'Chưa có đơn hàng nào',
                  showButton: false,
                ),
                itemBuilder: (context, order) => OrderTile(
                  order: order,
                  storeSide: widget.storeSide,
                  onTap: () => _open(order),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

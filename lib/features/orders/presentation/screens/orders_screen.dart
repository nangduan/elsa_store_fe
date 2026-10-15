import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/load_state.dart';
import '../../../../core/component/component.dart';
import '../../../../core/di/injector.dart';
import '../../../../core/enums/app_enums.dart';
import '../../../../core/navigation/app_router.dart';
import '../../../../core/style/style.dart';
import '../../../auth/presentation/session/session_cubit.dart';
import '../../../chat/presentation/chat_entry.dart';
import '../../../notification/services/notification_events.dart';
import '../../data/models/order_response.dart';
import '../cubit/order_cubit.dart';
import '../widgets/order_widgets.dart';

/// Đơn hàng. Khách thấy đơn của mình; người của cửa hàng thấy đơn của cửa hàng (và lập đơn tại quầy);
/// ADMIN chỉ xem. [embedded]: nằm trong một tab nên không có nút quay lại.
@RoutePage()
class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key, this.embedded = false, this.initialFilter = 0});

  final bool embedded;

  /// Bộ lọc mở sẵn: 0 tất cả, 1 chờ xác nhận, 2 đã xác nhận, 3 đang giao, 4 hoàn thành, 5 đã huỷ.
  final int initialFilter;

  @override
  Widget build(BuildContext context) {
    final role = getIt<SessionCubit>().session?.role ?? Role.user;
    return BlocProvider(
      create: (_) => getIt<OrderCubit>()..load(),
      child: _OrdersView(
        embedded: embedded,
        storeSide: role.isStoreRole || role.isAdmin,
        canCreate: role.isStoreRole,
        initialFilter: initialFilter,
      ),
    );
  }
}

class _OrdersView extends StatefulWidget {
  const _OrdersView({
    required this.embedded,
    required this.storeSide,
    required this.canCreate,
    this.initialFilter = 0,
  });

  final bool embedded;
  final bool storeSide;
  final bool canCreate;
  final int initialFilter;

  @override
  State<_OrdersView> createState() => _OrdersViewState();
}

class _OrdersViewState extends State<_OrdersView> {
  static const _filters = <(String, bool Function(OrderResponse))>[
    ('Tất cả', _all),
    ('Chờ xác nhận', _isNew),
    ('Đã xác nhận', _isConfirmed),
    ('Đang giao', _isShipping),
    ('Hoàn thành', _isCompleted),
    ('Đã huỷ', _isCancelled),
  ];

  static bool _all(OrderResponse o) => true;
  static bool _isNew(OrderResponse o) => o.isNew;
  static bool _isConfirmed(OrderResponse o) => o.isConfirmed;
  static bool _isShipping(OrderResponse o) => o.isShipping;
  static bool _isCompleted(OrderResponse o) => o.isCompleted;
  static bool _isCancelled(OrderResponse o) => o.isCancelled;

  late int _selected = widget.initialFilter.clamp(0, _filters.length - 1);
  StreamSubscription<void>? _events;

  @override
  void initState() {
    super.initState();
    // Có thông báo mới (đơn mới, đơn được xác nhận…) thì tải lại danh sách ngầm.
    _events = getIt<NotificationEvents>().onChanged.listen((_) {
      if (mounted) context.read<OrderCubit>().refresh();
    });
  }

  @override
  void dispose() {
    _events?.cancel();
    super.dispose();
  }

  Future<void> _open(OrderResponse order) async {
    final id = order.id;
    if (id == null) return;
    await context.router.root.push<bool>(OrderDetailRoute(orderId: id));
    if (mounted) context.read<OrderCubit>().refresh();
  }

  Future<void> _create() async {
    final created = await context.router.root.push<bool>(const CreateOrderRoute());
    if (created == true && mounted) context.read<OrderCubit>().load();
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<OrderCubit>();
    return AppPage(
      title: widget.storeSide ? 'Đơn hàng cửa hàng' : 'Đơn hàng',
      automaticallyImplyLeading: !widget.embedded,
      // Nhân viên vào thẳng tab Đơn hàng nên hộp thư chat nằm ở đây.
      actions: [if (widget.embedded && widget.canCreate) const ChatInboxButton()],
      floatingActionButton: widget.canCreate
          ? FloatingActionButton.extended(
              onPressed: _create,
              icon: const Icon(Icons.add_shopping_cart_rounded),
              label: const Text('Tạo đơn'),
            )
          : null,
      body: Column(
        children: [
          SizedBox(
            height: 52,
            child: BlocBuilder<OrderCubit, LoadState<List<OrderResponse>>>(
              builder: (context, state) {
                final orders = state.data;
                return ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 8),
                  itemCount: _filters.length,
                  separatorBuilder: (_, __) => const Gap(AppSpacing.xs),
                  itemBuilder: (context, index) {
                    // Đếm theo trạng thái (trừ "Tất cả") để thấy ngay còn bao nhiêu đơn cần xử lý.
                    final count = index == 0 || orders == null ? null : orders.where(_filters[index].$2).length;
                    return ChoiceChip(
                      label: Text(count == null || count == 0 ? _filters[index].$1 : '${_filters[index].$1} ($count)'),
                      selected: _selected == index,
                      onSelected: (_) => setState(() => _selected = index),
                    );
                  },
                );
              },
            ),
          ),
          Expanded(
            child: BlocBuilder<OrderCubit, LoadState<List<OrderResponse>>>(
              builder: (context, state) => LoadStateView<List<OrderResponse>>(
                state: state,
                onRetry: cubit.load,
                builder: (context, orders) {
                  final visible = orders.where(_filters[_selected].$2).toList();
                  return RefreshIndicator(
                    onRefresh: cubit.load,
                    child: visible.isEmpty
                        ? ListView(
                            children: const [
                              Gap(AppSpacing.xxl),
                              AppEmptyView(title: 'Chưa có đơn hàng nào'),
                            ],
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.fromLTRB(16, 8, 16, AppSpacing.bottomBarClearance),
                            itemCount: visible.length,
                            separatorBuilder: (_, __) => const Gap(AppSpacing.xs),
                            itemBuilder: (context, index) => OrderTile(
                              order: visible[index],
                              storeSide: widget.storeSide,
                              onTap: () => _open(visible[index]),
                            ),
                          ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

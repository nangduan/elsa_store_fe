import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../core/bloc/load_state.dart';
import '../../../core/color/app_colors.dart';
import '../../../core/component/component.dart';
import '../../../core/di/injector.dart';
import '../../../core/navigation/app_router.dart';
import '../../../core/style/style.dart';
import '../../../core/utils/formatters.dart';
import '../domain/entities/inventory.dart';
import '../domain/usecases/inventory_usecases.dart';

@injectable
class PurchaseOrdersCubit extends LoadCubit<List<PurchaseOrder>> {
  PurchaseOrdersCubit(this._orders);

  final GetPurchaseOrders _orders;

  /// `null` = mọi trạng thái.
  PurchaseStatus? status;

  @override
  Future<void> load() => guard(() => _orders(status: status));

  Future<void> select(PurchaseStatus? value) {
    status = value;
    return load();
  }
}

/// Danh sách phiếu nhập hàng, mới nhất trước.
@RoutePage()
class PurchaseOrdersScreen extends StatelessWidget {
  const PurchaseOrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<PurchaseOrdersCubit>()..load(),
      child: const _PurchaseOrdersView(),
    );
  }
}

class _PurchaseOrdersView extends StatelessWidget {
  const _PurchaseOrdersView();

  Future<void> _open(BuildContext context, PageRouteInfo route) async {
    await context.router.push(route);
    if (context.mounted) context.read<PurchaseOrdersCubit>().load();
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<PurchaseOrdersCubit>();
    return AppPage(
      title: 'Phiếu nhập hàng',
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _open(context, PurchaseOrderEditorRoute()),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Tạo phiếu nhập'),
      ),
      body: Column(
        children: [
          BlocBuilder<PurchaseOrdersCubit, LoadState<List<PurchaseOrder>>>(
            buildWhen: (a, b) => a.status != b.status,
            builder: (context, _) => SizedBox(
              height: 52,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                children: [
                  for (final status in <PurchaseStatus?>[null, ...PurchaseStatus.values])
                    Padding(
                      padding: const EdgeInsets.only(right: AppSpacing.xs),
                      child: ChoiceChip(
                        label: Text(status?.label ?? 'Tất cả'),
                        selected: cubit.status == status,
                        onSelected: (_) => cubit.select(status),
                      ),
                    ),
                ],
              ),
            ),
          ),
          Expanded(
            child: BlocBuilder<PurchaseOrdersCubit, LoadState<List<PurchaseOrder>>>(
              builder: (context, state) => LoadStateView<List<PurchaseOrder>>(
                state: state,
                onRetry: cubit.load,
                isEmpty: (orders) => orders.isEmpty,
                empty: AppEmptyView(
                  title: 'Chưa có phiếu nhập',
                  message: 'Tạo phiếu nhập khi nhận hàng từ nhà cung cấp: kho được cộng và giá vốn tự tính lại.',
                  onAdd: () => _open(context, PurchaseOrderEditorRoute()),
                  addLabel: 'Tạo phiếu nhập',
                ),
                builder: (context, orders) => RefreshIndicator(
                  onRefresh: cubit.load,
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, AppSpacing.bottomBarClearance),
                    itemCount: orders.length,
                    separatorBuilder: (_, __) => const Gap(AppSpacing.xs),
                    itemBuilder: (context, index) => PurchaseOrderTile(
                      order: orders[index],
                      onTap: () => _open(context, PurchaseOrderDetailRoute(purchaseOrderId: orders[index].id)),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class PurchaseOrderTile extends StatelessWidget {
  const PurchaseOrderTile({super.key, required this.order, this.onTap});

  final PurchaseOrder order;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final when = order.receivedAt ?? order.createdAt;
    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(order.code, style: AppTextStyles.bodyStrong)),
              StatusBadge(label: order.status.label, tone: order.status.tone),
            ],
          ),
          const Gap(AppSpacing.xxs),
          Text(order.supplierName ?? 'Không ghi nhà cung cấp', style: AppTextStyles.bodySmall),
          const Gap(AppSpacing.xxs),
          Row(
            children: [
              Expanded(
                child: Text(
                  [
                    '${order.itemCount} mặt hàng · ${Fmt.number(order.totalQuantity)} sản phẩm',
                    if (when != null) Fmt.dateTime(when),
                  ].join(' · '),
                  style: AppTextStyles.caption,
                ),
              ),
              Text(Fmt.money(order.totalAmount), style: AppTextStyles.money.colored(AppColors.primary)),
            ],
          ),
        ],
      ),
    );
  }
}

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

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

@injectable
class StockHistoryCubit extends PagedCubit<StockMovement> {
  StockHistoryCubit(this._movements) : super(pageSize: 30);

  final GetStockMovements _movements;
  late int variantId;

  StockHistoryCubit init(int variantId) {
    this.variantId = variantId;
    return this;
  }

  @override
  Future<Paged<StockMovement>> fetch({required int page, required int size}) =>
      _movements(variantId, page: page, size: size);
}

/// Thẻ kho của một biến thể: mọi lần nhập, bán, hoàn, kiểm kê — mới nhất trước.
@RoutePage()
class StockHistoryScreen extends StatelessWidget {
  const StockHistoryScreen({super.key, required this.variantId, required this.title, this.options = ''});

  final int variantId;
  final String title;
  final String options;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<StockHistoryCubit>().init(variantId)..load(),
      child: Builder(
        builder: (context) {
          final cubit = context.read<StockHistoryCubit>();
          return AppPage(
            title: 'Thẻ kho',
            subtitle: [title, if (options.isNotEmpty) options].join(' · '),
            body: BlocBuilder<StockHistoryCubit, PagedState<StockMovement>>(
              builder: (context, state) => PagedListView<StockMovement>(
                state: state,
                onRefresh: cubit.load,
                onLoadMore: cubit.loadMore,
                empty: const AppEmptyView(
                  title: 'Chưa có biến động',
                  message: 'Nhập hàng, bán hàng hoặc kiểm kê sẽ được ghi lại tại đây.',
                  showButton: false,
                ),
                itemBuilder: (context, movement) => _MovementTile(movement: movement),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _MovementTile extends StatelessWidget {
  const _MovementTile({required this.movement});

  final StockMovement movement;

  (IconData, StatusTone) get _look => switch (movement.type) {
        StockMovementType.imported => (Icons.move_to_inbox_rounded, StatusTone.success),
        StockMovementType.sale => (Icons.shopping_bag_outlined, StatusTone.brand),
        StockMovementType.returned => (Icons.undo_rounded, StatusTone.info),
        StockMovementType.adjust => (Icons.fact_check_outlined, StatusTone.warning),
      };

  void _openRef(BuildContext context) {
    final id = movement.refId;
    if (id == null) return;
    if (movement.isOrder) context.router.push(OrderDetailRoute(orderId: id));
    if (movement.isPurchase) context.router.push(PurchaseOrderDetailRoute(purchaseOrderId: id));
  }

  @override
  Widget build(BuildContext context) {
    final (icon, tone) = _look;
    final change = movement.quantityChange;
    final details = [
      if (movement.createdAt != null) Fmt.dateTime(movement.createdAt),
      if ((movement.createdByName ?? '').isNotEmpty) movement.createdByName!,
    ].join(' · ');
    final hasRef = movement.refId != null && (movement.isOrder || movement.isPurchase);
    return AppCard(
      onTap: hasRef ? () => _openRef(context) : null,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(color: tone.colors.background, shape: BoxShape.circle),
            child: Icon(icon, color: tone.colors.foreground, size: 20),
          ),
          const Gap(AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(movement.type.label, style: AppTextStyles.bodyStrong),
                if ((movement.refCode ?? '').isNotEmpty)
                  Text(
                    movement.refCode!,
                    style: AppTextStyles.caption.colored(hasRef ? AppColors.primary : AppColors.inkSecondary),
                  ),
                if ((movement.note ?? '').isNotEmpty) Text(movement.note!, style: AppTextStyles.bodySmall),
                if (movement.unitCost != null)
                  Text(
                    movement.type == StockMovementType.imported
                        ? 'Giá nhập ${Fmt.money(movement.unitCost)}'
                        : 'Giá vốn ${Fmt.money(movement.unitCost)}',
                    style: AppTextStyles.caption,
                  ),
                if (details.isNotEmpty) Text(details, style: AppTextStyles.caption),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                change > 0 ? '+$change' : '$change',
                style: AppTextStyles.title.colored(
                  change > 0 ? AppColors.success : change < 0 ? AppColors.danger : AppColors.inkSecondary,
                ),
              ),
              Text(
                movement.balanceAfter == null ? 'Ngừng theo dõi' : 'Tồn ${Fmt.number(movement.balanceAfter)}',
                style: AppTextStyles.caption,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

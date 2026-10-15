import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../core/bloc/load_state.dart';
import '../../../core/color/app_colors.dart';
import '../../../core/color/status_colors.dart';
import '../../../core/component/component.dart';
import '../../../core/di/injector.dart';
import '../../../core/navigation/app_router.dart';
import '../../../core/style/style.dart';
import '../../../core/text/text.dart';
import '../../../core/utils/formatters.dart';
import '../domain/entities/inventory.dart';
import '../domain/usecases/inventory_usecases.dart';

@injectable
class PurchaseOrderDetailCubit extends LoadCubit<PurchaseOrder> {
  PurchaseOrderDetailCubit(this._get, this._receive, this._cancel, this._delete);

  final GetPurchaseOrder _get;
  final ReceivePurchaseOrder _receive;
  final CancelPurchaseOrder _cancel;
  final DeletePurchaseOrder _delete;
  late int id;

  PurchaseOrderDetailCubit init(int id) {
    this.id = id;
    return this;
  }

  @override
  Future<void> load() => guard(() => _get(id));

  Future<ActionResult<PurchaseOrder>> receive() => _apply(() => _receive(id));

  Future<ActionResult<PurchaseOrder>> cancel() => _apply(() => _cancel(id));

  Future<ActionResult<void>> delete() => runAction(() => _delete(id));

  Future<ActionResult<PurchaseOrder>> _apply(Future<PurchaseOrder> Function() task) async {
    final result = await runAction(task);
    if (result.isSuccess && !isClosed) emit(state.toSuccess(result.value!));
    return result;
  }
}

/// Chi tiết phiếu nhập. Phiếu nháp: sửa, nhập kho, huỷ, xoá. Phiếu đã nhập kho chỉ xem.
@RoutePage()
class PurchaseOrderDetailScreen extends StatelessWidget {
  const PurchaseOrderDetailScreen({super.key, required this.purchaseOrderId});

  final int purchaseOrderId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<PurchaseOrderDetailCubit>().init(purchaseOrderId)..load(),
      child: const _DetailView(),
    );
  }
}

class _DetailView extends StatelessWidget {
  const _DetailView();

  Future<void> _receive(BuildContext context, PurchaseOrder order) async {
    final ok = await AppDialogs.confirm(
      context,
      title: 'Nhập kho?',
      message: 'Cộng ${Fmt.number(order.totalQuantity)} sản phẩm vào kho và tính lại giá vốn bình quân. '
          'Sau khi nhập kho, phiếu không sửa hay huỷ được nữa.',
      confirmLabel: 'Nhập kho',
      icon: Icons.move_to_inbox_rounded,
    );
    if (!ok || !context.mounted) return;
    await AppAction.run(context, context.read<PurchaseOrderDetailCubit>().receive, successMessage: 'Đã nhập kho');
  }

  Future<void> _cancel(BuildContext context) async {
    final ok = await AppDialogs.confirm(
      context,
      title: 'Huỷ phiếu nhập?',
      message: 'Phiếu sẽ không thể nhập kho nữa. Tồn kho không thay đổi.',
      confirmLabel: 'Huỷ phiếu',
      destructive: true,
    );
    if (!ok || !context.mounted) return;
    await AppAction.run(context, context.read<PurchaseOrderDetailCubit>().cancel, successMessage: 'Đã huỷ phiếu');
  }

  Future<void> _delete(BuildContext context) async {
    final ok = await AppDialogs.confirm(
      context,
      title: 'Xoá phiếu nhập?',
      message: 'Phiếu sẽ bị xoá vĩnh viễn.',
      confirmLabel: AppStrings.delete,
      destructive: true,
      icon: Icons.delete_outline_rounded,
    );
    if (!ok || !context.mounted) return;
    final result = await AppAction.run(context, context.read<PurchaseOrderDetailCubit>().delete, successMessage: 'Đã xoá phiếu');
    if (result.isSuccess && context.mounted) context.router.maybePop(true);
  }

  Future<void> _edit(BuildContext context, PurchaseOrder order) async {
    final saved = await context.router.push<bool>(PurchaseOrderEditorRoute(purchaseOrderId: order.id));
    if (saved == true && context.mounted) context.read<PurchaseOrderDetailCubit>().load();
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<PurchaseOrderDetailCubit>();
    return BlocBuilder<PurchaseOrderDetailCubit, LoadState<PurchaseOrder>>(
      builder: (context, state) {
        final order = state.data;
        return AppPage(
          title: order?.code ?? 'Phiếu nhập',
          actions: [
            if (order != null && order.canDelete)
              IconButton(
                tooltip: AppStrings.delete,
                icon: const Icon(Icons.delete_outline_rounded),
                onPressed: () => _delete(context),
              ),
          ],
          bottomBar: order == null || !order.isDraft
              ? null
              : SafeArea(
                  top: false,
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.sm, AppSpacing.md, AppSpacing.sm),
                    decoration: const BoxDecoration(
                      color: AppColors.surface,
                      border: Border(top: BorderSide(color: AppColors.lineSoft)),
                    ),
                    child: Row(
                      children: [
                        IconButton(
                          tooltip: 'Huỷ phiếu',
                          icon: const Icon(Icons.block_rounded, color: AppColors.danger),
                          onPressed: () => _cancel(context),
                        ),
                        const Gap(AppSpacing.xs),
                        // Chỉ chữ, không icon: nút hẹp trên điện thoại nhỏ sẽ bị cắt thành "S…".
                        Expanded(
                          flex: 2,
                          child: AppButton.secondary(
                            label: 'Sửa',
                            onPressed: () => _edit(context, order),
                          ),
                        ),
                        const Gap(AppSpacing.sm),
                        Expanded(
                          flex: 3,
                          child: AppButton(
                            label: 'Nhập kho',
                            icon: Icons.move_to_inbox_rounded,
                            onPressed: order.lines?.isEmpty ?? true ? null : () => _receive(context, order),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
          body: LoadStateView<PurchaseOrder>(
            state: state,
            onRetry: cubit.load,
            builder: (context, order) => RefreshIndicator(
              onRefresh: cubit.load,
              child: ListView(
                padding: AppSpacing.page,
                children: [
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(child: Text(order.code, style: AppTextStyles.title)),
                            StatusBadge(label: order.status.label, tone: order.status.tone),
                          ],
                        ),
                        const Gap(AppSpacing.sm),
                        InfoRow(label: 'Nhà cung cấp', value: order.supplierName ?? 'Không ghi', icon: Icons.local_shipping_outlined),
                        InfoRow(label: 'Người lập', value: order.createdByName, icon: Icons.person_outline_rounded),
                        InfoRow(
                          label: 'Ngày lập',
                          value: order.createdAt == null ? null : Fmt.dateTime(order.createdAt),
                          icon: Icons.event_note_outlined,
                        ),
                        if (order.receivedAt != null)
                          InfoRow(label: 'Nhập kho lúc', value: Fmt.dateTime(order.receivedAt), icon: Icons.move_to_inbox_outlined),
                        if ((order.note ?? '').isNotEmpty)
                          InfoRow(label: 'Ghi chú', value: order.note, icon: Icons.sticky_note_2_outlined),
                      ],
                    ),
                  ),
                  if (order.isDraft) ...[
                    const Gap(AppSpacing.sm),
                    const NoticeBanner(
                      text: 'Phiếu nháp chưa làm thay đổi tồn kho. Bấm "Nhập kho" khi đã nhận đủ hàng.',
                      tone: StatusTone.warning,
                    ),
                  ],
                  const Gap(AppSpacing.md),
                  Text('Hàng nhập (${order.lines?.length ?? order.itemCount})', style: AppTextStyles.subtitle),
                  const Gap(AppSpacing.xs),
                  for (final line in order.lines ?? const <PurchaseLine>[]) ...[
                    _LineCard(line: line, showStock: order.isDraft),
                    const Gap(AppSpacing.xs),
                  ],
                  AppCard(
                    child: Row(
                      children: [
                        Expanded(
                          child: Text('Tổng ${Fmt.number(order.totalQuantity)} sản phẩm', style: AppTextStyles.bodyStrong),
                        ),
                        Text(Fmt.money(order.totalAmount), style: AppTextStyles.money.colored(AppColors.primary)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _LineCard extends StatelessWidget {
  const _LineCard({required this.line, required this.showStock});

  final PurchaseLine line;

  /// Phiếu nháp: hiện tồn và giá vốn hiện tại để so với giá nhập.
  final bool showStock;

  @override
  Widget build(BuildContext context) {
    final details = [
      if (line.options.isNotEmpty) line.options,
      if ((line.sku ?? '').isNotEmpty) line.sku!,
    ].join(' · ');
    return AppCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          NetworkThumb(path: line.imageUrl, size: 48),
          const Gap(AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(line.productName, style: AppTextStyles.bodyStrong, maxLines: 2, overflow: TextOverflow.ellipsis),
                if (details.isNotEmpty) Text(details, style: AppTextStyles.caption),
                Text('${Fmt.number(line.quantity)} × ${Fmt.money(line.unitPrice)}', style: AppTextStyles.bodySmall),
                if (showStock)
                  Text(
                    [
                      line.currentStock == null ? 'Chưa theo dõi kho' : 'Đang tồn ${Fmt.number(line.currentStock)}',
                      if (line.costPrice != null) 'giá vốn ${Fmt.money(line.costPrice)}',
                    ].join(' · '),
                    style: AppTextStyles.caption,
                  ),
              ],
            ),
          ),
          Text(Fmt.money(line.lineTotal), style: AppTextStyles.bodyStrong),
        ],
      ),
    );
  }
}

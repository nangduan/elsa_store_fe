import 'package:flutter/material.dart';

import '../../../../core/color/status_colors.dart';
import '../../../../core/component/component.dart';
import '../../../../core/style/style.dart';
import '../../../../core/utils/formatters.dart';
import '../../data/models/order_response.dart';

/// Nhãn và màu của từng trạng thái đơn (tên enum của BE) — dùng chung cho huy hiệu và dòng thời gian.
(String, StatusTone) orderStatusStyle(String? statusName) => switch (statusName) {
      'CHUA_XAC_NHAN' => ('Chờ xác nhận', StatusTone.warning),
      'DA_XAC_NHAN' => ('Đã xác nhận', StatusTone.info),
      'DANG_GIAO' => ('Đang giao', StatusTone.transit),
      'HOAN_THANH' => ('Hoàn thành', StatusTone.success),
      'DA_HUY' => ('Đã huỷ', StatusTone.danger),
      _ => ('Không rõ', StatusTone.neutral),
    };

/// Nhãn và màu trạng thái đơn — dùng chung cho khách và cửa hàng.
class OrderStatusBadge extends StatelessWidget {
  const OrderStatusBadge(this.order, {super.key});

  final OrderResponse order;

  @override
  Widget build(BuildContext context) {
    final name = switch (order) {
      OrderResponse(isNew: true) => 'CHUA_XAC_NHAN',
      OrderResponse(isConfirmed: true) => 'DA_XAC_NHAN',
      OrderResponse(isShipping: true) => 'DANG_GIAO',
      OrderResponse(isCompleted: true) => 'HOAN_THANH',
      OrderResponse(isCancelled: true) => 'DA_HUY',
      _ => null,
    };
    final (label, tone) = orderStatusStyle(name);
    return StatusBadge(label: label, tone: tone);
  }
}

class PaymentBadge extends StatelessWidget {
  const PaymentBadge(this.order, {super.key});

  final OrderResponse order;

  @override
  Widget build(BuildContext context) {
    final (label, tone) = switch (order.paymentStatus) {
      'DA_THANH_TOAN' => ('Đã thanh toán', StatusTone.success),
      'CHO_THANH_TOAN' => ('Chờ thanh toán', StatusTone.warning),
      'THAT_BAI' => ('Thanh toán lỗi', StatusTone.danger),
      _ => ('Chưa thanh toán', StatusTone.neutral),
    };
    return StatusBadge(label: label, tone: tone);
  }
}

/// Thẻ đơn hàng trong danh sách: mã, thời gian, khách / cửa hàng, số món, tổng tiền.
class OrderTile extends StatelessWidget {
  const OrderTile({super.key, required this.order, required this.storeSide, this.onTap});

  final OrderResponse order;

  /// `true`: hiện tên khách và người lập đơn; `false`: hiện tên cửa hàng.
  final bool storeSide;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final date = DateTime.tryParse(order.orderDate ?? '');
    final who = storeSide
        ? [
            (order.customerName ?? '').isEmpty ? 'Khách lẻ' : order.customerName!,
            if ((order.customerPhone ?? '').isNotEmpty) order.customerPhone!,
          ].join(' · ')
        : order.storeName ?? '';
    final count = order.items.fold<int>(0, (sum, item) => sum + (item.quantity ?? 0));
    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(order.code ?? '#${order.id ?? ''}', style: AppTextStyles.bodyStrong),
              ),
              OrderStatusBadge(order),
            ],
          ),
          const Gap(2),
          Text(date == null ? '' : Fmt.dateTime(date), style: AppTextStyles.caption),
          if (who.isNotEmpty) ...[
            const Gap(AppSpacing.xs),
            Row(
              children: [
                Icon(
                  storeSide ? Icons.person_outline_rounded : Icons.storefront_outlined,
                  size: 16,
                  color: AppTextStyles.caption.color,
                ),
                const Gap(6),
                Expanded(child: Text(who, style: AppTextStyles.bodySmall, maxLines: 1, overflow: TextOverflow.ellipsis)),
              ],
            ),
          ],
          const Gap(AppSpacing.xs),
          Row(
            children: [
              Expanded(
                child: Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [Text('$count sản phẩm', style: AppTextStyles.bodySmall), PaymentBadge(order)],
                ),
              ),
              const Gap(AppSpacing.xs),
              Text(Format.formatCurrency(order.finalAmount), style: AppTextStyles.money),
            ],
          ),
          if (storeSide && (order.handledByName ?? '').isNotEmpty) ...[
            const Gap(4),
            Text('Lập bởi ${order.handledByName}', style: AppTextStyles.caption),
          ],
        ],
      ),
    );
  }
}

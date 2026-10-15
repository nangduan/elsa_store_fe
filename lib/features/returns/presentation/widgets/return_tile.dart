import 'package:flutter/material.dart';

import '../../../../core/component/component.dart';
import '../../../../core/style/style.dart';
import '../../../../core/utils/formatters.dart';
import '../../domain/return_request.dart';

class ReturnStatusBadge extends StatelessWidget {
  const ReturnStatusBadge(this.status, {super.key});

  final ReturnStatus status;

  @override
  Widget build(BuildContext context) => StatusBadge(label: status.label, tone: status.tone);
}

/// Thẻ yêu cầu trả hàng trong danh sách: mã, đơn gốc, khách (phía cửa hàng), số món, tiền hoàn.
class ReturnTile extends StatelessWidget {
  const ReturnTile({super.key, required this.request, required this.storeSide, this.onTap});

  final ReturnRequest request;
  final bool storeSide;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final money = request.refundAmount ?? request.suggestedRefund;
    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(request.code, style: AppTextStyles.bodyStrong)),
              ReturnStatusBadge(request.status),
            ],
          ),
          const Gap(2),
          Text(
            [
              'Đơn ${request.orderCode ?? '#${request.orderId}'}',
              if (request.createdAt != null) Fmt.dateTime(request.createdAt!),
            ].join(' · '),
            style: AppTextStyles.caption,
          ),
          const Gap(AppSpacing.xs),
          Text(
            storeSide
                ? '${request.customerName ?? 'Khách'} · ${request.reason}'
                : '${request.storeName ?? ''} · ${request.reason}',
            style: AppTextStyles.bodySmall,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const Gap(AppSpacing.xxs),
          Row(
            children: [
              Text('${request.itemCount} sản phẩm', style: AppTextStyles.bodySmall),
              const Spacer(),
              if (money != null)
                Text(
                  request.refundAmount != null ? 'Đã hoàn ${Fmt.money(money)}' : 'Dự kiến hoàn ${Fmt.money(money)}',
                  style: AppTextStyles.bodyMedium,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

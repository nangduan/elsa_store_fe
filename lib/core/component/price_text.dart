import 'package:flutter/material.dart';

import '../color/app_colors.dart';
import '../style/app_dimens.dart';
import '../style/app_text_styles.dart';
import '../utils/formatters.dart';

/// Giá bán, kèm giá gốc gạch ngang và nhãn "-20%" khi đang được giảm.
class PriceText extends StatelessWidget {
  const PriceText({
    super.key,
    required this.price,
    this.originalPrice,
    this.discountPercent,
    this.size = PriceSize.medium,
    this.axis = Axis.horizontal,
  });

  /// Giá khách trả.
  final double? price;

  /// Giá trước khuyến mãi; chỉ hiện khi lớn hơn [price].
  final double? originalPrice;

  /// Phần trăm giảm (BE tính sẵn); trống thì tự tính từ hai giá.
  final int? discountPercent;
  final PriceSize size;
  final Axis axis;

  bool get _discounted => price != null && originalPrice != null && price! < originalPrice!;

  int? get _percent {
    if (!_discounted) return null;
    if (discountPercent != null) return discountPercent;
    return ((originalPrice! - price!) * 100 / originalPrice!).round();
  }

  @override
  Widget build(BuildContext context) {
    final main = switch (size) {
      PriceSize.small => AppTextStyles.bodyStrong,
      PriceSize.medium => AppTextStyles.money,
      PriceSize.large => AppTextStyles.headline,
    }
        .colored(_discounted ? AppColors.primary : AppColors.ink);
    final children = <Widget>[
      Text(price == null ? '—' : Fmt.money(price), style: main),
      if (_discounted)
        Text(
          Fmt.money(originalPrice),
          style: AppTextStyles.caption.copyWith(decoration: TextDecoration.lineThrough),
        ),
      if (_percent != null && _percent! > 0) DiscountBadge(percent: _percent!),
    ];
    if (axis == Axis.vertical) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          children.first,
          if (children.length > 1)
            Wrap(
              spacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: children.sublist(1),
            ),
        ],
      );
    }
    return Wrap(
      spacing: 6,
      runSpacing: 2,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: children,
    );
  }
}

enum PriceSize { small, medium, large }

/// Nhãn "-20%".
class DiscountBadge extends StatelessWidget {
  const DiscountBadge({super.key, required this.percent});

  final int percent;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(color: AppColors.primarySoft, borderRadius: AppRadius.smAll),
      child: Text('-$percent%', style: AppTextStyles.captionStrong.colored(AppColors.primary)),
    );
  }
}

/// Nhãn trạng thái kho trên ảnh / dòng sản phẩm.
class StockTag extends StatelessWidget {
  const StockTag({super.key, required this.label, this.danger = true});

  final String label;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final color = danger ? AppColors.danger : AppColors.warning;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: danger ? AppColors.dangerSoft : AppColors.warningSoft,
        borderRadius: AppRadius.smAll,
      ),
      child: Text(label, style: AppTextStyles.captionStrong.colored(color)),
    );
  }
}

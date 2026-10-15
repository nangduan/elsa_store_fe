import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

import '../../../../core/component/component.dart';
import '../../../../core/navigation/app_router.dart';
import '../../../../core/style/style.dart';
import '../../data/models/product_response.dart';

/// Thẻ sản phẩm nhỏ cho các dải cuộn ngang: ảnh, tên, giá (có giá gốc gạch ngang khi đang giảm).
class ProductMiniCard extends StatelessWidget {
  const ProductMiniCard({super.key, required this.product, this.width = 112});

  final ProductResponse product;
  final double width;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.router.push(ProductDetailFullRoute(product: product)),
      child: SizedBox(
        width: width,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            NetworkThumb(path: product.imageUrl, size: width),
            const Gap(AppSpacing.xxs),
            Text(product.name ?? '-', maxLines: 2, overflow: TextOverflow.ellipsis, style: AppTextStyles.bodySmall),
            PriceText(
              price: product.effectivePrice,
              originalPrice: product.hasDiscount ? product.basePrice : null,
              size: PriceSize.small,
              axis: Axis.vertical,
            ),
          ],
        ),
      ),
    );
  }
}

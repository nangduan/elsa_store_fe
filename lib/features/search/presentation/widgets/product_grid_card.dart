import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

import '../../../../core/color/app_colors.dart';
import '../../../../core/component/component.dart';
import '../../../../core/config/app_config.dart';
import '../../../../core/navigation/app_router.dart';
import '../../../../core/style/style.dart';
import '../../../../core/text/text.dart';
import '../../../home/data/models/product_response.dart';
import '../../../review/presentation/widgets/stars.dart';
import '../../../wishlist/favorite_button.dart';

/// Thẻ sản phẩm trong lưới kết quả: ảnh, nhãn giảm giá / hết hàng, tên, cửa hàng, giá. Chạm mở chi tiết.
class ProductGridCard extends StatelessWidget {
  const ProductGridCard({super.key, required this.product});

  final ProductResponse product;

  @override
  Widget build(BuildContext context) {
    final p = product;
    final image = AppConfig.resolveImageUrl(p.imageUrl);
    final placeholder = const Center(child: Icon(Icons.shopping_bag_outlined, color: AppColors.inkTertiary, size: 40));
    return InkWell(
      borderRadius: AppRadius.mdAll,
      onTap: () => context.router.push(ProductDetailFullRoute(product: p)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Stack(
              children: [
                Positioned.fill(
                  child: ClipRRect(
                    borderRadius: AppRadius.mdAll,
                    child: ColoredBox(
                      color: AppColors.surfaceSunk,
                      child: Opacity(
                        opacity: p.soldOut ? 0.45 : 1,
                        child: image == null
                            ? placeholder
                            : Image.network(image, fit: BoxFit.cover, errorBuilder: (_, __, ___) => placeholder),
                      ),
                    ),
                  ),
                ),
                if (p.hasDiscount && p.discountPercent != null)
                  Positioned(top: 8, left: 8, child: DiscountBadge(percent: p.discountPercent!)),
                if (p.soldOut) const Positioned(top: 8, right: 8, child: StockTag(label: CheckoutStrings.soldOut)),
                Positioned(right: 6, bottom: 6, child: FavoriteButton(productId: p.id, size: 18)),
              ],
            ),
          ),
          const Gap(AppSpacing.xs),
          Text(p.name ?? '-', style: AppTextStyles.bodyStrong, maxLines: 1, overflow: TextOverflow.ellipsis),
          Text(
            p.storeName ?? p.categoryName ?? '',
            style: AppTextStyles.caption,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          RatingBadge(average: p.ratingAverage, count: p.ratingCount, sold: p.soldCount),
          const Gap(2),
          PriceText(price: p.effectivePrice, originalPrice: p.basePrice, size: PriceSize.small),
        ],
      ),
    );
  }
}

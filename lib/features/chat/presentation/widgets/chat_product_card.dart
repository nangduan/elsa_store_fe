import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

import '../../../../core/color/app_colors.dart';
import '../../../../core/component/component.dart';
import '../../../../core/navigation/app_router.dart';
import '../../../../core/style/style.dart';
import '../../../../core/text/chat_strings.dart';
import '../../../../core/utils/formatters.dart';
import '../../../home/data/models/product_response.dart';
import '../../domain/entities/chat.dart';

/// Mở trang chi tiết của một sản phẩm đính kèm tin nhắn.
void openChatProduct(BuildContext context, ChatProduct product) {
  context.router.root.push(
    ProductDetailFullRoute(
      product: ProductResponse(
        id: product.id,
        name: product.name,
        imageUrl: product.imageUrl,
        basePrice: product.price,
        categoryName: product.categoryName,
        storeId: product.storeId,
        storeName: product.storeName,
      ),
    ),
  );
}

/// Thẻ sản phẩm trong tin nhắn (trợ lý AI gợi ý, nhân viên chia sẻ, khách hỏi về sản phẩm): ảnh, tên, giá, cửa hàng.
class ChatProductCard extends StatelessWidget {
  const ChatProductCard({super.key, required this.product, this.onRemove, this.width = 240});

  final ChatProduct product;

  /// Có giá trị thì hiện nút bỏ đính kèm (ô soạn tin).
  final VoidCallback? onRemove;
  final double width;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: AppCard(
        padding: const EdgeInsets.all(8),
        radius: AppRadius.sm,
        onTap: onRemove == null ? () => openChatProduct(context, product) : null,
        child: Row(
          children: [
            NetworkThumb(path: product.imageUrl, size: 52, icon: Icons.checkroom_outlined),
            const Gap(AppSpacing.xs),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    product.name,
                    style: AppTextStyles.bodyMedium,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (product.price != null)
                    Text(
                      Fmt.money(product.price),
                      style: AppTextStyles.bodyStrong.colored(AppColors.primary),
                    ),
                  if (!product.available)
                    Text(ChatStrings.productUnavailable, style: AppTextStyles.caption.colored(AppColors.danger))
                  else if ((product.storeName ?? '').isNotEmpty)
                    Text(
                      product.storeName!,
                      style: AppTextStyles.caption,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                ],
              ),
            ),
            if (onRemove != null)
              IconButton(
                tooltip: ChatStrings.removeAttachment,
                visualDensity: VisualDensity.compact,
                onPressed: onRemove,
                icon: const Icon(Icons.close_rounded, size: 18),
              )
            else
              const Icon(Icons.chevron_right_rounded, color: AppColors.inkTertiary),
          ],
        ),
      ),
    );
  }
}

/// Dãy thẻ sản phẩm đính kèm một tin, xếp dọc dưới bong bóng.
class ChatProductList extends StatelessWidget {
  const ChatProductList({super.key, required this.products, required this.alignEnd, this.maxWidth});

  final List<ChatProduct> products;
  final bool alignEnd;
  final double? maxWidth;

  @override
  Widget build(BuildContext context) {
    if (products.isEmpty) return const SizedBox.shrink();
    final width = maxWidth ?? MediaQuery.sizeOf(context).width * 0.78;
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Column(
        crossAxisAlignment: alignEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          for (final product in products)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: ChatProductCard(product: product, width: width),
            ),
        ],
      ),
    );
  }
}

import '../../../compare/compare.dart';
import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/load_state.dart';
import '../../../../core/color/color.dart';
import '../../../../core/component/component.dart';
import '../../../../core/config/app_config.dart';
import '../../../../core/di/injector.dart';
import '../../../../core/enums/app_enums.dart';
import '../../../../core/navigation/app_router.dart';
import '../../../../core/style/style.dart';
import '../../../../core/text/text.dart';
import '../../../../core/utils/formatters.dart';
import '../../../auth/presentation/session/session_cubit.dart';
import '../../../auth/presentation/session/session_navigator.dart';
import '../../../cart/domain/repositories/cart_repository.dart';
import '../../../chat/domain/entities/chat.dart';
import '../../../chat/presentation/chat_entry.dart';
import '../../../checkout/domain/entities/checkout.dart';
import '../../../home/data/models/product_response.dart';
import '../../../notification/services/notification_events.dart';
import '../../data/models/product_detail_response.dart';
import '../../data/models/product_variant_response.dart';
import '../cubit/product_detail_cubit.dart';
import '../widgets/promotion_countdown.dart';
import '../widgets/related_products.dart';
import '../widgets/size_guide.dart';
import '../../../../core/utils/share_links.dart';
import '../widgets/store_coupons.dart';
import '../../../question/presentation/product_questions_section.dart';
import '../../../violation/report_product_button.dart';
import '../../../review/presentation/product_reviews_section.dart';
import '../../../review/presentation/widgets/stars.dart';
import '../../../wishlist/favorite_button.dart';
import '../../../recent/recently_viewed.dart';

/// Chi tiết sản phẩm: ảnh, giá (kèm giá gốc khi đang giảm), chọn biến thể (biến thể hết hàng không chọn được), số
/// lượng không vượt tồn kho, thêm vào giỏ / mua ngay (sang màn Đặt hàng), nhắn tin với cửa hàng.
@RoutePage()
class ProductDetailFullScreen extends StatefulWidget {
  const ProductDetailFullScreen({super.key, required this.product});

  final ProductResponse product;

  @override
  State<ProductDetailFullScreen> createState() => _ProductDetailFullScreenState();
}

class _ProductDetailFullScreenState extends State<ProductDetailFullScreen> {
  late final ProductDetailCubit _cubit = getIt<ProductDetailCubit>()..load(widget.product.id);
  final _pageController = PageController();
  int _imageIndex = 0;
  ProductVariantResponse? _variant;
  int _quantity = 1;
  bool _adding = false;

  @override
  void initState() {
    super.initState();
    final recent = getIt<RecentlyViewedCubit>();
    if (widget.product.name != null) {
      recent.record(widget.product);
    } else {
      // Mở từ thông báo / link chỉ có id: đợi tải xong chi tiết rồi mới ghi, để "Đã xem gần đây" có tên và ảnh.
      _cubit.stream
          .firstWhere((state) => state.product != null)
          .then((state) => recent.record(_summary(state.product)))
          .catchError((Object _) {});
    }
  }

  /// Tóm tắt sản phẩm: lấy từ màn trước, bổ sung bằng dữ liệu chi tiết khi màn trước chỉ có id.
  ProductResponse _summary(ProductDetailResponse? detail) {
    final p = widget.product;
    if (detail == null) return p;
    return ProductResponse(
      id: p.id ?? detail.id,
      imageUrl: p.imageUrl ?? detail.imageUrl,
      name: p.name ?? detail.name,
      description: p.description ?? detail.description,
      basePrice: p.basePrice ?? detail.basePrice,
      categoryName: p.categoryName ?? detail.categoryName,
      categoryId: p.categoryId,
      storeId: p.storeId ?? detail.storeId,
      storeName: p.storeName ?? detail.storeName,
      salePrice: p.salePrice ?? detail.salePrice,
      discountPercent: p.discountPercent ?? detail.discountPercent,
      promotionName: p.promotionName ?? detail.promotionName,
      inStock: detail.inStock ?? p.inStock,
      ratingAverage: p.ratingAverage,
      ratingCount: p.ratingCount,
      soldCount: p.soldCount > 0 ? p.soldCount : detail.soldCount,
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    _cubit.close();
    super.dispose();
  }

  List<String> _images(ProductDetailResponse? detail) {
    final images = <String>[
      ...?detail?.images,
      if ((detail?.images.isEmpty ?? true) && (detail?.imageUrl ?? widget.product.imageUrl) != null)
        (detail?.imageUrl ?? widget.product.imageUrl)!,
      for (final v in detail?.productVariants ?? const <ProductVariantResponse>[])
        if (v.imageUrl != null) v.imageUrl!,
    ];
    return images.toSet().toList();
  }

  void _select(ProductVariantResponse variant, List<String> images) {
    setState(() {
      _variant = _variant?.id == variant.id ? null : variant;
      _quantity = 1;
    });
    final index = variant.imageUrl == null ? -1 : images.indexOf(variant.imageUrl!);
    if (index >= 0 && _pageController.hasClients) {
      _pageController.animateToPage(index, duration: const Duration(milliseconds: 350), curve: Curves.easeInOut);
    }
  }

  /// Chỉ khách hàng mua hàng; chủ / nhân viên lập đơn tại quầy trong khu quản lý.
  Future<bool> _ensureCustomer() async {
    if (!await SessionNavigator.ensureSignedIn(context) || !mounted) return false;
    final session = getIt<SessionCubit>().session;
    if (session == null || !session.role.isCustomer) {
      AppToast.info(context, 'Chỉ tài khoản khách hàng mới mua hàng được.');
      return false;
    }
    return true;
  }

  bool _requireVariant() {
    if (_variant == null) {
      AppToast.info(context, 'Vui lòng chọn phân loại (màu / kích cỡ).');
      return false;
    }
    return true;
  }

  Future<void> _addToCart() async {
    if (_adding || !_requireVariant() || !await _ensureCustomer()) return;
    final userId = getIt<SessionCubit>().session?.userId;
    if (userId == null || !mounted) return;
    setState(() => _adding = true);
    final result = await runAction(() => getIt<CartRepository>().addItem(userId, _variant!.id!, _quantity));
    if (!mounted) return;
    setState(() => _adding = false);
    if (result.isSuccess) {
      getIt<NotificationEvents>().notifyChanged();
      AppToast.success(context, CheckoutStrings.addedToCart);
    } else {
      AppToast.error(context, result.error!);
    }
  }

  Future<void> _buyNow() async {
    if (!_requireVariant() || !await _ensureCustomer() || !mounted) return;
    await context.router.push(CheckoutRoute(
      lines: [CheckoutLine(variantId: _variant!.id!, quantity: _quantity)],
    ));
  }

  void _openChat(ProductDetailResponse? detail) {
    final product = _summary(detail);
    final storeId = product.storeId;
    final id = product.id;
    if (storeId == null || id == null) return;
    context.openStoreChat(
      storeId,
      draft: ChatStrings.productQuestion,
      attach: ChatProduct(
        id: id,
        name: detail?.name ?? product.name ?? '',
        imageUrl: product.imageUrl,
        price: product.effectivePrice,
        categoryName: product.categoryName,
        storeId: storeId,
        storeName: product.storeName,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _cubit,
      child: BlocBuilder<ProductDetailCubit, ProductDetailState>(
        builder: (context, state) {
          if (state.status == ProductDetailStatus.failure && state.product == null) {
            return AppPage(
              title: widget.product.name ?? '',
              body: AppFailureView(
                message: state.errorMessage ?? ErrorStrings.notFound,
                onRetry: () => _cubit.load(widget.product.id),
              ),
            );
          }
          final detail = state.product;
          final loading = detail == null;
          final images = _images(detail);
          final variants = detail?.productVariants ?? const <ProductVariantResponse>[];
          final soldOut = (detail?.inStock ?? widget.product.inStock) == false;
          return Scaffold(
            backgroundColor: AppColors.surface,
            bottomNavigationBar: _BottomBar(
              canChat: _summary(detail).storeId != null,
              soldOut: soldOut || (_variant?.soldOut ?? false),
              paused: detail?.storePaused ?? false,
              adding: _adding,
              onChat: () => _openChat(detail),
              onAddToCart: _addToCart,
              onBuyNow: _buyNow,
            ),
            body: CustomScrollView(
              slivers: [
                SliverAppBar(
                  expandedHeight: MediaQuery.sizeOf(context).height * 0.42,
                  pinned: true,
                  backgroundColor: AppColors.surface,
                  foregroundColor: AppColors.ink,
                  actions: [
                    if (widget.product.id != null)
                      IconButton(
                        tooltip: 'Chia sẻ',
                        icon: const Icon(Icons.share_outlined),
                        onPressed: () => ShareLinks.copy(context, ShareLinks.product(widget.product.id!), what: 'sản phẩm'),
                      ),
                    CompareButton(product: widget.product),
                    FavoriteButton(productId: widget.product.id, filled: false),
                    if (widget.product.id != null)
                      ReportProductButton(productId: widget.product.id!, productName: detail?.name ?? widget.product.name),
                  ],
                  flexibleSpace: FlexibleSpaceBar(
                    background: _Gallery(
                      images: images,
                      controller: _pageController,
                      index: _imageIndex,
                      onPage: (i) => setState(() => _imageIndex = i),
                      soldOut: soldOut,
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: loading
                      ? const Padding(padding: EdgeInsets.all(AppSpacing.xxl), child: AppLoadingView())
                      : _Info(
                          product: _summary(detail),
                          detail: detail,
                          variant: _variant,
                          variants: variants,
                          quantity: _quantity,
                          onSelect: (v) => _select(v, images),
                          onQuantity: (q) => setState(() => _quantity = q),
                        ),
                ),
                if (!loading && widget.product.id != null)
                  SliverToBoxAdapter(
                    child: ProductReviewsSection(
                      productId: widget.product.id!,
                      productName: detail.name ?? widget.product.name,
                    ),
                  ),
                if (!loading && widget.product.id != null)
                  SliverToBoxAdapter(
                    child: ProductQuestionsSection(
                      productId: widget.product.id!,
                      productName: detail.name ?? widget.product.name,
                    ),
                  ),
                if (!loading && widget.product.id != null)
                  SliverToBoxAdapter(
                    child: RelatedProducts(productId: widget.product.id!, kind: ProductSuggestion.boughtTogether),
                  ),
                if (!loading && widget.product.id != null)
                  SliverToBoxAdapter(child: RelatedProducts(productId: widget.product.id!)),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _Gallery extends StatelessWidget {
  const _Gallery({
    required this.images,
    required this.controller,
    required this.index,
    required this.onPage,
    required this.soldOut,
  });

  final List<String> images;
  final PageController controller;
  final int index;
  final ValueChanged<int> onPage;
  final bool soldOut;

  @override
  Widget build(BuildContext context) {
    if (images.isEmpty) {
      return Container(
        color: AppColors.surfaceSunk,
        child: const Center(child: Icon(Icons.image_outlined, size: 48, color: AppColors.inkTertiary)),
      );
    }
    return Stack(
      alignment: Alignment.bottomCenter,
      children: [
        PageView.builder(
          controller: controller,
          itemCount: images.length,
          onPageChanged: onPage,
          itemBuilder: (_, i) {
            final url = AppConfig.resolveImageUrl(images[i]);
            // Chạm ảnh để xem toàn màn hình, phóng to được.
            return GestureDetector(
              onTap: () => ImageViewer.show(context, images, initial: i),
              child: Container(
                color: AppColors.surfaceSunk,
                child: url == null
                    ? null
                    : Image.network(
                        url,
                        fit: BoxFit.contain,
                        semanticLabel: 'Ảnh sản phẩm ${i + 1}',
                        errorBuilder: (_, __, ___) =>
                            const Center(child: Icon(Icons.broken_image_outlined, color: AppColors.inkTertiary)),
                      ),
              ),
            );
          },
        ),
        if (soldOut)
          const Positioned(top: 96, right: 16, child: StockTag(label: CheckoutStrings.soldOut)),
        if (images.length > 1)
          Positioned(
            bottom: 16,
            child: Row(
              children: [
                for (var i = 0; i < images.length; i++)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    width: index == i ? 18 : 7,
                    height: 7,
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(4),
                      color: index == i ? AppColors.primary : AppColors.inkTertiary.withValues(alpha: 0.5),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

class _Info extends StatelessWidget {
  const _Info({
    required this.product,
    required this.detail,
    required this.variant,
    required this.variants,
    required this.quantity,
    required this.onSelect,
    required this.onQuantity,
  });

  final ProductResponse product;
  final ProductDetailResponse? detail;
  final ProductVariantResponse? variant;
  final List<ProductVariantResponse> variants;
  final int quantity;
  final ValueChanged<ProductVariantResponse> onSelect;
  final ValueChanged<int> onQuantity;

  @override
  Widget build(BuildContext context) {
    final name = detail?.name ?? product.name ?? '';
    final category = detail?.categoryName ?? product.categoryName;
    final price = variant != null ? variant!.effectivePrice : (detail?.salePrice ?? detail?.basePrice ?? product.effectivePrice);
    final original = variant != null ? variant!.price : (detail?.basePrice ?? product.basePrice);
    final promotion = variant?.promotionName ?? detail?.promotionName ?? product.promotionName;
    final promotionEndsAt = variant != null ? variant!.promotionEndsAt : detail?.promotionEndsAt;
    final sold = detail?.soldCount ?? product.soldCount;
    final stock = variant?.stock;
    final maxQuantity = stock ?? 99;
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.md, AppSpacing.md, AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (category != null) StatusBadge(label: category),
          const Gap(AppSpacing.xs),
          Text(name, style: AppTextStyles.headline),
          if (product.ratingCount > 0 || sold > 0) ...[
            const Gap(AppSpacing.xxs),
            Row(
              children: [
                if (product.ratingCount > 0) ...[
                  StarRow(rating: product.ratingAverage ?? 0, size: 16),
                  const Gap(AppSpacing.xxs),
                ],
                Flexible(
                  child: Text(
                    [
                      if (product.ratingCount > 0)
                        '${product.ratingAverage?.toStringAsFixed(1)} · ${product.ratingCount} đánh giá',
                      if (sold > 0) 'Đã bán ${Fmt.number(sold)}',
                    ].join(' · '),
                    style: AppTextStyles.bodySmall,
                  ),
                ),
              ],
            ),
          ],
          const Gap(AppSpacing.xs),
          PriceText(price: price, originalPrice: original, size: PriceSize.large),
          if (promotion != null && (price ?? 0) < (original ?? 0)) ...[
            const Gap(AppSpacing.xxs),
            Row(
              children: [
                const Icon(Icons.local_offer_outlined, size: 16, color: AppColors.primary),
                const Gap(AppSpacing.xxs),
                Expanded(child: Text(promotion, style: AppTextStyles.bodySmall.colored(AppColors.primary))),
              ],
            ),
            if (promotionEndsAt != null) ...[
              const Gap(AppSpacing.xxs),
              PromotionCountdown(endsAt: promotionEndsAt),
            ],
          ],
          if (product.storeId != null && product.id != null)
            StoreCoupons(storeId: product.storeId!, productId: product.id!),
          if (product.storeName != null) ...[
            const Gap(AppSpacing.sm),
            InkWell(
              borderRadius: AppRadius.smAll,
              // Mở trang cửa hàng: thông tin, đánh giá chung và mọi sản phẩm đang bán.
              onTap: product.storeId == null ? null : () => context.router.push(StorePageRoute(storeId: product.storeId!)),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    const Icon(Icons.storefront_outlined, size: 18, color: AppColors.inkSecondary),
                    const Gap(AppSpacing.xxs),
                    Expanded(child: Text(product.storeName!, style: AppTextStyles.bodyMedium)),
                    if (product.storeId != null) ...[
                      Text('Xem cửa hàng', style: AppTextStyles.bodySmall.colored(AppColors.primary)),
                      const Icon(Icons.chevron_right_rounded, size: 18, color: AppColors.primary),
                    ],
                  ],
                ),
              ),
            ),
          ],
          if (detail?.shippingFee != null) ...[
            const Gap(AppSpacing.xs),
            Row(
              children: [
                const Icon(Icons.local_shipping_outlined, size: 18, color: AppColors.inkSecondary),
                const Gap(AppSpacing.xxs),
                Expanded(
                  child: Text(
                    CheckoutStrings.shippingPolicy(detail!.shippingFee!, detail!.freeShippingThreshold),
                    style: AppTextStyles.bodySmall,
                  ),
                ),
              ],
            ),
          ],
          if (detail?.storePaused ?? false) ...[
            const Gap(AppSpacing.sm),
            NoticeBanner(
              text: 'Cửa hàng đang tạm nghỉ, chưa nhận đơn mới'
                  '${(detail!.storePauseNote ?? '').isEmpty ? '.' : ': ${detail!.storePauseNote}'}',
              icon: Icons.storefront_outlined,
              tone: StatusTone.warning,
            ),
          ],
          const Divider(height: AppSpacing.xl),
          Row(
            children: [
              Expanded(child: Text('Phân loại', style: AppTextStyles.subtitle)),
              if (SizeGuide.appliesTo(variants.map((v) => v.size)))
                AppButton.text(
                  label: 'Hướng dẫn chọn size',
                  icon: Icons.straighten_rounded,
                  onPressed: () => SizeGuide.show(context, available: variants.map((v) => v.size)),
                ),
            ],
          ),
          const Gap(AppSpacing.xs),
          if (variants.isEmpty)
            Text('Sản phẩm chưa có phân loại để đặt.', style: AppTextStyles.bodySmall)
          else
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                for (final v in variants)
                  _VariantChip(variant: v, selected: variant?.id == v.id, onTap: v.soldOut ? null : () => onSelect(v)),
              ],
            ),
          if (variant != null) ...[
            const Gap(AppSpacing.md),
            Row(
              children: [
                Text('Số lượng', style: AppTextStyles.subtitle),
                const Spacer(),
                if (stock != null) ...[
                  Text('Còn $stock', style: AppTextStyles.bodySmall),
                  const Gap(AppSpacing.sm),
                ],
                _Stepper(
                  value: quantity,
                  onDecrease: quantity > 1 ? () => onQuantity(quantity - 1) : null,
                  onIncrease: quantity < maxQuantity ? () => onQuantity(quantity + 1) : null,
                ),
              ],
            ),
          ],
          const Divider(height: AppSpacing.xl),
          Text('Mô tả', style: AppTextStyles.subtitle),
          const Gap(AppSpacing.xs),
          Text(
            (detail?.description ?? product.description ?? '').isEmpty
                ? 'Chưa có mô tả.'
                : (detail?.description ?? product.description)!,
            style: AppTextStyles.body.colored(AppColors.inkSecondary),
          ),
          if (variant?.sku != null) ...[
            const Gap(AppSpacing.md),
            InfoRow(label: 'Mã SKU', value: variant!.sku, icon: Icons.qr_code_2_rounded),
          ],
        ],
      ),
    );
  }
}

class _VariantChip extends StatelessWidget {
  const _VariantChip({required this.variant, required this.selected, this.onTap});

  final ProductVariantResponse variant;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final label = [variant.color, variant.size].where((p) => p != null && p.trim().isNotEmpty).join(' / ');
    final disabled = onTap == null;
    return InkWell(
      onTap: onTap,
      borderRadius: AppRadius.smAll,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
        decoration: BoxDecoration(
          color: selected ? AppColors.primarySoft : AppColors.surface,
          borderRadius: AppRadius.smAll,
          border: Border.all(color: selected ? AppColors.primary : AppColors.line, width: selected ? 1.5 : 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label.isEmpty ? 'Mặc định' : label,
              style: AppTextStyles.bodyMedium.copyWith(
                color: disabled ? AppColors.inkTertiary : AppColors.ink,
                decoration: disabled ? TextDecoration.lineThrough : null,
              ),
            ),
            Text(
              disabled ? CheckoutStrings.soldOut : Fmt.money(variant.effectivePrice),
              style: AppTextStyles.caption.colored(disabled ? AppColors.danger : AppColors.inkSecondary),
            ),
          ],
        ),
      ),
    );
  }
}

class _Stepper extends StatelessWidget {
  const _Stepper({required this.value, this.onDecrease, this.onIncrease});

  final int value;
  final VoidCallback? onDecrease;
  final VoidCallback? onIncrease;

  @override
  Widget build(BuildContext context) {
    Widget button(IconData icon, VoidCallback? onTap) => InkWell(
          onTap: onTap,
          borderRadius: AppRadius.smAll,
          child: Padding(
            padding: const EdgeInsets.all(6),
            child: Icon(icon, size: 18, color: onTap == null ? AppColors.inkTertiary : AppColors.ink),
          ),
        );
    return Container(
      decoration: BoxDecoration(border: Border.all(color: AppColors.line), borderRadius: AppRadius.smAll),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          button(Icons.remove_rounded, onDecrease),
          SizedBox(width: 32, child: Text('$value', textAlign: TextAlign.center, style: AppTextStyles.bodyStrong)),
          button(Icons.add_rounded, onIncrease),
        ],
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({
    required this.canChat,
    required this.soldOut,
    this.paused = false,
    required this.adding,
    required this.onChat,
    required this.onAddToCart,
    required this.onBuyNow,
  });

  final bool canChat;
  final bool soldOut;

  /// Cửa hàng tạm nghỉ: khoá thêm giỏ / mua ngay.
  final bool paused;
  final bool adding;
  final VoidCallback onChat;
  final VoidCallback onAddToCart;
  final VoidCallback onBuyNow;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.sm, AppSpacing.md, AppSpacing.sm),
        decoration: const BoxDecoration(
          color: AppColors.surface,
          border: Border(top: BorderSide(color: AppColors.lineSoft)),
        ),
        child: Row(
          children: [
            if (canChat) ...[
              CircleIconButton(
                icon: Icons.chat_bubble_outline_rounded,
                tooltip: ChatStrings.messageStore,
                background: AppColors.surfaceSunk,
                size: 44,
                onPressed: onChat,
              ),
              const Gap(AppSpacing.xs),
            ],
            Expanded(
              child: AppButton.secondary(
                label: 'Thêm vào giỏ',
                icon: Icons.add_shopping_cart_rounded,
                loading: adding,
                onPressed: soldOut || paused || adding ? null : onAddToCart,
              ),
            ),
            const Gap(AppSpacing.xs),
            Expanded(
              child: AppButton(
                label: paused ? 'Tạm nghỉ' : soldOut ? CheckoutStrings.soldOut : 'Mua ngay',
                onPressed: soldOut || paused ? null : onBuyNow,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

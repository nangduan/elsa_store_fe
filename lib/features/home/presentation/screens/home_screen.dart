import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/component/component.dart';
import '../../../../core/text/checkout_strings.dart';
import '../../../../core/text/state_strings.dart';
import '../../../../core/navigation/app_router.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/di/injector.dart';
import '../../../ai/presentation/ai_widgets.dart';
import '../../../chat/presentation/chat_entry.dart';
import '../../../notification/presentation/notification_bell.dart';
import '../cubit/home_cubit.dart';
import '../widgets/home_highlights.dart';
import '../../../wishlist/favorite_button.dart';
import '../../../review/presentation/widgets/stars.dart';
import '../../../recent/recently_viewed_strip.dart';
import '../widgets/home_banners.dart';

@RoutePage()
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => getIt<HomeCubit>()..load()),
        BlocProvider(create: (_) => getIt<HomeHighlightsCubit>()..load()),
      ],
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          centerTitle: false,
          automaticallyImplyLeading: false, // Bỏ nút Back
          title: const Text(
            ' ELSA STORE ',
            style: TextStyle(
              color: Colors.black,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.2,
              fontSize: 20,
            ),
          ),
          actions: [
            const ChatInboxButton(),
            const NotificationBell(),
          ],
        ),
        body: BlocBuilder<HomeCubit, HomeState>(
          builder: (context, state) {
            if (state.status == HomeStatus.loading) {
              return const Center(
                child: CircularProgressIndicator(color: Colors.black),
              );
            }

            // Mất mạng / máy chủ lỗi / lỗi yêu cầu: component theo nhóm lỗi, nút "Tải lại" gọi lại API.
            if (state.status == HomeStatus.failure) {
              return state.loadError == null
                  ? AppErrorView(onRetry: context.read<HomeCubit>().retry)
                  : AppFailureView.fromError(state.loadError!, onRetry: context.read<HomeCubit>().retry);
            }

            final reloadProducts = context.read<HomeCubit>().refresh;
            final category = state.categories.where((c) => c.id == state.selectedCategoryId).firstOrNull;

            return RefreshIndicator(
              // Kéo xuống: tải lại danh mục (ADMIN vừa thêm) và sản phẩm của chip đang chọn, giữ nguyên chip.
              onRefresh: () => Future.wait([
                context.read<HomeCubit>().refresh(),
                context.read<HomeHighlightsCubit>().load(),
              ]),
              color: Colors.black,
              // Cuộn gần cuối: tải thêm trang sản phẩm (máy chủ trả từng trang 20 sản phẩm).
              child: NotificationListener<ScrollNotification>(
                onNotification: (n) {
                  if (n.metrics.extentAfter < 600) context.read<HomeCubit>().loadMore();
                  return false;
                },
                child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                children: [
                  const SizedBox(height: 10),
                  // Banner do ADMIN quản lý; chưa có banner nào thì không chiếm chỗ.
                  const HomeBannerCarousel(),
                  const AiAssistantEntry(margin: EdgeInsets.only(top: 12)),
                  // Đang giảm giá / bán chạy lấy từ BE (thay banner tĩnh trước đây).
                  const HomeHighlightsSection(),
                  const RecentlyViewedStrip(padding: EdgeInsets.only(top: 24)),
                  const ForYouStrip(),
                  const SizedBox(height: 30),
                  _buildSectionTitle('Danh mục', showSeeAll: false),
                  const SizedBox(height: 16),
                  BlocBuilder<HomeCubit, HomeState>(
                    buildWhen: (previous, current) =>
                        previous.selectedCategoryId !=
                        current.selectedCategoryId,
                    builder: (context, state) {
                      return SizedBox(
                        height: 45,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          // Chip đầu "Tất cả" bỏ lọc danh mục.
                          itemCount: state.categories.length + 1,
                          separatorBuilder: (_, __) =>
                              const SizedBox(width: 10),
                          itemBuilder: (_, i) {
                            final item = i == 0 ? null : state.categories[i - 1];
                            final selected = item?.id == state.selectedCategoryId;
                            return GestureDetector(
                              onTap: () {
                                context.read<HomeCubit>().selectedCategory(
                                  categoryId: item?.id,
                                );
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                ),
                                decoration: BoxDecoration(
                                  color: selected
                                      ? Colors.black
                                      : Colors.grey.shade50,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: Colors.grey.shade100,
                                  ),
                                ),
                                child: Center(
                                  child: Text(
                                    item == null ? 'Tất cả' : item.name ?? '-',
                                    style: TextStyle(
                                      color: selected
                                          ? Colors.white
                                          : Colors.black,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 30),
                  _buildSectionTitle(
                    'Hàng mới',
                    // Toàn bộ sản phẩm mới nhất, kèm tìm / lọc / sắp xếp.
                    onSeeAll: () => context.router.push(SearchRoute(showAll: true)),
                  ),
                  const SizedBox(height: 16),

                  // Lưới sản phẩm; lỗi hoặc chưa có sản phẩm thì hiện component trạng thái kèm nút "Tải lại".
                  if (state.productsError != null)
                    AppFailureView.fromError(state.productsError!, compact: true, onRetry: reloadProducts)
                  else if (state.products.isEmpty)
                    AppNoProductsView(
                      compact: true,
                      message: category?.name == null
                          ? StateStrings.noProductsMessage
                          : StateStrings.noProductsIn(category!.name!),
                      onRetry: reloadProducts,
                    )
                  else
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 20,
                          crossAxisSpacing: 15,
                          childAspectRatio: 0.7,
                        ),
                    itemCount: state.products.length,
                    itemBuilder: (_, i) {
                      final p = state.products[i];
                      return GestureDetector(
                        onTap: () {
                          context.router.push(
                            ProductDetailFullRoute(product: p),
                          );
                        },
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Stack(
                                children: [
                                  Positioned.fill(
                                    child: Container(
                                      decoration: BoxDecoration(
                                        color: Colors.grey.shade100,
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                      child: Opacity(
                                        opacity: p.soldOut ? 0.45 : 1,
                                        child: _buildProductImage(p.imageUrl),
                                      ),
                                    ),
                                  ),
                                  if (p.hasDiscount && p.discountPercent != null)
                                    Positioned(
                                      top: 8,
                                      left: 8,
                                      child: DiscountBadge(percent: p.discountPercent!),
                                    ),
                                  if (p.soldOut)
                                    const Positioned(
                                      top: 8,
                                      right: 8,
                                      child: StockTag(label: CheckoutStrings.soldOut),
                                    ),
                                  Positioned(
                                    right: 6,
                                    bottom: 6,
                                    child: FavoriteButton(productId: p.id, size: 18),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              p.name ?? '-',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              p.storeName ?? p.categoryName ?? '-',
                              style: TextStyle(
                                color: Colors.grey.shade500,
                                fontSize: 12,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            RatingBadge(average: p.ratingAverage, count: p.ratingCount, sold: p.soldCount),
                            const SizedBox(height: 4),
                            PriceText(
                              price: p.effectivePrice,
                              originalPrice: p.basePrice,
                              size: PriceSize.small,
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                  if (state.loadingMore)
                    const Padding(
                      padding: EdgeInsets.only(top: 20),
                      child: Center(child: CircularProgressIndicator(color: Colors.black)),
                    ),
                  const SizedBox(height: 30),
                ],
              ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildProductImage(String? imageUrl) {
    final resolved = _resolveImageUrl(imageUrl);
    if (resolved == null) {
      return const Center(
        child: Icon(Icons.shopping_bag_outlined, color: Colors.grey, size: 40),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Image.network(
        resolved,
        fit: BoxFit.fitWidth,
        width: double.infinity,
        height: double.infinity,
        errorBuilder: (_, __, ___) {
          return const Center(
            child: Icon(
              Icons.shopping_bag_outlined,
              color: Colors.grey,
              size: 40,
            ),
          );
        },
      ),
    );
  }

  String? _resolveImageUrl(String? path) {
    if (path == null || path.isEmpty) {
      return null;
    }

    if (path.startsWith('http://') || path.startsWith('https://')) {
      return path;
    }

    final baseUrl = "${AppConfig.baseUrl}$path";
    return baseUrl;
  }

  Widget _buildSectionTitle(
    String title, {
    bool showSeeAll = true,
    void Function()? onSeeAll,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            letterSpacing: -0.5,
          ),
        ),
        if (showSeeAll)
          GestureDetector(
            onTap: onSeeAll,
            child: Text(
              'Xem tất cả',
              style: TextStyle(
                color: Colors.grey.shade500,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ),
      ],
    );
  }
}

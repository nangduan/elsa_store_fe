import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/component/price_text.dart';
import '../../../../core/text/checkout_strings.dart';
import '../../../../core/navigation/app_router.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/di/injector.dart';
import '../../../ai/presentation/ai_widgets.dart';
import '../../../chat/presentation/chat_entry.dart';
import '../../../notification/presentation/notification_bell.dart';
import '../cubit/home_cubit.dart';
import '../../../wishlist/favorite_button.dart';
import '../../../review/presentation/widgets/stars.dart';
import '../../../recent/recently_viewed_strip.dart';

@RoutePage()
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<HomeCubit>()..load(),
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

            if (state.status == HomeStatus.failure) {
              return Center(
                child: Text(state.errorMessage ?? 'Tải dữ liệu thất bại'),
              );
            }

            return RefreshIndicator(
              onRefresh: () async =>
                  context.read<HomeCubit>().selectedCategory(),
              color: Colors.black,
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                children: [
                  const SizedBox(height: 10),
                  // Banner Section
                  Container(
                    height: 180,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(20),
                      image: const DecorationImage(
                        image: NetworkImage(
                          'https://images.unsplash.com/photo-1441986300917-64674bd600d8?q=80&w=1000&auto=format&fit=crop',
                        ), // Placeholder fashion image
                        fit: BoxFit.cover,
                      ),
                    ),
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        gradient: LinearGradient(
                          begin: Alignment.bottomRight,
                          colors: [
                            Colors.black.withValues(alpha: 0.4),
                            Colors.transparent,
                          ],
                        ),
                      ),
                      padding: const EdgeInsets.all(20),
                      child: const Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Bộ sưu tập mới',
                            style: TextStyle(color: Colors.white, fontSize: 14),
                          ),
                          Text(
                            'GIẢM GIÁ ĐẾN 50%',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const AiAssistantEntry(margin: EdgeInsets.only(top: 12)),
                  const RecentlyViewedStrip(padding: EdgeInsets.only(top: 24)),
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
                          itemCount: state.categories.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(width: 10),
                          itemBuilder: (_, i) {
                            final item = state.categories[i];
                            return GestureDetector(
                              onTap: () {
                                context.read<HomeCubit>().selectedCategory(
                                  categoryId: item.id,
                                );
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                ),
                                decoration: BoxDecoration(
                                  color: item.id == state.selectedCategoryId
                                      ? Colors.black
                                      : Colors.grey.shade50,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: Colors.grey.shade100,
                                  ),
                                ),
                                child: Center(
                                  child: Text(
                                    item.name ?? '-',
                                    style: TextStyle(
                                      color: item.id == state.selectedCategoryId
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

                  // Product Grid (Thay thế ListTile cũ)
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
                            RatingBadge(average: p.ratingAverage, count: p.ratingCount),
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
                  const SizedBox(height: 30),
                ],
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

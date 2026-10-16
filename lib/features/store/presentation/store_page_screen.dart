import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../core/bloc/load_state.dart';
import '../../../core/bloc/paged_cubit.dart';
import '../../../core/color/app_colors.dart';
import '../../../core/color/status_colors.dart';
import '../../../core/component/component.dart';
import '../../../core/di/injector.dart';
import '../../../core/network/paged.dart';
import '../../../core/style/style.dart';
import '../../../core/text/text.dart';
import '../../../core/utils/formatters.dart';
import '../../chat/presentation/chat_entry.dart';
import '../../home/data/models/product_response.dart';
import '../../search/domain/search.dart';
import '../../search/presentation/widgets/product_grid_card.dart';
import '../../product/presentation/widgets/store_coupons.dart';
import '../domain/entities/store.dart';
import '../domain/repositories/store_repository.dart';
import '../../../core/navigation/app_router.dart';
import '../../auth/presentation/session/session_cubit.dart';
import '../../../core/utils/share_links.dart';

/// Nút Theo dõi: khách chưa đăng nhập thì mở màn đăng nhập.
class _FollowButton extends StatelessWidget {
  const _FollowButton({required this.store});

  final Store store;

  @override
  Widget build(BuildContext context) {
    final following = store.following ?? false;
    final label = following ? 'Đang theo dõi' : 'Theo dõi';
    final icon = following ? Icons.check_rounded : Icons.add_rounded;
    Future<void> onPressed() async {
      if (getIt<SessionCubit>().session == null) {
        await context.router.push(LoginRoute());
        return;
      }
      await AppAction.run(
        context,
        () => context.read<StorePageCubit>().toggleFollow(),
        successMessage: following ? 'Đã bỏ theo dõi' : 'Đã theo dõi — bạn sẽ nhận tin khi có sản phẩm mới',
      );
    }

    return following
        ? AppButton.secondary(label: label, icon: icon, expand: true, onPressed: onPressed)
        : AppButton(label: label, icon: icon, expand: true, onPressed: onPressed);
  }
}

/// Thông tin công khai của một cửa hàng.
@injectable
class StorePageCubit extends LoadCubit<Store> {
  StorePageCubit(this._repository);

  final StoreRepository _repository;
  int? _id;

  StorePageCubit init(int id) {
    _id = id;
    return this;
  }

  @override
  Future<void> load() => guard(() => _repository.publicStore(_id!));

  /// Bật / tắt theo dõi; thành công thì trang hiện ngay số người theo dõi mới.
  Future<ActionResult<Store>> toggleFollow() async {
    final following = state.data?.following ?? false;
    final result = await runAction(() => _repository.setFollowing(_id!, follow: !following));
    if (result.isSuccess && !isClosed) emit(state.toSuccess(result.value!));
    return result;
  }
}

/// Sản phẩm đang bán của một cửa hàng, sắp xếp được.
@injectable
class StoreProductsCubit extends PagedCubit<ProductResponse> {
  StoreProductsCubit(this._repository) : super(pageSize: 20);

  final SearchRepository _repository;
  SearchQuery query = const SearchQuery(showAll: true);

  StoreProductsCubit init(int storeId) {
    query = SearchQuery(showAll: true, storeId: storeId);
    return this;
  }

  @override
  Future<Paged<ProductResponse>> fetch({required int page, required int size}) =>
      _repository.search(query, page: page, size: size);

  Future<void> sortBy(SearchSort sort) {
    if (sort == query.sort) return Future.value();
    query = query.copyWith(sort: sort);
    return load();
  }
}

/// Trang cửa hàng cho khách: tên, đánh giá chung, số sản phẩm / đã bán, chính sách giao hàng, giới thiệu, nút nhắn tin
/// và mọi sản phẩm đang bán (cuộn tải thêm).
@RoutePage()
class StorePageScreen extends StatelessWidget {
  const StorePageScreen({super.key, @PathParam('storeId') required this.storeId});

  final int storeId;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => getIt<StorePageCubit>().init(storeId)..load()),
        BlocProvider(create: (_) => getIt<StoreProductsCubit>().init(storeId)..load()),
      ],
      child: _StorePageView(storeId: storeId),
    );
  }
}

class _StorePageView extends StatelessWidget {
  const _StorePageView({required this.storeId});

  final int storeId;

  @override
  Widget build(BuildContext context) {
    final info = context.read<StorePageCubit>();
    final products = context.read<StoreProductsCubit>();
    return BlocBuilder<StorePageCubit, LoadState<Store>>(
      builder: (context, state) => AppPage(
        title: state.data?.name ?? 'Cửa hàng',
        actions: [
          if (state.data != null)
            IconButton(
              tooltip: 'Chia sẻ',
              icon: const Icon(Icons.share_outlined),
              onPressed: () => ShareLinks.copy(context, ShareLinks.store(state.data!.id), what: 'cửa hàng'),
            ),
        ],
        body: LoadStateView<Store>(
          state: state,
          onRetry: info.load,
          builder: (context, store) => RefreshIndicator(
            onRefresh: () async {
              await Future.wait([info.load(), products.load()]);
            },
            child: NotificationListener<ScrollNotification>(
              onNotification: (n) {
                if (n.metrics.pixels > n.metrics.maxScrollExtent - 400) products.loadMore();
                return false;
              },
              child: CustomScrollView(
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                    sliver: SliverToBoxAdapter(child: _StoreHeader(store: store)),
                  ),
                  SliverToBoxAdapter(
                    child: BlocBuilder<StoreProductsCubit, PagedState<ProductResponse>>(
                      buildWhen: (a, b) => a.total != b.total || a.status != b.status,
                      builder: (context, state) => Padding(
                        padding: const EdgeInsets.fromLTRB(16, AppSpacing.lg, 16, AppSpacing.xs),
                        child: Text(
                          state.status == ViewStatus.success ? 'Sản phẩm (${state.total})' : 'Sản phẩm',
                          style: AppTextStyles.subtitle,
                        ),
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: SizedBox(
                      height: 44,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        children: [
                          for (final sort in SearchSort.values)
                            Padding(
                              padding: const EdgeInsets.only(right: AppSpacing.xs),
                              child: BlocBuilder<StoreProductsCubit, PagedState<ProductResponse>>(
                                builder: (context, _) => ChoiceChip(
                                  label: Text(sort.label),
                                  selected: products.query.sort == sort,
                                  onSelected: (_) => products.sortBy(sort),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  BlocBuilder<StoreProductsCubit, PagedState<ProductResponse>>(
                    builder: (context, state) {
                      if (state.items.isEmpty) {
                        return SliverToBoxAdapter(
                          child: Padding(
                            padding: const EdgeInsets.only(top: AppSpacing.xl),
                            child: state.status == ViewStatus.failure
                                ? AppFailureView(message: state.error ?? '', kind: state.errorKind, onRetry: products.load)
                                : state.status == ViewStatus.success
                                    ? const AppEmptyView(title: 'Cửa hàng chưa có sản phẩm đang bán', showButton: false)
                                    : const AppLoadingView(),
                          ),
                        );
                      }
                      return SliverPadding(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, AppSpacing.xl),
                        sliver: SliverGrid(
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            mainAxisSpacing: 18,
                            crossAxisSpacing: 14,
                            childAspectRatio: 0.68,
                          ),
                          delegate: SliverChildBuilderDelegate(
                            (context, index) => ProductGridCard(product: state.items[index]),
                            childCount: state.items.length,
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StoreHeader extends StatelessWidget {
  const _StoreHeader({required this.store});

  final Store store;

  @override
  Widget build(BuildContext context) {
    final stats = [
      if (store.ratingAverage != null) '★ ${store.ratingAverage!.toStringAsFixed(1)} (${store.ratingCount} đánh giá)',
      '${store.productCount} sản phẩm',
      if (store.soldCount > 0) 'Đã bán ${Fmt.number(store.soldCount)}',
      if (store.followerCount > 0) '${Fmt.number(store.followerCount)} người theo dõi',
    ];
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              if ((store.imageUrl ?? '').isNotEmpty)
                NetworkThumb(path: store.imageUrl, size: 56, radius: BorderRadius.circular(28))
              else
                AppAvatar(name: store.name, size: 56),
              const Gap(AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(store.name, style: AppTextStyles.title, maxLines: 2, overflow: TextOverflow.ellipsis),
                    const Gap(2),
                    Text(stats.join(' · '), style: AppTextStyles.bodySmall),
                  ],
                ),
              ),
            ],
          ),
          if (store.paused) ...[
            const Gap(AppSpacing.sm),
            NoticeBanner(
              text: 'Cửa hàng đang tạm nghỉ, chưa nhận đơn mới'
                  '${(store.pauseNote ?? '').isEmpty ? '.' : ': ${store.pauseNote}'}',
              icon: Icons.storefront_outlined,
              tone: StatusTone.warning,
            ),
          ],
          const Gap(AppSpacing.sm),
          if ((store.address ?? '').isNotEmpty)
            InfoRow(label: 'Địa chỉ', value: store.address, icon: Icons.place_outlined),
          InfoRow(
            label: CheckoutStrings.shippingFee,
            value: CheckoutStrings.shippingPolicy(store.shippingFee, store.freeShippingThreshold),
            icon: Icons.local_shipping_outlined,
          ),
          if ((store.description ?? '').isNotEmpty) ...[
            const Gap(AppSpacing.xs),
            Text(store.description!, style: AppTextStyles.bodySmall.colored(AppColors.inkSecondary)),
          ],
          StoreCoupons(storeId: store.id),
          const Gap(AppSpacing.sm),
          if (store.following != null || getIt<SessionCubit>().session == null) ...[
            _FollowButton(store: store),
            const Gap(AppSpacing.xs),
          ],
          AppButton.secondary(
            label: ChatStrings.messageStore,
            icon: Icons.chat_bubble_outline_rounded,
            expand: true,
            onPressed: () => context.openStoreChat(store.id),
          ),
        ],
      ),
    );
  }
}

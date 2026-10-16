import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../core/bloc/paged_cubit.dart';
import '../../../core/component/component.dart';
import '../../../core/di/injector.dart';
import '../../../core/navigation/app_router.dart';
import '../../../core/network/paged.dart';
import '../../../core/style/style.dart';
import '../../../core/utils/formatters.dart';
import '../domain/entities/store.dart';
import '../domain/repositories/store_repository.dart';

@injectable
class FollowingStoresCubit extends PagedCubit<Store> {
  FollowingStoresCubit(this._repository) : super(pageSize: 20);

  final StoreRepository _repository;

  @override
  Future<Paged<Store>> fetch({required int page, required int size}) =>
      _repository.following(page: page, size: size);
}

/// Cửa hàng khách đang theo dõi; chạm để mở trang cửa hàng (bỏ theo dõi ở đó).
@RoutePage()
class FollowingStoresScreen extends StatelessWidget {
  const FollowingStoresScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<FollowingStoresCubit>()..load(),
      child: Builder(
        builder: (context) {
          final cubit = context.read<FollowingStoresCubit>();
          return AppPage(
            title: 'Cửa hàng đang theo dõi',
            body: BlocBuilder<FollowingStoresCubit, PagedState<Store>>(
              builder: (context, state) => PagedListView<Store>(
                state: state,
                onRefresh: cubit.load,
                onLoadMore: cubit.loadMore,
                empty: const AppEmptyView(
                  title: 'Chưa theo dõi cửa hàng nào',
                  message: 'Bấm "Theo dõi" ở trang cửa hàng để nhận tin khi có sản phẩm mới.',
                  showButton: false,
                ),
                itemBuilder: (context, store) => AppCard(
                  onTap: () async {
                    await context.router.push(StorePageRoute(storeId: store.id));
                    if (context.mounted) cubit.refresh();
                  },
                  child: Row(
                    children: [
                      NetworkThumb(path: store.imageUrl, size: 48, icon: Icons.storefront_outlined),
                      const Gap(AppSpacing.sm),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(store.name, style: AppTextStyles.bodyStrong, maxLines: 1, overflow: TextOverflow.ellipsis),
                            if ((store.address ?? '').isNotEmpty)
                              Text(store.address!, style: AppTextStyles.caption, maxLines: 1, overflow: TextOverflow.ellipsis),
                            if (store.ratingAverage != null)
                              Text('★ ${store.ratingAverage!.toStringAsFixed(1)} · ${Fmt.number(store.ratingCount)} đánh giá',
                                  style: AppTextStyles.caption),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right_rounded),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

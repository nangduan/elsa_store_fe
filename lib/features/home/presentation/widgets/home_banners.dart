import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/bloc/load_state.dart';
import '../../../../core/color/app_colors.dart';
import '../../../../core/component/component.dart';
import '../../../../core/config/app_config.dart';
import '../../../../core/di/injector.dart';
import '../../../../core/navigation/app_router.dart';
import '../../../../core/style/style.dart';
import '../../data/banners_data.dart';
import '../../data/models/product_response.dart';

@injectable
class HomeBannersCubit extends LoadCubit<List<HomeBanner>> {
  HomeBannersCubit(this._repository);

  final BannerRepository _repository;

  @override
  Future<void> load() => guard(_repository.showing);
}

/// Mở đích của banner: sản phẩm, trang cửa hàng, tìm kiếm theo danh mục / từ khoá.
Future<void> openBanner(BuildContext context, HomeBanner banner) async {
  final router = context.router;
  final id = banner.targetId;
  switch (banner.linkType) {
    case BannerLinkType.product when id != null:
      await router.push(ProductDetailFullRoute(product: ProductResponse(id: id)));
    case BannerLinkType.store when id != null:
      await router.push(StorePageRoute(storeId: id));
    case BannerLinkType.category when id != null:
      await router.push(SearchRoute(initialCategoryId: id));
    case BannerLinkType.search when (banner.linkValue ?? '').trim().isNotEmpty:
      await router.push(SearchRoute(initialKeyword: banner.linkValue!.trim()));
    default:
      break;
  }
}

/// Băng chuyền banner ở đầu trang chủ: tự chuyển mỗi 5 giây, chấm chỉ vị trí; không có banner thì ẩn hẳn.
class HomeBannerCarousel extends StatelessWidget {
  const HomeBannerCarousel({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<HomeBannersCubit>()..load(),
      child: BlocBuilder<HomeBannersCubit, LoadState<List<HomeBanner>>>(
        builder: (context, state) {
          final banners = state.data ?? const <HomeBanner>[];
          if (banners.isEmpty) return const SizedBox.shrink();
          return Padding(padding: const EdgeInsets.only(top: 12), child: _Carousel(banners: banners));
        },
      ),
    );
  }
}

class _Carousel extends StatefulWidget {
  const _Carousel({required this.banners});

  final List<HomeBanner> banners;

  @override
  State<_Carousel> createState() => _CarouselState();
}

class _CarouselState extends State<_Carousel> {
  final _controller = PageController();
  Timer? _timer;
  int _index = 0;

  @override
  void initState() {
    super.initState();
    if (widget.banners.length > 1) {
      _timer = Timer.periodic(const Duration(seconds: 5), (_) {
        if (!mounted || !_controller.hasClients) return;
        final next = (_index + 1) % widget.banners.length;
        _controller.animateToPage(next, duration: const Duration(milliseconds: 400), curve: Curves.easeOut);
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final banners = widget.banners;
    return Column(
      children: [
        AspectRatio(
          aspectRatio: 2.2,
          child: PageView.builder(
            controller: _controller,
            itemCount: banners.length,
            onPageChanged: (i) => setState(() => _index = i),
            itemBuilder: (context, i) => _BannerCard(banner: banners[i]),
          ),
        ),
        if (banners.length > 1) ...[
          const Gap(AppSpacing.xs),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < banners.length; i++)
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: i == _index ? 16 : 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: i == _index ? AppColors.primary : AppColors.lineSoft,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

class _BannerCard extends StatelessWidget {
  const _BannerCard({required this.banner});

  final HomeBanner banner;

  @override
  Widget build(BuildContext context) {
    final url = AppConfig.resolveImageUrl(banner.imageUrl);
    return Semantics(
      button: banner.linkType != BannerLinkType.none,
      label: banner.title,
      child: GestureDetector(
        onTap: () => openBanner(context, banner),
        child: ClipRRect(
          borderRadius: AppRadius.mdAll,
          child: Stack(
            fit: StackFit.expand,
            children: [
              const DecoratedBox(
                decoration: BoxDecoration(gradient: LinearGradient(colors: [AppColors.primary, AppColors.accent])),
              ),
              if (url != null)
                Image.network(url, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const SizedBox.shrink()),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [Color(0xAA000000), Color(0x00000000)],
                  ),
                ),
              ),
              Positioned(
                left: AppSpacing.md,
                right: AppSpacing.md,
                bottom: AppSpacing.sm,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      banner.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.subtitle.colored(Colors.white),
                    ),
                    if ((banner.subtitle ?? '').isNotEmpty)
                      Text(
                        banner.subtitle!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.bodySmall.colored(Colors.white),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/bloc/load_state.dart';
import '../../core/component/component.dart';
import '../../core/di/injector.dart';
import '../../core/style/style.dart';
import '../home/data/models/product_response.dart';
import '../search/presentation/widgets/product_grid_card.dart';
import 'wishlist.dart';

/// Sản phẩm khách đã thả tim. Bỏ tim ở đây (hoặc ở bất kỳ đâu) thì sản phẩm rời danh sách ngay.
@RoutePage()
class WishlistScreen extends StatelessWidget {
  const WishlistScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(create: (_) => getIt<WishlistProductsCubit>()..load(), child: const _WishlistView());
  }
}

class _WishlistView extends StatefulWidget {
  const _WishlistView();

  @override
  State<_WishlistView> createState() => _WishlistViewState();
}

class _WishlistViewState extends State<_WishlistView> {
  StreamSubscription<Set<int>>? _ids;

  @override
  void initState() {
    super.initState();
    // Thả thêm tim ở màn khác (chi tiết sản phẩm) rồi quay lại: tải lại cho đủ.
    _ids = getIt<WishlistCubit>().stream.listen((ids) {
      final shown = context.read<WishlistProductsCubit>().state.data?.map((p) => p.id).toSet() ?? const {};
      if (mounted && ids.difference(shown).isNotEmpty) context.read<WishlistProductsCubit>().load();
    });
  }

  @override
  void dispose() {
    _ids?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<WishlistProductsCubit>();
    return AppPage(
      title: 'Sản phẩm yêu thích',
      body: BlocBuilder<WishlistCubit, Set<int>>(
        bloc: getIt<WishlistCubit>(),
        builder: (context, liked) => BlocBuilder<WishlistProductsCubit, LoadState<List<ProductResponse>>>(
          builder: (context, state) => LoadStateView<List<ProductResponse>>(
            state: state,
            onRetry: cubit.load,
            isEmpty: (items) => items.where((p) => liked.contains(p.id)).isEmpty,
            empty: const AppEmptyView(
              title: 'Chưa có sản phẩm yêu thích',
              message: 'Chạm vào trái tim trên sản phẩm để lưu lại xem sau.',
              showButton: false,
            ),
            builder: (context, items) {
              // Bỏ tim thì ẩn ngay, không cần tải lại.
              final visible = items.where((p) => liked.contains(p.id)).toList();
              return RefreshIndicator(
                onRefresh: cubit.load,
                child: GridView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, AppSpacing.bottomBarClearance),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 18,
                    crossAxisSpacing: 14,
                    childAspectRatio: 0.66,
                  ),
                  itemCount: visible.length,
                  itemBuilder: (context, index) => ProductGridCard(product: visible[index]),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

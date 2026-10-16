import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/bloc/load_state.dart';
import '../../../../core/component/component.dart';
import '../../../../core/di/injector.dart';
import '../../../../core/style/style.dart';
import '../../../home/data/models/product_response.dart';
import '../../../home/presentation/widgets/product_mini_card.dart';
import '../../domain/repositories/product_repository.dart';

/// Các dải gợi ý cuối trang sản phẩm.
enum ProductSuggestion {
  boughtTogether('Khách mua sản phẩm này cũng mua'),
  similar('Sản phẩm tương tự');

  const ProductSuggestion(this.title);

  final String title;
}

@injectable
class RelatedProductsCubit extends LoadCubit<List<ProductResponse>> {
  RelatedProductsCubit(this._repository);

  final ProductRepository _repository;
  late int _productId;
  ProductSuggestion _kind = ProductSuggestion.similar;

  RelatedProductsCubit init(int productId, [ProductSuggestion kind = ProductSuggestion.similar]) {
    _productId = productId;
    _kind = kind;
    return this;
  }

  @override
  Future<void> load() => guard(() => switch (_kind) {
        ProductSuggestion.boughtTogether => _repository.boughtTogether(_productId),
        ProductSuggestion.similar => _repository.related(_productId),
      });
}

/// Một dải gợi ý ("Sản phẩm tương tự", "Khách mua sản phẩm này cũng mua") cuối trang sản phẩm; ẩn khi không có hoặc không
/// tải được (không chặn việc mua).
class RelatedProducts extends StatelessWidget {
  const RelatedProducts({super.key, required this.productId, this.kind = ProductSuggestion.similar});

  final int productId;
  final ProductSuggestion kind;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<RelatedProductsCubit>().init(productId, kind)..load(),
      child: BlocBuilder<RelatedProductsCubit, LoadState<List<ProductResponse>>>(
        builder: (context, state) {
          final products = state.data ?? const <ProductResponse>[];
          if (products.isEmpty) return const SizedBox.shrink();
          return Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, AppSpacing.xl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(kind.title, style: AppTextStyles.subtitle),
                const Gap(AppSpacing.xs),
                SizedBox(
                  height: 252,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: products.length,
                    separatorBuilder: (_, __) => const Gap(AppSpacing.sm),
                    itemBuilder: (context, index) => ProductMiniCard(product: products[index]),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

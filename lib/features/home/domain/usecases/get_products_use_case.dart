import '../../../../core/network/paged.dart';
import 'package:injectable/injectable.dart';

import '../../data/models/product_response.dart';
import '../repositories/home_repository.dart';

@injectable
class GetProductsUseCase {
  final HomeRepository repository;

  GetProductsUseCase(this.repository);

  Future<List<ProductResponse>> call({int? categoryId}) {
    return repository.getProducts(categoryId: categoryId);
  }

  /// Một trang sản phẩm đang bán (mới nhất trước).
  Future<Paged<ProductResponse>> page({int? categoryId, required int page, int size = 20}) {
    return repository.getProductsPage(categoryId: categoryId, page: page, size: size);
  }
}

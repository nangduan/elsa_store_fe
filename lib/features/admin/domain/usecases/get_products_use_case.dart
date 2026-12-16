import '../../../../core/network/paged.dart';
import 'package:injectable/injectable.dart';

import '../../data/models/product_response.dart';
import '../repositories/product_repository.dart';

@injectable
class GetProductsUseCase {
  final ProductRepository repository;

  GetProductsUseCase(this.repository);

  Future<List<ProductResponse>> call() {
    return repository.getProducts();
  }

  /// Một trang sản phẩm của cửa hàng, tìm trên máy chủ.
  Future<Paged<ProductResponse>> page({String? keyword, required int page, int size = 20}) {
    return repository.getProductsPage(keyword: keyword, page: page, size: size);
  }
}

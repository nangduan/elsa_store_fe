import '../../../../core/network/json_reader.dart';
import 'product_variant_response.dart';

class ProductDetailResponse {
  final int? id;
  final String? imageUrl;
  final String? name;
  final String? description;
  final double? basePrice;
  final String? categoryName;
  final List<String> images;
  final List<ProductVariantResponse> productVariants;
  final double? salePrice;
  final int? discountPercent;
  final String? promotionName;
  final bool? inStock;

  ProductDetailResponse({
    this.id,
    this.imageUrl,
    this.name,
    this.description,
    this.basePrice,
    this.categoryName,
    this.images = const [],
    this.productVariants = const [],
    this.salePrice,
    this.discountPercent,
    this.promotionName,
    this.inStock,
  });

  factory ProductDetailResponse.fromJson(Map<String, dynamic> json) {
    return ProductDetailResponse(
      id: json.intOrNull('id'),
      imageUrl: json.strOrNull('imageUrl'),
      name: json.strOrNull('name'),
      description: json.strOrNull('description'),
      basePrice: json.doubleOrNull('basePrice'),
      categoryName: json.strOrNull('categoryName'),
      images: json.strings('images'),
      productVariants: json.listOf('productVariants', ProductVariantResponse.fromJson),
      salePrice: json.doubleOrNull('salePrice'),
      discountPercent: json.intOrNull('discountPercent'),
      promotionName: json.strOrNull('promotionName'),
      inStock: json.boolOrNull('inStock'),
    );
  }
}

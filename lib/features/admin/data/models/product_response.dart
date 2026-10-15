class ProductResponse {
  final int? id;
  final String? imageUrl;
  final String? name;
  final String? description;
  final double? basePrice;
  final String? categoryName;
  final int? categoryId;

  /// 1: đang bán, 0: ẩn (khách không thấy); null coi như đang bán.
  final int? status;

  bool get hidden => status == 0;

  ProductResponse({
    this.id,
    this.imageUrl,
    this.name,
    this.description,
    this.basePrice,
    this.categoryName,
    this.categoryId,
    this.status,
  });

  factory ProductResponse.fromJson(Map<String, dynamic> json) {
    return ProductResponse(
      id: json['id'] as int?,
      imageUrl: json['imageUrl'] as String?,
      name: json['name'] as String?,
      description: json['description'] as String?,
      basePrice: (json['basePrice'] as num?)?.toDouble(),
      categoryName: json['categoryName'] as String?,
      categoryId: (json['categoryId'] as num?)?.toInt(),
      status: (json['status'] as num?)?.toInt(),
    );
  }
}

class ProductRequest {
  final String name;
  final String description;
  final double basePrice;
  final int categoryId;

  /// 1: đang bán, 0: ẩn; null thì BE giữ nguyên.
  final int? status;

  ProductRequest({
    required this.name,
    required this.description,
    required this.basePrice,
    required this.categoryId,
    this.status,
  });

  Map<String, dynamic> toJson() => {
        'name': name,
        'description': description,
        'basePrice': basePrice,
        'categoryId': categoryId,
        if (status != null) 'status': status,
      };
}

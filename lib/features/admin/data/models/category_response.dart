class CategoryResponse {
  final int? id;
  final String? name;
  final int? parentId;
  final String? parentName;

  /// 1 = danh mục cha, 2 = danh mục con (BE tính theo parent_id).
  final int? level;
  final int? childCount;
  final int? productCount;

  CategoryResponse({
    this.id,
    this.name,
    this.parentId,
    this.parentName,
    this.level,
    this.childCount,
    this.productCount,
  });

  factory CategoryResponse.fromJson(Map<String, dynamic> json) {
    return CategoryResponse(
      id: json['id'] as int?,
      name: json['name'] as String?,
      parentId: json['parentId'] as int?,
      parentName: json['parentName'] as String?,
      level: (json['level'] as num?)?.toInt(),
      childCount: (json['childCount'] as num?)?.toInt(),
      productCount: (json['productCount'] as num?)?.toInt(),
    );
  }
}

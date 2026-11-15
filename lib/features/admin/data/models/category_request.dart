class CategoryRequest {
  final String name;
  final int? parentId;

  CategoryRequest({
    required this.name,
    this.parentId,
  });

  Map<String, dynamic> toJson() => {
        'name': name,
        // Luôn gửi parentId (kể cả null) để sửa được danh mục con thành danh mục cha.
        'parentId': parentId,
      };
}

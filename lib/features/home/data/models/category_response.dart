class CategoryResponse {
  final int? id;
  final String? name;
  final int? parentId;
  final String? parentName;

  CategoryResponse({
    this.id,
    this.name,
    this.parentId,
    this.parentName,
  });

  factory CategoryResponse.fromJson(Map<String, dynamic> json) {
    return CategoryResponse(
      id: json['id'] as int?,
      name: json['name'] as String?,
      parentId: json['parentId'] as int?,
      parentName: json['parentName'] as String?,
    );
  }
}

/// Danh mục là cây hai tầng (Áo › Áo sơ mi). BE lọc theo danh mục gốc là ra cả sản phẩm của danh mục con.
extension CategoryTree on List<CategoryResponse> {
  /// Danh mục gốc (Áo, Giày, Túi xách…) cho dải chip trang chủ; dữ liệu chỉ có danh mục con lẻ thì trả hết.
  List<CategoryResponse> get roots {
    final roots = where((c) => c.parentId == null).toList();
    return roots.isEmpty ? this : roots;
  }

  /// Mọi danh mục, mỗi danh mục gốc kèm ngay sau là các danh mục con của nó; danh mục con mất cha để cuối.
  List<CategoryResponse> get grouped {
    final ids = {for (final c in this) c.id};
    final result = <CategoryResponse>[];
    for (final root in where((c) => c.parentId == null)) {
      result
        ..add(root)
        ..addAll(where((c) => c.parentId != null && c.parentId == root.id));
    }
    result.addAll(where((c) => c.parentId != null && !ids.contains(c.parentId)));
    return result;
  }
}

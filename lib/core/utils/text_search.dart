/// Tìm kiếm trên máy, không phân biệt hoa thường và dấu tiếng Việt ("giay" tìm được "Giày").
abstract final class TextSearch {
  static const _from = 'àáạảãâầấậẩẫăằắặẳẵèéẹẻẽêềếệểễìíịỉĩòóọỏõôồốộổỗơờớợởỡùúụủũưừứựửữỳýỵỷỹđ';
  static const _to = 'aaaaaaaaaaaaaaaaaeeeeeeeeeeeiiiiiooooooooooooooooouuuuuuuuuuuyyyyyd';

  static String fold(String value) {
    final buffer = StringBuffer();
    for (final rune in value.toLowerCase().runes) {
      final char = String.fromCharCode(rune);
      final index = _from.indexOf(char);
      buffer.write(index < 0 ? char : _to[index]);
    }
    return buffer.toString();
  }

  /// `true` khi [query] rỗng hoặc nằm trong một trong các [values].
  static bool matches(String query, Iterable<String?> values) {
    final q = fold(query.trim());
    if (q.isEmpty) return true;
    return values.any((value) => value != null && fold(value).contains(q));
  }
}

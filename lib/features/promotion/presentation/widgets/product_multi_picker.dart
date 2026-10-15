import 'package:flutter/material.dart';

import '../../../../core/color/app_colors.dart';
import '../../../../core/component/component.dart';
import '../../../../core/style/style.dart';
import '../../../../core/utils/formatters.dart';
import '../../domain/entities/promotion.dart';

/// Chọn nhiều sản phẩm của cửa hàng (tìm theo tên, chọn / bỏ chọn tất cả kết quả đang lọc).
class ProductMultiPicker extends StatefulWidget {
  const ProductMultiPicker({super.key, required this.products, required this.selected});

  final List<ProductOption> products;
  final Set<int> selected;

  /// Trả tập id đã chọn; `null` khi đóng mà không xác nhận.
  static Future<Set<int>?> show(
    BuildContext context, {
    required List<ProductOption> products,
    required Set<int> selected,
  }) =>
      AppDialogs.sheet<Set<int>>(
        context,
        title: 'Sản phẩm được áp dụng',
        builder: (_) => ProductMultiPicker(products: products, selected: selected),
      );

  @override
  State<ProductMultiPicker> createState() => _ProductMultiPickerState();
}

class _ProductMultiPickerState extends State<ProductMultiPicker> {
  late final Set<int> _selected = {...widget.selected};
  String _query = '';

  /// So khớp không phân biệt hoa thường và dấu ("giay" tìm được "Giày").
  static String _fold(String value) {
    const from = 'àáạảãâầấậẩẫăằắặẳẵèéẹẻẽêềếệểễìíịỉĩòóọỏõôồốộổỗơờớợởỡùúụủũưừứựửữỳýỵỷỹđ';
    const to = 'aaaaaaaaaaaaaaaaaeeeeeeeeeeeiiiiiooooooooooooooooouuuuuuuuuuuyyyyyd';
    final lower = value.toLowerCase();
    final buffer = StringBuffer();
    for (final rune in lower.runes) {
      final char = String.fromCharCode(rune);
      final index = from.indexOf(char);
      buffer.write(index < 0 ? char : to[index]);
    }
    return buffer.toString();
  }

  List<ProductOption> get _visible {
    final q = _fold(_query.trim());
    if (q.isEmpty) return widget.products;
    return widget.products.where((p) => _fold(p.name).contains(q)).toList();
  }

  @override
  Widget build(BuildContext context) {
    final visible = _visible;
    final allVisibleSelected = visible.isNotEmpty && visible.every((p) => _selected.contains(p.id));
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppTextField(
          label: 'Tìm sản phẩm',
          prefixIcon: Icons.search_rounded,
          onChanged: (value) => setState(() => _query = value),
        ),
        Row(
          children: [
            Expanded(child: Text('Đã chọn ${_selected.length}', style: AppTextStyles.caption)),
            AppButton.text(
              label: allVisibleSelected ? 'Bỏ chọn tất cả' : 'Chọn tất cả',
              onPressed: visible.isEmpty
                  ? null
                  : () => setState(() {
                        final ids = visible.map((p) => p.id);
                        allVisibleSelected ? _selected.removeAll(ids) : _selected.addAll(ids);
                      }),
            ),
          ],
        ),
        if (widget.products.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
            child: Text('Cửa hàng chưa có sản phẩm nào', style: AppTextStyles.bodySmall, textAlign: TextAlign.center),
          )
        else if (visible.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
            child: Text('Không tìm thấy sản phẩm', style: AppTextStyles.bodySmall, textAlign: TextAlign.center),
          )
        else
          for (final p in visible)
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              value: _selected.contains(p.id),
              onChanged: (checked) => setState(() => checked == true ? _selected.add(p.id) : _selected.remove(p.id)),
              secondary: NetworkThumb(path: p.imageUrl, size: 40),
              title: Text(p.name, maxLines: 1, overflow: TextOverflow.ellipsis),
              subtitle: Text(
                [if (p.price != null) Fmt.money(p.price), if (!p.visible) 'Đang ẩn'].join(' · '),
                style: AppTextStyles.caption.colored(p.visible ? AppColors.inkSecondary : AppColors.warning),
              ),
            ),
        const Gap(AppSpacing.sm),
        AppButton(
          label: 'Xong',
          icon: Icons.check_rounded,
          expand: true,
          onPressed: () => Navigator.of(context).pop(_selected),
        ),
      ],
    );
  }
}

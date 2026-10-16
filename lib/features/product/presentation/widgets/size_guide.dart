import 'package:flutter/material.dart';

import '../../../../core/color/app_colors.dart';
import '../../../../core/component/component.dart';
import '../../../../core/style/style.dart';

/// Một hàng bảng quy đổi size giày (số liệu tham khảo, mỗi hãng có thể lệch nửa size).
class ShoeSize {
  const ShoeSize(this.eu, this.footCm, this.uk, this.usMen, this.usWomen);

  final int eu;

  /// Chiều dài bàn chân tối đa đi vừa size này (cm).
  final double footCm;
  final String uk;
  final String usMen;
  final String? usWomen;
}

/// Bảng quy đổi và gợi ý size giày theo chiều dài bàn chân.
abstract final class SizeGuide {
  static const table = [
    ShoeSize(35, 22.5, '2.5', '3.5', '5'),
    ShoeSize(36, 23.0, '3.5', '4.5', '6'),
    ShoeSize(37, 23.5, '4', '5', '6.5'),
    ShoeSize(38, 24.0, '5', '6', '7.5'),
    ShoeSize(39, 24.5, '6', '7', '8.5'),
    ShoeSize(40, 25.0, '6.5', '7.5', '9'),
    ShoeSize(41, 26.0, '7', '8', '9.5'),
    ShoeSize(42, 26.5, '8', '9', '10.5'),
    ShoeSize(43, 27.0, '9', '10', '11.5'),
    ShoeSize(44, 28.0, '9.5', '10.5', '12'),
    ShoeSize(45, 28.5, '10.5', '11.5', null),
    ShoeSize(46, 29.0, '11', '12', null),
  ];

  /// Size các phân loại trông như size giày (số 30–50) thì sản phẩm có bảng size.
  static bool appliesTo(Iterable<String?> sizes) => shoeSizes(sizes).isNotEmpty;

  static Set<int> shoeSizes(Iterable<String?> sizes) => {
        for (final raw in sizes)
          if (int.tryParse(raw?.trim() ?? '') case final n? when n >= 30 && n <= 50) n,
      };

  /// Size EU nhỏ nhất đi vừa bàn chân dài [footCm]; null khi ngoài bảng (quá nhỏ / quá lớn).
  static ShoeSize? suggest(double footCm) {
    if (footCm < 18 || footCm > table.last.footCm) return null;
    for (final size in table) {
      if (footCm <= size.footCm) return size;
    }
    return null;
  }

  static Future<void> show(BuildContext context, {Iterable<String?> available = const []}) => AppDialogs.sheet<void>(
        context,
        title: 'Hướng dẫn chọn size',
        builder: (_) => SizeGuideSheet(available: shoeSizes(available)),
      );
}

/// Ô nhập chiều dài bàn chân + bảng quy đổi; size cửa hàng đang có được tô đậm.
class SizeGuideSheet extends StatefulWidget {
  const SizeGuideSheet({super.key, this.available = const {}});

  final Set<int> available;

  @override
  State<SizeGuideSheet> createState() => _SizeGuideSheetState();
}

class _SizeGuideSheetState extends State<SizeGuideSheet> {
  final _foot = TextEditingController();

  @override
  void dispose() {
    _foot.dispose();
    super.dispose();
  }

  String _suggestion(String raw) {
    final cm = double.tryParse(raw.trim().replaceAll(',', '.'));
    if (cm == null) return 'Đo từ gót đến đầu ngón chân dài nhất, nhập số cm (ví dụ 25,5).';
    final size = SizeGuide.suggest(cm);
    if (size == null) return 'Chiều dài này nằm ngoài bảng size tham khảo.';
    final stock = widget.available.isEmpty
        ? ''
        : widget.available.contains(size.eu)
            ? ' — sản phẩm này có size ${size.eu}.'
            : ' — sản phẩm này chưa có size ${size.eu}.';
    return 'Gợi ý: size ${size.eu} (UK ${size.uk}, US nam ${size.usMen})$stock';
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppTextField(
          label: 'Chiều dài bàn chân (cm)',
          controller: _foot,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
        ),
        const Gap(AppSpacing.xs),
        ValueListenableBuilder<TextEditingValue>(
          valueListenable: _foot,
          builder: (context, value, _) => Text(_suggestion(value.text), style: AppTextStyles.bodyMedium),
        ),
        const Gap(AppSpacing.sm),
        ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.42),
          child: SingleChildScrollView(
            child: Table(
              border: TableBorder.symmetric(inside: const BorderSide(color: AppColors.lineSoft)),
              children: [
                _row(const ['EU', 'Chân (cm)', 'UK', 'US nam', 'US nữ'], header: true),
                for (final s in SizeGuide.table)
                  _row(
                    ['${s.eu}', s.footCm.toStringAsFixed(1).replaceAll('.', ','), s.uk, s.usMen, s.usWomen ?? '—'],
                    highlight: widget.available.contains(s.eu),
                  ),
              ],
            ),
          ),
        ),
        const Gap(AppSpacing.xs),
        Text(
          'Số liệu tham khảo, mỗi hãng có thể lệch nửa size. Size in đậm là size sản phẩm đang bán. '
          'Chân bè hoặc mu bàn chân cao nên chọn lớn hơn một size.',
          style: AppTextStyles.caption,
        ),
      ],
    );
  }

  TableRow _row(List<String> cells, {bool header = false, bool highlight = false}) => TableRow(
        decoration: BoxDecoration(color: header ? AppColors.surfaceSunk : (highlight ? AppColors.primarySoft : null)),
        children: [
          for (final cell in cells)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
              child: Text(
                cell,
                textAlign: TextAlign.center,
                style: header || highlight ? AppTextStyles.bodyStrong : AppTextStyles.body,
              ),
            ),
        ],
      );
}

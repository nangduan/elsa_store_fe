import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/component/component.dart';
import '../../../../core/style/style.dart';
import '../../../home/data/models/category_response.dart';
import '../../domain/search.dart';

/// Bộ lọc: danh mục và khoảng giá. Trả truy vấn đã đổi, `null` khi đóng mà không áp dụng.
class SearchFilterSheet extends StatefulWidget {
  const SearchFilterSheet({super.key, required this.query, required this.categories});

  final SearchQuery query;
  final List<CategoryResponse> categories;

  static Future<SearchQuery?> show(
    BuildContext context, {
    required SearchQuery query,
    required List<CategoryResponse> categories,
  }) =>
      AppDialogs.sheet<SearchQuery>(
        context,
        title: 'Bộ lọc',
        builder: (_) => SearchFilterSheet(query: query, categories: categories),
      );

  @override
  State<SearchFilterSheet> createState() => _SearchFilterSheetState();
}

class _SearchFilterSheetState extends State<SearchFilterSheet> {
  late int? _categoryId = widget.query.categoryId;
  late final _min = TextEditingController(text: widget.query.minPrice?.round().toString() ?? '');
  late final _max = TextEditingController(text: widget.query.maxPrice?.round().toString() ?? '');
  String? _error;

  @override
  void dispose() {
    _min.dispose();
    _max.dispose();
    super.dispose();
  }

  void _apply() {
    final min = double.tryParse(_min.text.trim());
    final max = double.tryParse(_max.text.trim());
    if (min != null && max != null && max < min) {
      setState(() => _error = 'Giá đến phải lớn hơn giá từ');
      return;
    }
    final category = widget.categories.where((c) => c.id == _categoryId).firstOrNull;
    Navigator.of(context).pop(widget.query.copyWith(
      categoryId: () => _categoryId,
      categoryName: () => category?.name,
      minPrice: () => min,
      maxPrice: () => max,
    ));
  }

  void _reset() => Navigator.of(context).pop(widget.query.copyWith(
        categoryId: () => null,
        categoryName: () => null,
        minPrice: () => null,
        maxPrice: () => null,
      ));

  @override
  Widget build(BuildContext context) {
    final digits = [FilteringTextInputFormatter.digitsOnly];
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Danh mục', style: AppTextStyles.subtitle),
        const Gap(AppSpacing.xs),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xxs,
          children: [
            ChoiceChip(
              label: const Text('Tất cả'),
              selected: _categoryId == null,
              onSelected: (_) => setState(() => _categoryId = null),
            ),
            for (final c in widget.categories)
              ChoiceChip(
                label: Text(c.name ?? '-'),
                selected: _categoryId == c.id,
                onSelected: (_) => setState(() => _categoryId = c.id),
              ),
          ],
        ),
        const Gap(AppSpacing.md),
        Text('Khoảng giá (đ)', style: AppTextStyles.subtitle),
        const Gap(AppSpacing.xs),
        Row(
          children: [
            Expanded(
              child: AppTextField(label: 'Từ', controller: _min, keyboardType: TextInputType.number, inputFormatters: digits),
            ),
            const Gap(AppSpacing.sm),
            Expanded(
              child: AppTextField(label: 'Đến', controller: _max, keyboardType: TextInputType.number, inputFormatters: digits),
            ),
          ],
        ),
        if (_error != null) ...[
          const Gap(AppSpacing.xxs),
          Text(_error!, style: AppTextStyles.caption.copyWith(color: Theme.of(context).colorScheme.error)),
        ],
        const Gap(AppSpacing.md),
        Row(
          children: [
            Expanded(child: AppButton.secondary(label: 'Bỏ lọc', onPressed: _reset)),
            const Gap(AppSpacing.sm),
            Expanded(flex: 2, child: AppButton(label: 'Áp dụng', icon: Icons.check_rounded, onPressed: _apply)),
          ],
        ),
      ],
    );
  }
}

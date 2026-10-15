import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../core/color/app_colors.dart';
import '../../../../core/component/component.dart';
import '../../../../core/di/injector.dart';
import '../../../../core/network/app_exception.dart';
import '../../../../core/style/style.dart';
import '../../../../core/utils/formatters.dart';
import '../../domain/entities/inventory.dart';
import '../../domain/usecases/inventory_usecases.dart';

/// Chọn một biến thể của cửa hàng để thêm vào phiếu nhập (tìm theo tên, SKU, màu, size).
class VariantPickerSheet extends StatefulWidget {
  const VariantPickerSheet({super.key, this.selected = const {}});

  /// Biến thể đã có trong phiếu (đánh dấu để biết chọn lại sẽ tăng số lượng).
  final Set<int> selected;

  static Future<StockItem?> show(BuildContext context, {Set<int> selected = const {}}) =>
      AppDialogs.sheet<StockItem>(
        context,
        title: 'Chọn sản phẩm nhập',
        builder: (_) => VariantPickerSheet(selected: selected),
      );

  @override
  State<VariantPickerSheet> createState() => _VariantPickerSheetState();
}

class _VariantPickerSheetState extends State<VariantPickerSheet> {
  final _search = TextEditingController();
  Timer? _debounce;
  List<StockItem> _items = const [];
  bool _loading = true;
  String? _error;
  int _request = 0;

  @override
  void initState() {
    super.initState();
    _load('');
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  Future<void> _load(String keyword) async {
    final request = ++_request;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final page = await getIt<GetStock>()(keyword: keyword, size: 30);
      if (!mounted || request != _request) return;
      setState(() {
        _items = page.items;
        _loading = false;
      });
    } catch (error) {
      if (!mounted || request != _request) return;
      setState(() {
        _error = AppException.from(error).message;
        _loading = false;
      });
    }
  }

  void _onChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () => _load(value));
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppTextField(
          label: 'Tìm sản phẩm',
          controller: _search,
          prefixIcon: Icons.search_rounded,
          autofocus: true,
          onChanged: _onChanged,
        ),
        const Gap(AppSpacing.sm),
        if (_loading)
          const SizedBox(height: 160, child: AppLoadingView())
        else if (_error != null)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
            child: Text(_error!, style: AppTextStyles.bodySmall.colored(AppColors.danger), textAlign: TextAlign.center),
          )
        else if (_items.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
            child: Text('Không tìm thấy sản phẩm', style: AppTextStyles.bodySmall, textAlign: TextAlign.center),
          )
        else
          for (final item in _items)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: NetworkThumb(path: item.imageUrl, size: 44),
              title: Text(item.productName, maxLines: 1, overflow: TextOverflow.ellipsis),
              subtitle: Text(
                [
                  if (item.options.isNotEmpty) item.options,
                  item.tracked ? 'Tồn ${Fmt.number(item.quantity)}' : 'Chưa theo dõi kho',
                  if (item.costPrice != null) 'Giá vốn ${Fmt.money(item.costPrice)}',
                ].join(' · '),
              ),
              trailing: Icon(
                widget.selected.contains(item.variantId) ? Icons.check_circle_rounded : Icons.add_circle_outline_rounded,
                color: AppColors.primary,
              ),
              onTap: () => Navigator.of(context).pop(item),
            ),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/color/status_colors.dart';
import '../../../../core/component/component.dart';
import '../../../../core/style/style.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/utils/validators.dart';
import '../../domain/entities/inventory.dart';

/// Giá trị người dùng nhập ở sheet kiểm kê; trường `null` = giữ nguyên.
class StockAdjustValues {
  const StockAdjustValues({this.quantity, this.minQuantity, this.costPrice, this.note});

  final int? quantity;
  final int? minQuantity;
  final double? costPrice;
  final String? note;

  bool get isEmpty => quantity == null && minQuantity == null && costPrice == null;

  /// Chỉ giữ những gì thật sự đổi so với [item] (BE giữ nguyên trường để trống).
  static StockAdjustValues diff(
    StockItem item, {
    required String quantity,
    required String minQuantity,
    required String costPrice,
    required String note,
  }) {
    final q = int.tryParse(quantity.trim());
    final m = int.tryParse(minQuantity.trim());
    final c = int.tryParse(costPrice.trim())?.toDouble();
    final startTracking = !item.tracked && q != null;
    return StockAdjustValues(
      quantity: q != null && (startTracking || q != item.quantity) ? q : null,
      minQuantity: m != null && m != (item.minQuantity ?? 0) ? m : null,
      costPrice: c != null && c != item.costPrice ? c : null,
      note: note.trim().isEmpty ? null : note.trim(),
    );
  }
}

/// Kiểm kê một biến thể: số lượng đếm thực tế, mức cảnh báo sắp hết và giá vốn.
class StockAdjustSheet extends StatefulWidget {
  const StockAdjustSheet({super.key, required this.item});

  final StockItem item;

  @override
  State<StockAdjustSheet> createState() => _StockAdjustSheetState();
}

class _StockAdjustSheetState extends State<StockAdjustSheet> {
  final _form = GlobalKey<FormState>();
  late final _quantity = TextEditingController(text: widget.item.tracked ? '${widget.item.quantity ?? 0}' : '');
  late final _min = TextEditingController(text: '${widget.item.minQuantity ?? 0}');
  late final _cost = TextEditingController(
    text: widget.item.costPrice == null ? '' : widget.item.costPrice!.round().toString(),
  );
  final _note = TextEditingController();

  @override
  void dispose() {
    _quantity.dispose();
    _min.dispose();
    _cost.dispose();
    _note.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_form.currentState!.validate()) return;
    final values = StockAdjustValues.diff(
      widget.item,
      quantity: _quantity.text,
      minQuantity: _min.text,
      costPrice: _cost.text,
      note: _note.text,
    );
    if (values.isEmpty) {
      Navigator.of(context).pop();
      return;
    }
    Navigator.of(context).pop(values);
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final digits = [FilteringTextInputFormatter.digitsOnly];
    return Form(
      key: _form,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            [item.productName, if (item.options.isNotEmpty) item.options].join(' · '),
            style: AppTextStyles.bodyStrong,
          ),
          if (item.tracked)
            Text('Tồn trên hệ thống: ${Fmt.number(item.quantity)}', style: AppTextStyles.caption)
          else ...[
            const Gap(AppSpacing.xs),
            const NoticeBanner(
              text: 'Biến thể này chưa theo dõi kho nên đang bán không giới hạn. Nhập số lượng hiện có để bắt đầu '
                  'theo dõi — khi hết hàng khách sẽ không đặt được nữa.',
              tone: StatusTone.info,
            ),
          ],
          const Gap(AppSpacing.md),
          AppTextField(
            label: 'Số lượng thực tế',
            controller: _quantity,
            keyboardType: TextInputType.number,
            inputFormatters: digits,
            prefixIcon: Icons.inventory_2_outlined,
            autofocus: true,
            validator: (v) => Validators.wholeNumber(v, 'Số lượng', optional: true),
          ),
          const Gap(AppSpacing.sm),
          AppTextField(
            label: 'Báo sắp hết khi còn từ',
            controller: _min,
            keyboardType: TextInputType.number,
            inputFormatters: digits,
            prefixIcon: Icons.notifications_active_outlined,
            validator: (v) => Validators.wholeNumber(v, 'Mức cảnh báo', optional: true),
          ),
          const Gap(AppSpacing.sm),
          AppTextField(
            label: 'Giá vốn một sản phẩm (đ)',
            hint: 'Giá nhập bình quân',
            controller: _cost,
            keyboardType: TextInputType.number,
            inputFormatters: digits,
            prefixIcon: Icons.payments_outlined,
            validator: (v) => Validators.money(v, 'Giá vốn', optional: true),
          ),
          const Gap(AppSpacing.sm),
          AppTextField(
            label: 'Lý do (ghi vào thẻ kho)',
            hint: 'Ví dụ: kiểm kê cuối tháng, hàng lỗi…',
            controller: _note,
            maxLength: 255,
            prefixIcon: Icons.edit_note_rounded,
          ),
          const Gap(AppSpacing.md),
          AppButton(label: 'Lưu', icon: Icons.check_rounded, expand: true, onPressed: _submit),
        ],
      ),
    );
  }
}

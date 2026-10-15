import 'package:flutter/material.dart';

import '../../../../core/color/app_colors.dart';
import '../../../../core/component/component.dart';
import '../../../../core/style/style.dart';

/// Chọn hoặc nhập lý do huỷ đơn — sheet này cũng là bước xác nhận huỷ. Trả lý do đã cắt khoảng trắng, `null` khi đóng.
class CancelReasonSheet extends StatefulWidget {
  const CancelReasonSheet({super.key, required this.reasons, required this.message});

  /// Lý do gợi ý; luôn có thêm "Lý do khác" để tự nhập.
  final List<String> reasons;

  /// Hậu quả của việc huỷ (ai được báo, hàng về kho…).
  final String message;

  static const customerReasons = [
    'Đổi ý, không muốn mua nữa',
    'Đặt nhầm sản phẩm hoặc kích cỡ',
    'Muốn đổi địa chỉ hoặc số điện thoại nhận hàng',
    'Tìm được nơi bán rẻ hơn',
  ];

  static const storeReasons = [
    'Sản phẩm đã hết hàng',
    'Khách yêu cầu huỷ',
    'Không liên lạc được với khách',
    'Giao hàng không thành công',
  ];

  static const maxLength = 255;

  static Future<String?> show(BuildContext context, {required bool customer}) => AppDialogs.sheet<String>(
        context,
        title: 'Huỷ đơn hàng',
        builder: (_) => CancelReasonSheet(
          reasons: customer ? customerReasons : storeReasons,
          message: customer
              ? 'Cửa hàng sẽ không xử lý đơn này nữa. Cho cửa hàng biết lý do nhé:'
              : 'Khách sẽ nhận được thông báo kèm lý do, hàng trong đơn được trả về kho.',
        ),
      );

  @override
  State<CancelReasonSheet> createState() => _CancelReasonSheetState();
}

class _CancelReasonSheetState extends State<CancelReasonSheet> {
  String? _selected;
  bool _other = false;
  final _custom = TextEditingController();

  @override
  void dispose() {
    _custom.dispose();
    super.dispose();
  }

  String? get _reason {
    if (_other) {
      final text = _custom.text.trim();
      return text.isEmpty ? null : text;
    }
    return _selected;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(widget.message, style: AppTextStyles.bodySmall),
        const Gap(AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: [
            for (final reason in widget.reasons)
              ChoiceChip(
                label: Text(reason),
                selected: !_other && _selected == reason,
                onSelected: (_) => setState(() {
                  _other = false;
                  _selected = reason;
                }),
              ),
            ChoiceChip(
              label: const Text('Lý do khác'),
              selected: _other,
              onSelected: (_) => setState(() => _other = true),
            ),
          ],
        ),
        if (_other) ...[
          const Gap(AppSpacing.sm),
          AppTextField(
            label: 'Lý do',
            hint: 'Nhập lý do huỷ đơn',
            controller: _custom,
            maxLines: 3,
            maxLength: CancelReasonSheet.maxLength,
            onChanged: (_) => setState(() {}),
          ),
        ],
        const Gap(AppSpacing.md),
        AppButton(
          label: 'Xác nhận huỷ đơn',
          icon: Icons.cancel_outlined,
          variant: AppButtonVariant.danger,
          expand: true,
          onPressed: _reason == null ? null : () => Navigator.of(context).pop(_reason),
        ),
        const Gap(AppSpacing.xxs),
        Text(
          'Đơn đã huỷ không khôi phục được.',
          style: AppTextStyles.caption.colored(AppColors.inkTertiary),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

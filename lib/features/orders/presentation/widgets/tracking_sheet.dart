import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/color/app_colors.dart';
import '../../../../core/component/component.dart';
import '../../../../core/style/style.dart';

/// Đơn vị vận chuyển + mã vận đơn cửa hàng nhập khi giao (cả hai đều có thể trống).
class TrackingInput {
  const TrackingInput({this.carrier, this.code});

  final String? carrier;
  final String? code;
}

/// Nhập đơn vị vận chuyển và mã vận đơn. Khi giao đơn ([shipping]) sheet này cũng là bước xác nhận "bắt đầu giao";
/// khi sửa thì lưu lại mã. Trả `null` khi đóng.
class TrackingSheet extends StatefulWidget {
  const TrackingSheet({super.key, required this.shipping, this.carrier, this.code});

  final bool shipping;
  final String? carrier;
  final String? code;

  static const carriers = [
    'Giao Hàng Nhanh',
    'Giao Hàng Tiết Kiệm',
    'Viettel Post',
    'J&T Express',
    'SPX Express',
    'VNPost',
    'Ninja Van',
    'Cửa hàng tự giao',
  ];

  static const maxLength = 50;

  /// Giống BE: chữ không dấu, số và - _ . / (BE tự viết hoa).
  static final codePattern = RegExp(r'^[A-Za-z0-9._/-]+$');

  static Future<TrackingInput?> show(BuildContext context, {required bool shipping, String? carrier, String? code}) =>
      AppDialogs.sheet<TrackingInput>(
        context,
        title: shipping ? 'Giao cho đơn vị vận chuyển' : 'Sửa mã vận đơn',
        builder: (_) => TrackingSheet(shipping: shipping, carrier: carrier, code: code),
      );

  @override
  State<TrackingSheet> createState() => _TrackingSheetState();
}

class _TrackingSheetState extends State<TrackingSheet> {
  late String? _carrier = TrackingSheet.carriers.contains(widget.carrier) ? widget.carrier : null;
  late bool _other = widget.carrier != null && !TrackingSheet.carriers.contains(widget.carrier);
  late final _otherCarrier = TextEditingController(text: _other ? widget.carrier : '');
  late final _code = TextEditingController(text: widget.code ?? '');

  @override
  void dispose() {
    _otherCarrier.dispose();
    _code.dispose();
    super.dispose();
  }

  String? get _carrierValue {
    final value = _other ? _otherCarrier.text.trim() : _carrier;
    return (value ?? '').isEmpty ? null : value;
  }

  String? get _codeError {
    final code = _code.text.trim();
    if (code.isEmpty || TrackingSheet.codePattern.hasMatch(code)) return null;
    return 'Chỉ gồm chữ không dấu, số và - _ . /';
  }

  void _submit() {
    final code = _code.text.trim();
    Navigator.of(context).pop(TrackingInput(carrier: _carrierValue, code: code.isEmpty ? null : code.toUpperCase()));
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          widget.shipping
              ? 'Khách sẽ được báo đơn đang trên đường giao, kèm đơn vị và mã vận đơn nếu bạn nhập.'
              : 'Khách sẽ nhận thông báo khi có mã vận đơn mới.',
          style: AppTextStyles.bodySmall,
        ),
        const Gap(AppSpacing.sm),
        Text('Đơn vị vận chuyển', style: AppTextStyles.bodyMedium),
        const Gap(AppSpacing.xs),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: [
            for (final carrier in TrackingSheet.carriers)
              ChoiceChip(
                label: Text(carrier),
                selected: !_other && _carrier == carrier,
                onSelected: (on) => setState(() {
                  _other = false;
                  _carrier = on ? carrier : null;
                }),
              ),
            ChoiceChip(
              label: const Text('Khác'),
              selected: _other,
              onSelected: (on) => setState(() => _other = on),
            ),
          ],
        ),
        if (_other) ...[
          const Gap(AppSpacing.sm),
          AppTextField(
            label: 'Tên đơn vị vận chuyển',
            controller: _otherCarrier,
            maxLength: TrackingSheet.maxLength,
            onChanged: (_) => setState(() {}),
          ),
        ],
        const Gap(AppSpacing.sm),
        AppTextField(
          label: 'Mã vận đơn (không bắt buộc)',
          hint: 'VD: GHN123456789',
          controller: _code,
          maxLength: TrackingSheet.maxLength,
          inputFormatters: [FilteringTextInputFormatter.deny(RegExp(r'\s'))],
          onChanged: (_) => setState(() {}),
        ),
        if (_codeError != null) Text(_codeError!, style: AppTextStyles.caption.colored(AppColors.danger)),
        const Gap(AppSpacing.md),
        AppButton(
          label: widget.shipping ? 'Bắt đầu giao' : 'Lưu mã vận đơn',
          icon: widget.shipping ? Icons.local_shipping_outlined : Icons.save_outlined,
          expand: true,
          onPressed: _codeError == null ? _submit : null,
        ),
        if (widget.shipping) ...[
          const Gap(AppSpacing.xxs),
          Text(
            'Chưa có mã thì cứ giao, nhập sau ở chi tiết đơn.',
            style: AppTextStyles.caption.colored(AppColors.inkTertiary),
            textAlign: TextAlign.center,
          ),
        ],
      ],
    );
  }
}

/// Khối "Vận chuyển" ở chi tiết đơn: đơn vị, mã vận đơn (chạm để sao chép), nút sửa cho cửa hàng khi đang giao.
class TrackingCard extends StatelessWidget {
  const TrackingCard({super.key, this.carrier, this.code, this.onEdit});

  final String? carrier;
  final String? code;
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    final hasCode = (code ?? '').isNotEmpty;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.local_shipping_outlined, size: 20),
              const Gap(AppSpacing.xs),
              Expanded(child: Text('Vận chuyển', style: AppTextStyles.subtitle)),
              if (onEdit != null)
                TextButton.icon(
                  onPressed: onEdit,
                  icon: const Icon(Icons.edit_outlined, size: 18),
                  label: Text(hasCode || (carrier ?? '').isNotEmpty ? 'Sửa' : 'Nhập mã'),
                ),
            ],
          ),
          if ((carrier ?? '').isNotEmpty) InfoRow(label: 'Đơn vị', value: carrier, icon: Icons.business_outlined),
          if (hasCode)
            Row(
              children: [
                Expanded(child: InfoRow(label: 'Mã vận đơn', value: code, icon: Icons.qr_code_2_rounded)),
                IconButton(
                  tooltip: 'Sao chép mã vận đơn',
                  icon: const Icon(Icons.copy_rounded, size: 18),
                  onPressed: () async {
                    await Clipboard.setData(ClipboardData(text: code!));
                    if (context.mounted) AppToast.success(context, 'Đã sao chép mã vận đơn');
                  },
                ),
              ],
            ),
          if (!hasCode && (carrier ?? '').isEmpty)
            Text('Cửa hàng chưa nhập mã vận đơn.', style: AppTextStyles.bodySmall),
        ],
      ),
    );
  }
}

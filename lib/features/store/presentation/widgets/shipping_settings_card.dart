import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/color/app_colors.dart';
import '../../../../core/component/component.dart';
import '../../../../core/di/injector.dart';
import '../../../../core/network/app_exception.dart';
import '../../../../core/style/style.dart';
import '../../../../core/text/text.dart';
import '../../domain/entities/store.dart';
import '../../domain/usecases/store_usecases.dart';

/// Phí giao hàng của cửa hàng: chủ / quản lý sửa, nhân viên chỉ xem. [onSaved] nhận cửa hàng mới sau khi lưu.
class ShippingSettingsCard extends StatefulWidget {
  const ShippingSettingsCard({super.key, required this.store, required this.canEdit, required this.onSaved});

  final Store store;
  final bool canEdit;
  final Future<void> Function(Store store) onSaved;

  @override
  State<ShippingSettingsCard> createState() => _ShippingSettingsCardState();
}

class _ShippingSettingsCardState extends State<ShippingSettingsCard> {
  late bool _charge = widget.store.chargesShipping;
  late final _fee = TextEditingController(text: _digits(widget.store.chargesShipping ? widget.store.shippingFee : null));
  late final _threshold = TextEditingController(text: _digits(widget.store.freeShippingThreshold));
  bool _saving = false;

  static String _digits(double? value) => value == null ? '' : value.round().toString();

  @override
  void dispose() {
    _fee.dispose();
    _threshold.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final fee = double.tryParse(_fee.text) ?? 0;
    final threshold = double.tryParse(_threshold.text);
    if (_charge && fee <= 0) {
      AppToast.error(context, 'Nhập phí giao hàng, hoặc tắt "Tính phí giao hàng" để giao miễn phí');
      return;
    }
    setState(() => _saving = true);
    try {
      final store = await getIt<UpdateShippingSettings>()(
        shippingFee: _charge ? fee : 0,
        freeShippingThreshold: _charge ? threshold : null,
      );
      await widget.onSaved(store);
      if (mounted) AppToast.success(context, 'Đã lưu phí giao hàng');
    } catch (error) {
      if (mounted) AppToast.error(context, AppException.from(error).message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    final digits = [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(10)];
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(CheckoutStrings.shippingFee, style: AppTextStyles.subtitle),
          const Gap(AppSpacing.xxs),
          Text(
            CheckoutStrings.shippingPolicy(store.shippingFee, store.freeShippingThreshold),
            style: AppTextStyles.bodySmall.colored(AppColors.inkSecondary),
          ),
          if (widget.canEdit) ...[
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Tính phí giao hàng'),
              subtitle: const Text('Tắt = giao miễn phí mọi đơn. Đơn bán tại quầy không tính phí.'),
              value: _charge,
              onChanged: (value) => setState(() => _charge = value),
            ),
            if (_charge) ...[
              AppTextField(
                label: 'Phí giao mỗi đơn (đ)',
                hint: 'Ví dụ: 30000',
                controller: _fee,
                keyboardType: TextInputType.number,
                inputFormatters: digits,
                prefixIcon: Icons.local_shipping_outlined,
                onChanged: (_) => setState(() {}),
              ),
              const Gap(AppSpacing.sm),
              AppTextField(
                label: 'Miễn phí giao cho đơn từ (đ)',
                hint: 'Để trống nếu không có',
                controller: _threshold,
                keyboardType: TextInputType.number,
                inputFormatters: digits,
                prefixIcon: Icons.card_giftcard_outlined,
                onChanged: (_) => setState(() {}),
              ),
              if ((double.tryParse(_fee.text) ?? 0) > 0) ...[
                const Gap(AppSpacing.xxs),
                Text(
                  'Khách sẽ thấy: ${CheckoutStrings.shippingPolicy(double.parse(_fee.text), double.tryParse(_threshold.text))}',
                  style: AppTextStyles.caption,
                ),
              ],
            ],
            const Gap(AppSpacing.sm),
            AppButton.secondary(
              label: 'Lưu phí giao hàng',
              icon: Icons.save_outlined,
              loading: _saving,
              expand: true,
              onPressed: _save,
            ),
          ] else ...[
            const Gap(AppSpacing.xxs),
            Text('Chủ hoặc quản lý cửa hàng đổi được phí giao.', style: AppTextStyles.caption),
          ],
        ],
      ),
    );
  }
}

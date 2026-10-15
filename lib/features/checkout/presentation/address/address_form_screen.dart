import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

import '../../../../core/bloc/load_state.dart';
import '../../../../core/component/component.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/di/injector.dart';
import '../../../../core/style/style.dart';
import '../../../../core/text/text.dart';
import '../../domain/entities/checkout.dart';
import '../../domain/usecases/checkout_usecases.dart';

/// Thêm / sửa một địa chỉ giao hàng. Trả về địa chỉ đã lưu.
@RoutePage()
class AddressFormScreen extends StatefulWidget {
  const AddressFormScreen({super.key, this.initial});

  final ShippingAddress? initial;

  @override
  State<AddressFormScreen> createState() => _AddressFormScreenState();
}

class _AddressFormScreenState extends State<AddressFormScreen> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.initial?.fullName);
  late final _phone = TextEditingController(text: widget.initial?.phone);
  late final _district = TextEditingController(text: widget.initial?.district);
  late final _ward = TextEditingController(text: widget.initial?.ward);
  late final _detail = TextEditingController(text: widget.initial?.detail);
  late final _provinceField = TextEditingController(text: widget.initial?.province);
  late String? _province = widget.initial?.province;
  late bool _isDefault = widget.initial?.isDefault ?? false;

  static final _phonePattern = RegExp(r'^[0-9+ .()-]{8,20}$');

  @override
  void dispose() {
    for (final c in [_name, _phone, _district, _ward, _detail, _provinceField]) {
      c.dispose();
    }
    super.dispose();
  }

  String? _required(String? value) =>
      value == null || value.trim().isEmpty ? CheckoutStrings.required : null;

  Future<void> _pickProvince() async {
    final picked = await AppDialogs.choose<String>(
      context,
      title: CheckoutStrings.province,
      choices: [for (final p in AppConstants.provinces) AppChoice(value: p, label: p)],
    );
    if (picked != null && mounted) {
      setState(() => _province = picked);
      _provinceField.text = picked;
    }
  }

  Future<void> _save() async {
    if (!(_form.currentState?.validate() ?? false)) return;
    String? text(TextEditingController c) => c.text.trim().isEmpty ? null : c.text.trim();
    final address = ShippingAddress(
      id: widget.initial?.id,
      fullName: _name.text.trim(),
      phone: _phone.text.trim(),
      province: _province,
      district: text(_district),
      ward: text(_ward),
      detail: _detail.text.trim(),
      isDefault: _isDefault,
    );
    final result = await AppAction.run(
      context,
      () => runAction(() => getIt<SaveAddress>()(address)),
      successMessage: CheckoutStrings.addressSaved,
    );
    if (result.isSuccess && mounted) await context.router.maybePop(result.value);
  }

  @override
  Widget build(BuildContext context) {
    return AppPage(
      title: widget.initial == null ? CheckoutStrings.newAddress : CheckoutStrings.editAddress,
      body: Form(
        key: _form,
        child: ListView(
          padding: AppSpacing.page,
          children: [
            AppTextField(
              label: CheckoutStrings.receiverName,
              controller: _name,
              textInputAction: TextInputAction.next,
              prefixIcon: Icons.person_outline_rounded,
              validator: _required,
              maxLength: 100,
            ),
            const Gap(AppSpacing.sm),
            AppTextField(
              label: CheckoutStrings.receiverPhone,
              controller: _phone,
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.next,
              prefixIcon: Icons.phone_outlined,
              validator: (value) {
                if (value == null || value.trim().isEmpty) return CheckoutStrings.required;
                return _phonePattern.hasMatch(value.trim()) ? null : CheckoutStrings.invalidPhone;
              },
            ),
            const Gap(AppSpacing.sm),
            AppTextField(
              label: CheckoutStrings.province,
              controller: _provinceField,
              readOnly: true,
              onTap: _pickProvince,
              prefixIcon: Icons.map_outlined,
              suffix: const Icon(Icons.expand_more_rounded),
            ),
            const Gap(AppSpacing.sm),
            AppTextField(
              label: CheckoutStrings.district,
              controller: _district,
              textInputAction: TextInputAction.next,
              prefixIcon: Icons.location_city_outlined,
            ),
            const Gap(AppSpacing.sm),
            AppTextField(
              label: CheckoutStrings.ward,
              controller: _ward,
              textInputAction: TextInputAction.next,
              prefixIcon: Icons.holiday_village_outlined,
            ),
            const Gap(AppSpacing.sm),
            AppTextField(
              label: CheckoutStrings.detail,
              controller: _detail,
              textInputAction: TextInputAction.done,
              prefixIcon: Icons.home_outlined,
              validator: _required,
              maxLength: 255,
            ),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              value: _isDefault,
              onChanged: (value) => setState(() => _isDefault = value),
              title: const Text(CheckoutStrings.setDefault),
            ),
            const Gap(AppSpacing.md),
            AppButton(
              label: CheckoutStrings.saveAddress,
              icon: Icons.save_outlined,
              expand: true,
              onPressed: _save,
            ),
          ],
        ),
      ),
    );
  }
}

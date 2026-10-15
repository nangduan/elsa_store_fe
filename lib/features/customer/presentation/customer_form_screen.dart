import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

import '../../../core/component/component.dart';
import '../../../core/di/injector.dart';
import '../../../core/network/app_exception.dart';
import '../../../core/style/style.dart';
import '../../../core/text/text.dart';
import '../../../core/utils/validators.dart';
import '../domain/entities/customer.dart';
import '../domain/usecases/customer_usecases.dart';

/// Tạo hoặc sửa khách hàng. Trả `true` khi lưu xong (danh sách tải lại).
@RoutePage()
class CustomerFormScreen extends StatefulWidget {
  const CustomerFormScreen({super.key, this.customer});

  final Customer? customer;

  @override
  State<CustomerFormScreen> createState() => _CustomerFormScreenState();
}

class _CustomerFormScreenState extends State<CustomerFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.customer?.fullName);
  late final _phone = TextEditingController(text: widget.customer?.phone);
  late final _email = TextEditingController(text: widget.customer?.email);
  bool _saving = false;

  bool get _editing => widget.customer != null;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _email.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false) || _saving) return;
    setState(() => _saving = true);
    final input = CustomerInput(fullName: _name.text, phone: _phone.text, email: _email.text);
    try {
      if (_editing) {
        await getIt<UpdateCustomer>()(widget.customer!.id, input);
      } else {
        await getIt<CreateCustomer>()(input);
      }
      if (!mounted) return;
      AppToast.success(context, _editing ? 'Đã cập nhật khách hàng' : 'Đã thêm khách hàng');
      await context.router.maybePop(true);
    } catch (error) {
      if (mounted) AppToast.error(context, AppException.from(error).message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppPage(
      title: _editing ? 'Sửa khách hàng' : 'Thêm khách hàng',
      body: Form(
        key: _formKey,
        child: ListView(
          padding: AppSpacing.page,
          children: [
            if (widget.customer?.hasAccount ?? false) ...[
              Text(
                'Khách này có tài khoản Elsa Store; thông tin do khách tự quản lý trong hồ sơ của họ.',
                style: AppTextStyles.bodySmall,
              ),
              const Gap(AppSpacing.md),
            ],
            AppTextField(
              label: 'Họ tên',
              controller: _name,
              prefixIcon: Icons.person_outline_rounded,
              textInputAction: TextInputAction.next,
              validator: (v) => Validators.required(v, 'Họ tên'),
            ),
            const Gap(AppSpacing.sm),
            AppTextField(
              label: 'Số điện thoại',
              controller: _phone,
              keyboardType: TextInputType.phone,
              prefixIcon: Icons.phone_outlined,
              textInputAction: TextInputAction.next,
              validator: Validators.phone,
            ),
            const Gap(AppSpacing.sm),
            AppTextField(
              label: 'Email (không bắt buộc)',
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              prefixIcon: Icons.mail_outline_rounded,
              validator: (v) => Validators.email(v, optional: true),
            ),
            const Gap(AppSpacing.xl),
            AppButton(
              label: AppStrings.save,
              icon: Icons.save_outlined,
              loading: _saving,
              expand: true,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

import '../../../core/component/component.dart';
import '../../../core/di/injector.dart';
import '../../../core/enums/app_enums.dart';
import '../../../core/network/app_exception.dart';
import '../../../core/style/style.dart';
import '../../../core/utils/validators.dart';
import '../../auth/presentation/session/session_cubit.dart';
import '../domain/entities/member.dart';
import '../domain/usecases/member_usecases.dart';

/// Tạo tài khoản quản lý / nhân viên. Chủ chọn được cả hai vai trò, quản lý chỉ tạo nhân viên. Trả `true` khi tạo xong.
@RoutePage()
class MemberFormScreen extends StatefulWidget {
  const MemberFormScreen({super.key});

  @override
  State<MemberFormScreen> createState() => _MemberFormScreenState();
}

class _MemberFormScreenState extends State<MemberFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _username = TextEditingController();
  final _password = TextEditingController();
  final _fullName = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  late final bool _isOwner = getIt<SessionCubit>().session?.role == Role.storeOwner;
  late Role _role = Role.staff;
  bool _saving = false;

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    _fullName.dispose();
    _email.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false) || _saving) return;
    setState(() => _saving = true);
    try {
      await getIt<CreateMember>()(NewMember(
        username: _username.text,
        password: _password.text,
        fullName: _fullName.text,
        role: _role,
        email: _email.text,
        phone: _phone.text,
      ));
      if (!mounted) return;
      AppToast.success(context, 'Đã tạo tài khoản ${_role.label.toLowerCase()}');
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
      title: 'Thêm tài khoản',
      body: Form(
        key: _formKey,
        child: ListView(
          padding: AppSpacing.page,
          children: [
            if (_isOwner) ...[
              Text('Vai trò', style: AppTextStyles.captionStrong),
              const Gap(AppSpacing.xs),
              SegmentedButton<Role>(
                segments: const [
                  ButtonSegment(value: Role.staff, label: Text('Nhân viên'), icon: Icon(Icons.badge_outlined)),
                  ButtonSegment(
                    value: Role.storeManager,
                    label: Text('Quản lý'),
                    icon: Icon(Icons.admin_panel_settings_outlined),
                  ),
                ],
                selected: {_role},
                onSelectionChanged: (value) => setState(() => _role = value.first),
              ),
              const Gap(AppSpacing.xs),
              Text(
                _role == Role.storeManager
                    ? 'Quản lý có đủ quyền vận hành cửa hàng: báo cáo, nhà cung cấp, khuyến mãi, xoá dữ liệu và tạo nhân viên.'
                    : 'Nhân viên quản lý khách hàng, tạo đơn mới và thêm / sửa sản phẩm nhưng không được xoá.',
                style: AppTextStyles.bodySmall,
              ),
              const Gap(AppSpacing.md),
            ] else ...[
              Text(
                'Bạn tạo tài khoản nhân viên: quản lý khách hàng, tạo đơn mới và thêm / sửa sản phẩm nhưng không được xoá.',
                style: AppTextStyles.bodySmall,
              ),
              const Gap(AppSpacing.md),
            ],
            AppTextField(
              label: 'Họ tên',
              controller: _fullName,
              prefixIcon: Icons.person_outline_rounded,
              textInputAction: TextInputAction.next,
              validator: (v) => Validators.required(v, 'Họ tên'),
            ),
            const Gap(AppSpacing.sm),
            AppTextField(
              label: 'Tên đăng nhập',
              controller: _username,
              prefixIcon: Icons.account_circle_outlined,
              textInputAction: TextInputAction.next,
              validator: Validators.username,
            ),
            const Gap(AppSpacing.sm),
            AppTextField(
              label: 'Mật khẩu',
              controller: _password,
              obscure: true,
              prefixIcon: Icons.lock_outline_rounded,
              textInputAction: TextInputAction.next,
              validator: Validators.password,
            ),
            const Gap(AppSpacing.sm),
            AppTextField(
              label: 'Email (không bắt buộc)',
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              prefixIcon: Icons.mail_outline_rounded,
              textInputAction: TextInputAction.next,
              validator: (v) => Validators.email(v, optional: true),
            ),
            const Gap(AppSpacing.sm),
            AppTextField(
              label: 'Số điện thoại (không bắt buộc)',
              controller: _phone,
              keyboardType: TextInputType.phone,
              prefixIcon: Icons.phone_outlined,
              validator: (v) => Validators.phone(v, optional: true),
            ),
            const Gap(AppSpacing.xl),
            AppButton(
              label: 'Tạo tài khoản',
              icon: Icons.person_add_alt_1_rounded,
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

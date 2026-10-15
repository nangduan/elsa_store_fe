import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

import '../../../core/component/component.dart';
import '../../../core/di/injector.dart';
import '../../../core/enums/app_enums.dart';
import '../../../core/network/app_exception.dart';
import '../../../core/style/style.dart';
import '../../../core/text/text.dart';
import '../../../core/utils/validators.dart';
import '../../auth/presentation/session/session_cubit.dart';
import '../domain/entities/store.dart';
import '../domain/usecases/store_usecases.dart';
import 'widgets/approval_badge.dart';
import 'widgets/shipping_settings_card.dart';
import 'widgets/store_logo_card.dart';
import 'widgets/store_pause_card.dart';

/// Thông tin cửa hàng và phí giao hàng của chủ / quản lý (nhân viên chỉ xem). Sửa xong đồng bộ lại vào phiên đăng nhập.
@RoutePage()
class StoreInfoScreen extends StatefulWidget {
  const StoreInfoScreen({super.key});

  @override
  State<StoreInfoScreen> createState() => _StoreInfoScreenState();
}

class _StoreInfoScreenState extends State<StoreInfoScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _description = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _address = TextEditingController();
  final _session = getIt<SessionCubit>();

  Store? _store;
  String? _error;
  bool _loading = true;
  bool _saving = false;

  bool get _canEdit => _session.session?.role.isStoreManager ?? false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    _email.dispose();
    _phone.dispose();
    _address.dispose();
    super.dispose();
  }

  void _fill(Store store) {
    _store = store;
    _name.text = store.name;
    _description.text = store.description ?? '';
    _email.text = store.email ?? '';
    _phone.text = store.phone ?? '';
    _address.text = store.address ?? '';
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final store = await getIt<GetMyStore>()();
      if (!mounted) return;
      setState(() {
        _fill(store);
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = AppException.from(error).message;
        _loading = false;
      });
    }
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false) || _saving) return;
    setState(() => _saving = true);
    try {
      final store = await getIt<UpdateMyStore>()(
        name: _name.text,
        description: _description.text,
        email: _email.text,
        phone: _phone.text,
        address: _address.text,
      );
      await _session.updateStore(store);
      if (!mounted) return;
      setState(() => _fill(store));
      AppToast.success(context, 'Đã lưu thông tin cửa hàng');
    } catch (error) {
      if (mounted) AppToast.error(context, AppException.from(error).message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = _store;
    return AppPage(
      title: 'Thông tin cửa hàng',
      body: store == null
          ? (_loading
              ? const AppLoadingView()
              : AppFailureView(message: _error ?? 'Không tải được cửa hàng', onRetry: _load))
          : Form(
              key: _formKey,
              child: ListView(
                padding: AppSpacing.page,
                children: [
                  Align(alignment: Alignment.centerLeft, child: ApprovalBadge(store.approvalStatus)),
                  const Gap(AppSpacing.md),
                  StoreLogoCard(
                    store: store,
                    canEdit: _canEdit,
                    onSaved: (saved) async {
                      await _session.updateStore(saved);
                      if (mounted) setState(() => _store = saved);
                    },
                  ),
                  const Gap(AppSpacing.md),
                  AppTextField(
                    label: 'Tên cửa hàng',
                    controller: _name,
                    enabled: _canEdit,
                    prefixIcon: Icons.storefront_outlined,
                    textInputAction: TextInputAction.next,
                    validator: (v) => Validators.required(v, 'Tên cửa hàng'),
                  ),
                  const Gap(AppSpacing.sm),
                  AppTextField(
                    label: 'Email',
                    controller: _email,
                    enabled: _canEdit,
                    keyboardType: TextInputType.emailAddress,
                    prefixIcon: Icons.mail_outline_rounded,
                    textInputAction: TextInputAction.next,
                    validator: (v) => Validators.email(v, optional: true),
                  ),
                  const Gap(AppSpacing.sm),
                  AppTextField(
                    label: 'Số điện thoại',
                    controller: _phone,
                    enabled: _canEdit,
                    keyboardType: TextInputType.phone,
                    prefixIcon: Icons.phone_outlined,
                    textInputAction: TextInputAction.next,
                    validator: (v) => Validators.phone(v, optional: true),
                  ),
                  const Gap(AppSpacing.sm),
                  AppTextField(
                    label: 'Địa chỉ',
                    controller: _address,
                    enabled: _canEdit,
                    prefixIcon: Icons.place_outlined,
                    textInputAction: TextInputAction.next,
                  ),
                  const Gap(AppSpacing.sm),
                  AppTextField(
                    label: 'Giới thiệu',
                    controller: _description,
                    enabled: _canEdit,
                    maxLines: 3,
                  ),
                  if (_canEdit) ...[
                    const Gap(AppSpacing.xl),
                    AppButton(
                      label: AppStrings.save,
                      icon: Icons.save_outlined,
                      loading: _saving,
                      expand: true,
                      onPressed: _save,
                    ),
                  ],
                  const Gap(AppSpacing.lg),
                  StorePauseCard(
                    key: ValueKey(Object.hash(store.paused, store.pauseNote)),
                    store: store,
                    canEdit: _canEdit,
                    onSaved: (saved) async {
                      await _session.updateStore(saved);
                      if (mounted) setState(() => _store = saved);
                    },
                  ),
                  const Gap(AppSpacing.md),
                  ShippingSettingsCard(
                    // Lưu thông tin chung xong thì thẻ dựng lại với số liệu mới của cửa hàng.
                    key: ValueKey(Object.hash(store.shippingFee, store.freeShippingThreshold)),
                    store: store,
                    canEdit: _canEdit,
                    onSaved: (saved) async {
                      await _session.updateStore(saved);
                      if (mounted) setState(() => _store = saved);
                    },
                  ),
                ],
              ),
            ),
    );
  }
}

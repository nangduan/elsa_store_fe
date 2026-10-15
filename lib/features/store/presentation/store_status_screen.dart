import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

import '../../../core/color/app_colors.dart';
import '../../../core/color/status_colors.dart';
import '../../../core/component/component.dart';
import '../../../core/di/injector.dart';
import '../../../core/navigation/app_router.dart';
import '../../../core/network/app_exception.dart';
import '../../../core/style/style.dart';
import '../../../core/text/text.dart';
import '../../../core/utils/formatters.dart';
import '../../auth/presentation/session/session_cubit.dart';
import '../../auth/presentation/session/session_navigator.dart';
import '../../notification/services/notification_events.dart';
import '../domain/entities/store.dart';
import '../domain/usecases/store_usecases.dart';
import 'widgets/approval_badge.dart';

/// Theo dõi hồ sơ mở cửa hàng: chờ duyệt → tự vào màn quản lý khi được duyệt; bị từ chối thì cho sửa và gửi lại.
/// Tự kiểm tra định kỳ, khi có thông báo mới và khi mở lại app.
@RoutePage()
class StoreStatusScreen extends StatefulWidget {
  const StoreStatusScreen({super.key});

  @override
  State<StoreStatusScreen> createState() => _StoreStatusScreenState();
}

class _StoreStatusScreenState extends State<StoreStatusScreen> with WidgetsBindingObserver {
  static const _pollEvery = Duration(seconds: 30);

  final _session = getIt<SessionCubit>();
  Store? _store;
  String? _error;
  bool _loading = true;
  Timer? _timer;
  StreamSubscription<void>? _events;

  @override
  void initState() {
    super.initState();
    _store = _session.session?.store;
    WidgetsBinding.instance.addObserver(this);
    _timer = Timer.periodic(_pollEvery, (_) => _refresh(silent: true));
    _events = getIt<NotificationEvents>().onChanged.listen((_) => _refresh(silent: true));
    _refresh();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    _events?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _refresh(silent: true);
  }

  Future<void> _refresh({bool silent = false}) async {
    if (!silent && mounted) setState(() => _loading = true);
    try {
      final store = await getIt<GetMyRegistration>()();
      if (!mounted) return;
      await _session.updateStore(store);
      if (!mounted) return;
      if (store.isApproved) {
        AppToast.success(context, 'Cửa hàng đã được duyệt. Chúc bạn bán hàng thuận lợi!');
        await SessionNavigator.resetToHome(context.router.root, _session.session);
        return;
      }
      setState(() {
        _store = store;
        _error = null;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        if (!silent || _store == null) _error = AppException.from(error).message;
      });
    }
  }

  Future<void> _edit() async {
    final store = _store;
    if (store == null) return;
    final updated = await context.router.root.push<Store>(StoreResubmitRoute(store: store));
    if (updated == null || !mounted) return;
    await _session.updateStore(updated);
    if (mounted) setState(() => _store = updated);
  }

  Future<void> _logout() async {
    final confirmed = await AppDialogs.confirm(
      context,
      title: AppStrings.logoutTitle,
      message: AppStrings.logoutMessage,
      confirmLabel: AppStrings.logout,
    );
    if (confirmed && mounted) await SessionNavigator.logout(context);
  }

  @override
  Widget build(BuildContext context) {
    final store = _store;
    return AppPage(
      title: 'Hồ sơ cửa hàng',
      automaticallyImplyLeading: false,
      actions: [
        IconButton(
          tooltip: AppStrings.logout,
          onPressed: _logout,
          icon: const Icon(Icons.logout_rounded),
        ),
      ],
      body: store == null
          ? (_loading
              ? const AppLoadingView()
              : AppFailureView(
                  message: _error ?? 'Không tải được hồ sơ cửa hàng',
                  onRetry: _refresh,
                ))
          : RefreshIndicator(
              onRefresh: _refresh,
              child: ListView(
                padding: AppSpacing.page,
                children: [
                  _StatusHeader(store: store),
                  const Gap(AppSpacing.md),
                  AppCard(
                    child: Column(
                      children: [
                        InfoRow(label: 'Cửa hàng', value: store.name, icon: Icons.storefront_outlined),
                        InfoRow(label: 'Người đại diện', value: store.ownerName, icon: Icons.person_outline_rounded),
                        InfoRow(label: 'Email', value: store.email, icon: Icons.mail_outline_rounded),
                        InfoRow(label: 'Điện thoại', value: store.phone, icon: Icons.phone_outlined),
                        InfoRow(label: 'Địa chỉ', value: store.address, icon: Icons.place_outlined),
                        if (store.submittedAt != null)
                          InfoRow(
                            label: 'Gửi lúc',
                            value: Format.dateTime(store.submittedAt!),
                            icon: Icons.schedule_rounded,
                          ),
                      ],
                    ),
                  ),
                  const Gap(AppSpacing.lg),
                  if (store.isRejected)
                    AppButton(
                      label: 'Sửa hồ sơ và gửi lại',
                      icon: Icons.edit_note_rounded,
                      expand: true,
                      onPressed: _edit,
                    )
                  else ...[
                    AppButton.secondary(
                      label: 'Kiểm tra lại',
                      icon: Icons.refresh_rounded,
                      loading: _loading,
                      expand: true,
                      onPressed: _refresh,
                    ),
                    const Gap(AppSpacing.xs),
                    AppButton.text(
                      label: 'Chỉnh sửa hồ sơ',
                      icon: Icons.edit_outlined,
                      onPressed: _edit,
                    ),
                  ],
                ],
              ),
            ),
    );
  }
}

class _StatusHeader extends StatelessWidget {
  const _StatusHeader({required this.store});

  final Store store;

  @override
  Widget build(BuildContext context) {
    final rejected = store.isRejected;
    final tone = rejected ? StatusTone.danger : StatusTone.warning;
    final colors = tone.colors;
    return AppCard(
      color: colors.background,
      borderColor: colors.foreground.withValues(alpha: 0.25),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                rejected ? Icons.cancel_outlined : Icons.hourglass_top_rounded,
                color: colors.foreground,
                size: 28,
              ),
              const Gap(AppSpacing.xs),
              Expanded(
                child: Text(
                  rejected ? 'Hồ sơ chưa được duyệt' : 'Đang chờ quản trị viên duyệt',
                  style: AppTextStyles.subtitle.copyWith(color: colors.foreground),
                ),
              ),
              ApprovalBadge(store.approvalStatus),
            ],
          ),
          const Gap(AppSpacing.xs),
          Text(
            rejected
                ? 'Bạn có thể chỉnh sửa hồ sơ theo lý do bên dưới rồi gửi lại để được xét duyệt.'
                : 'Bạn sẽ nhận thông báo và email khi có kết quả. Màn hình này tự cập nhật, '
                    'sau khi được duyệt bạn có thể thêm sản phẩm và tạo tài khoản cho nhân sự.',
            style: AppTextStyles.bodySmall.copyWith(color: AppColors.ink),
          ),
          if (rejected && (store.rejectionReason ?? '').isNotEmpty) ...[
            const Gap(AppSpacing.sm),
            Text('Lý do từ chối', style: AppTextStyles.captionStrong),
            const Gap(2),
            Text(store.rejectionReason!, style: AppTextStyles.body),
          ],
        ],
      ),
    );
  }
}

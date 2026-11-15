import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../core/bloc/load_state.dart';
import '../../../core/color/status_colors.dart';
import '../../../core/component/component.dart';
import '../../../core/di/injector.dart';
import '../../../core/style/style.dart';
import '../../../core/text/text.dart';
import '../../../core/utils/formatters.dart';
import '../domain/entities/store.dart';
import '../domain/usecases/store_usecases.dart';
import 'widgets/approval_badge.dart';

@injectable
class StoreApprovalDetailCubit extends LoadCubit<Store> {
  StoreApprovalDetailCubit(this._get, this._approve, this._reject, this._suspended);

  final GetStoreRegistration _get;
  final ApproveStore _approve;
  final RejectStore _reject;
  final SetStoreSuspended _suspended;

  int? _id;

  StoreApprovalDetailCubit init(int id) {
    _id = id;
    return this;
  }

  @override
  Future<void> load() => guard(() => _get(_id!));

  Future<ActionResult<Store>> approve() => _apply(() => _approve(_id!));

  Future<ActionResult<Store>> reject(String reason) => _apply(() => _reject(_id!, reason));

  Future<ActionResult<Store>> suspend(String reason) => _apply(() => _suspended(_id!, reason: reason));

  Future<ActionResult<Store>> reinstate() => _apply(() => _suspended(_id!));

  Future<ActionResult<Store>> _apply(Future<Store> Function() task) async {
    final result = await runAction(task);
    if (result.isSuccess && !isClosed) emit(state.toSuccess(result.value!));
    return result;
  }
}

/// Chi tiết hồ sơ mở cửa hàng: ADMIN duyệt hoặc từ chối kèm lý do. Trả `true` khi hồ sơ vừa được xử lý.
@RoutePage()
class StoreApprovalDetailScreen extends StatelessWidget {
  const StoreApprovalDetailScreen({super.key, @PathParam('id') required this.id});

  final int id;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<StoreApprovalDetailCubit>().init(id)..load(),
      child: const _DetailView(),
    );
  }
}

class _DetailView extends StatefulWidget {
  const _DetailView();

  @override
  State<_DetailView> createState() => _DetailViewState();
}

class _DetailViewState extends State<_DetailView> {
  bool _changed = false;

  Future<void> _approve(Store store) async {
    final ok = await AppDialogs.confirm(
      context,
      title: 'Duyệt cửa hàng?',
      message: 'Cửa hàng "${store.name}" sẽ được phép bán hàng và chủ cửa hàng nhận thông báo kèm email.',
      confirmLabel: 'Duyệt',
      icon: Icons.verified_outlined,
    );
    if (!ok || !mounted) return;
    final result = await AppAction.run(
      context,
      () => context.read<StoreApprovalDetailCubit>().approve(),
      successMessage: 'Đã duyệt cửa hàng',
    );
    if (result.isSuccess) _changed = true;
  }

  Future<void> _reject(Store store) async {
    final reason = await AppDialogs.sheet<String>(
      context,
      title: 'Từ chối hồ sơ',
      builder: (_) => const _ReasonForm(
        label: 'Lý do từ chối',
        hint: 'Chủ cửa hàng sẽ nhận được lý do này để chỉnh sửa hồ sơ',
        submitLabel: 'Từ chối hồ sơ',
      ),
    );
    if (reason == null || !mounted) return;
    final result = await AppAction.run(
      context,
      () => context.read<StoreApprovalDetailCubit>().reject(reason),
      successMessage: 'Đã từ chối hồ sơ',
    );
    if (result.isSuccess) _changed = true;
  }

  Future<void> _suspend(Store store) async {
    final reason = await AppDialogs.sheet<String>(
      context,
      title: 'Đình chỉ cửa hàng',
      builder: (_) => const _ReasonForm(
        label: 'Lý do đình chỉ',
        hint: 'Chủ và quản lý cửa hàng sẽ nhận được lý do này',
        submitLabel: 'Đình chỉ cửa hàng',
        note: 'Cửa hàng và sản phẩm bị ẩn khỏi sàn, khách không đặt đơn mới; cửa hàng vẫn xử lý các đơn đang có.',
      ),
    );
    if (reason == null || !mounted) return;
    final result = await AppAction.run(
      context,
      () => context.read<StoreApprovalDetailCubit>().suspend(reason),
      successMessage: 'Đã đình chỉ cửa hàng',
    );
    if (result.isSuccess) _changed = true;
  }

  Future<void> _reinstate(Store store) async {
    final ok = await AppDialogs.confirm(
      context,
      title: 'Mở lại cửa hàng?',
      message: 'Khách sẽ lại thấy "${store.name}" và đặt đơn bình thường.',
      confirmLabel: 'Mở lại',
      icon: Icons.lock_open_rounded,
    );
    if (!ok || !mounted) return;
    final result = await AppAction.run(
      context,
      () => context.read<StoreApprovalDetailCubit>().reinstate(),
      successMessage: 'Đã mở lại cửa hàng',
    );
    if (result.isSuccess) _changed = true;
  }

  Widget? _bottomBar(Store? store) {
    if (store == null) return null;
    Widget bar(List<Widget> children) => SafeArea(
          child: Padding(padding: const EdgeInsets.fromLTRB(16, 8, 16, 12), child: Row(children: children)),
        );
    if (store.isPending) {
      return bar([
        Expanded(
          child: AppButton(
            label: 'Từ chối',
            variant: AppButtonVariant.dangerOutline,
            onPressed: () => _reject(store),
          ),
        ),
        const Gap(AppSpacing.sm),
        Expanded(child: AppButton(label: 'Duyệt', icon: Icons.check_rounded, onPressed: () => _approve(store))),
      ]);
    }
    if (!store.isApproved) return null;
    return bar([
      Expanded(
        child: store.suspended
            ? AppButton(label: 'Mở lại cửa hàng', icon: Icons.lock_open_rounded, onPressed: () => _reinstate(store))
            : AppButton(
                label: 'Đình chỉ cửa hàng',
                icon: Icons.block_rounded,
                variant: AppButtonVariant.dangerOutline,
                onPressed: () => _suspend(store),
              ),
      ),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<StoreApprovalDetailCubit>();
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        // Navigator.pop đóng thẳng màn; maybePop sẽ hỏi lại PopScope (canPop: false) → gọi lại chính hàm này mãi (treo app).
        if (!didPop) Navigator.of(context).pop(_changed);
      },
      child: BlocBuilder<StoreApprovalDetailCubit, LoadState<Store>>(
        builder: (context, state) {
          final store = state.data;
          return AppPage(
            title: 'Hồ sơ cửa hàng',
            bottomBar: _bottomBar(store),
            body: LoadStateView<Store>(
              state: state,
              onRetry: cubit.load,
              builder: (context, store) => ListView(
                padding: AppSpacing.page,
                children: [
                  Row(
                    children: [
                      Expanded(child: Text(store.name, style: AppTextStyles.headline)),
                      ApprovalBadge(store.approvalStatus),
                    ],
                  ),
                  if (store.suspended) ...[
                    const Gap(AppSpacing.sm),
                    NoticeBanner(
                      text: [
                        'Đang bị đình chỉ',
                        if (store.suspendedAt != null) 'từ ${Format.dateTime(store.suspendedAt!)}',
                        if ((store.suspendReason ?? '').isNotEmpty) '— ${store.suspendReason}',
                      ].join(' '),
                      icon: Icons.block_rounded,
                      tone: StatusTone.danger,
                    ),
                  ],
                  const Gap(AppSpacing.md),
                  AppCard(
                    child: Column(
                      children: [
                        InfoRow(label: 'Người đại diện', value: store.ownerName, icon: Icons.person_outline_rounded),
                        InfoRow(label: 'Tài khoản', value: store.ownerUsername, icon: Icons.account_circle_outlined),
                        InfoRow(label: 'Email', value: store.email, icon: Icons.mail_outline_rounded),
                        InfoRow(label: 'Điện thoại', value: store.phone, icon: Icons.phone_outlined),
                        InfoRow(label: 'Địa chỉ', value: store.address, icon: Icons.place_outlined),
                        InfoRow(label: 'Giới thiệu', value: store.description, icon: Icons.notes_rounded),
                        if (store.submittedAt != null)
                          InfoRow(
                            label: 'Gửi lúc',
                            value: Format.dateTime(store.submittedAt!),
                            icon: Icons.schedule_rounded,
                          ),
                        if (store.reviewedAt != null)
                          InfoRow(
                            label: 'Xử lý lúc',
                            value: Format.dateTime(store.reviewedAt!),
                            icon: Icons.fact_check_outlined,
                          ),
                      ],
                    ),
                  ),
                  if (store.isRejected && (store.rejectionReason ?? '').isNotEmpty) ...[
                    const Gap(AppSpacing.md),
                    AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Lý do từ chối', style: AppTextStyles.captionStrong),
                          const Gap(2),
                          Text(store.rejectionReason!, style: AppTextStyles.body),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Ô nhập lý do (từ chối hồ sơ, đình chỉ cửa hàng); bấm nút thì trả lý do đã cắt khoảng trắng.
class _ReasonForm extends StatefulWidget {
  const _ReasonForm({required this.label, required this.hint, required this.submitLabel, this.note});

  final String label;
  final String hint;
  final String submitLabel;
  final String? note;

  @override
  State<_ReasonForm> createState() => _ReasonFormState();
}

class _ReasonFormState extends State<_ReasonForm> {
  final _formKey = GlobalKey<FormState>();
  final _reason = TextEditingController();

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState?.validate() ?? false) {
      Navigator.of(context).pop(_reason.text.trim());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.note != null) ...[
            Text(widget.note!, style: AppTextStyles.bodySmall),
            const Gap(AppSpacing.sm),
          ],
          AppTextField(
            label: widget.label,
            hint: widget.hint,
            controller: _reason,
            maxLines: 4,
            autofocus: true,
            validator: (v) => (v ?? '').trim().isEmpty ? 'Nhập ${widget.label.toLowerCase()}' : null,
          ),
          const Gap(AppSpacing.md),
          AppButton.danger(label: widget.submitLabel, expand: true, onPressed: _submit),
          const Gap(AppSpacing.xxs),
          AppButton.text(label: AppStrings.cancel, onPressed: () => Navigator.of(context).pop()),
        ],
      ),
    );
  }
}

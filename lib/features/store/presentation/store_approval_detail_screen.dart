import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../core/bloc/load_state.dart';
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
  StoreApprovalDetailCubit(this._get, this._approve, this._reject);

  final GetStoreRegistration _get;
  final ApproveStore _approve;
  final RejectStore _reject;

  int? _id;

  StoreApprovalDetailCubit init(int id) {
    _id = id;
    return this;
  }

  @override
  Future<void> load() => guard(() => _get(_id!));

  Future<ActionResult<Store>> approve() => _apply(() => _approve(_id!));

  Future<ActionResult<Store>> reject(String reason) => _apply(() => _reject(_id!, reason));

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
      builder: (_) => const _RejectForm(),
    );
    if (reason == null || !mounted) return;
    final result = await AppAction.run(
      context,
      () => context.read<StoreApprovalDetailCubit>().reject(reason),
      successMessage: 'Đã từ chối hồ sơ',
    );
    if (result.isSuccess) _changed = true;
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<StoreApprovalDetailCubit>();
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) context.router.maybePop(_changed);
      },
      child: BlocBuilder<StoreApprovalDetailCubit, LoadState<Store>>(
        builder: (context, state) {
          final store = state.data;
          return AppPage(
            title: 'Hồ sơ cửa hàng',
            bottomBar: store != null && store.isPending
                ? SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                      child: Row(
                        children: [
                          Expanded(
                            child: AppButton(
                              label: 'Từ chối',
                              variant: AppButtonVariant.dangerOutline,
                              onPressed: () => _reject(store),
                            ),
                          ),
                          const Gap(AppSpacing.sm),
                          Expanded(
                            child: AppButton(
                              label: 'Duyệt',
                              icon: Icons.check_rounded,
                              onPressed: () => _approve(store),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : null,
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

class _RejectForm extends StatefulWidget {
  const _RejectForm();

  @override
  State<_RejectForm> createState() => _RejectFormState();
}

class _RejectFormState extends State<_RejectForm> {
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
          AppTextField(
            label: 'Lý do từ chối',
            hint: 'Chủ cửa hàng sẽ nhận được lý do này để chỉnh sửa hồ sơ',
            controller: _reason,
            maxLines: 4,
            autofocus: true,
            validator: (v) => (v ?? '').trim().isEmpty ? 'Nhập lý do từ chối' : null,
          ),
          const Gap(AppSpacing.md),
          AppButton.danger(label: 'Từ chối hồ sơ', expand: true, onPressed: _submit),
          const Gap(AppSpacing.xxs),
          AppButton.text(label: AppStrings.cancel, onPressed: () => Navigator.of(context).pop()),
        ],
      ),
    );
  }
}

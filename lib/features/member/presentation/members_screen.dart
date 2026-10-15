import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../core/bloc/load_state.dart';
import '../../../core/component/component.dart';
import '../../../core/di/injector.dart';
import '../../../core/enums/app_enums.dart';
import '../../../core/navigation/app_router.dart';
import '../../../core/style/style.dart';
import '../../../core/text/text.dart';
import '../../auth/presentation/session/session_cubit.dart';
import '../domain/entities/member.dart';
import '../domain/usecases/member_usecases.dart';
import 'widgets/member_tile.dart';

@injectable
class MembersCubit extends LoadCubit<List<Member>> {
  MembersCubit(this._members, this._update, this._delete);

  final GetMembers _members;
  final UpdateMember _update;
  final DeleteMember _delete;

  @override
  Future<void> load() => guard(_members.call);

  Future<ActionResult<Member>> toggle(Member member) async {
    final result = await runAction(() => _update(member.id, enabled: !member.enabled));
    if (result.isSuccess) await load();
    return result;
  }

  Future<ActionResult<void>> remove(Member member) async {
    final result = await runAction(() => _delete(member.id));
    if (result.isSuccess) await load();
    return result;
  }
}

/// Nhân sự của cửa hàng. Chủ tạo được quản lý và nhân viên, quản lý chỉ tạo và quản lý nhân viên.
@RoutePage()
class MembersScreen extends StatelessWidget {
  const MembersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<MembersCubit>()..load(),
      child: const _MembersView(),
    );
  }
}

class _MembersView extends StatelessWidget {
  const _MembersView();

  /// Chủ thao tác được trên mọi tài khoản; quản lý chỉ thao tác trên nhân viên.
  bool _canManage(Role me, Member member) =>
      member.role != Role.storeOwner && (me == Role.storeOwner || member.role == Role.staff);

  Future<void> _create(BuildContext context) async {
    final created = await context.router.push<bool>(const MemberFormRoute());
    if (created == true && context.mounted) context.read<MembersCubit>().load();
  }

  Future<void> _toggle(BuildContext context, Member member) async {
    final locking = member.enabled;
    final ok = await AppDialogs.confirm(
      context,
      title: locking ? 'Khoá tài khoản?' : 'Mở khoá tài khoản?',
      message: locking
          ? '${member.displayName} sẽ không thể đăng nhập cho tới khi được mở khoá.'
          : '${member.displayName} sẽ đăng nhập lại được.',
      confirmLabel: locking ? 'Khoá' : 'Mở khoá',
      destructive: locking,
    );
    if (!ok || !context.mounted) return;
    await AppAction.run(
      context,
      () => context.read<MembersCubit>().toggle(member),
      successMessage: locking ? 'Đã khoá tài khoản' : 'Đã mở khoá tài khoản',
    );
  }

  Future<void> _delete(BuildContext context, Member member) async {
    final ok = await AppDialogs.confirm(
      context,
      title: 'Xoá tài khoản?',
      message: 'Nếu ${member.displayName} đã từng xử lý đơn hàng, tài khoản sẽ được khoá thay vì xoá.',
      confirmLabel: AppStrings.delete,
      destructive: true,
      icon: Icons.delete_outline_rounded,
    );
    if (!ok || !context.mounted) return;
    await AppAction.run(
      context,
      () => context.read<MembersCubit>().remove(member),
      successMessage: 'Đã cập nhật tài khoản',
    );
  }

  @override
  Widget build(BuildContext context) {
    final me = getIt<SessionCubit>().session?.role ?? Role.unknown;
    final cubit = context.read<MembersCubit>();
    return AppPage(
      title: 'Nhân sự',
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _create(context),
        icon: const Icon(Icons.person_add_alt_1_rounded),
        label: const Text('Thêm tài khoản'),
      ),
      body: BlocBuilder<MembersCubit, LoadState<List<Member>>>(
        builder: (context, state) => LoadStateView<List<Member>>(
          state: state,
          onRetry: cubit.load,
          isEmpty: (members) => members.isEmpty,
          empty: const AppEmptyView(
            title: 'Chưa có nhân sự',
            message: 'Tạo tài khoản cho quản lý và nhân viên để cùng vận hành cửa hàng.',
            showButton: false,
          ),
          builder: (context, members) => RefreshIndicator(
            onRefresh: cubit.load,
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, AppSpacing.bottomBarClearance),
              itemCount: members.length,
              separatorBuilder: (_, __) => const Gap(AppSpacing.xs),
              itemBuilder: (context, index) {
                final member = members[index];
                final manage = _canManage(me, member);
                return MemberTile(
                  member: member,
                  onToggleEnabled: manage ? () => _toggle(context, member) : null,
                  onDelete: manage ? () => _delete(context, member) : null,
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

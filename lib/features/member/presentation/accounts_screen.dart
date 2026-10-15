import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../core/bloc/load_state.dart';
import '../../../core/bloc/paged_cubit.dart';
import '../../../core/component/component.dart';
import '../../../core/di/injector.dart';
import '../../../core/enums/app_enums.dart';
import '../../../core/network/paged.dart';
import '../../../core/style/style.dart';
import '../domain/entities/member.dart';
import '../domain/usecases/member_usecases.dart';
import 'widgets/member_tile.dart';

@injectable
class AccountsCubit extends PagedCubit<Member> {
  AccountsCubit(this._accounts, this._setEnabled);

  final GetAccounts _accounts;
  final SetAccountEnabled _setEnabled;

  Role? _role;

  Role? get role => _role;

  @override
  Future<Paged<Member>> fetch({required int page, required int size}) =>
      _accounts(role: _role, page: page, size: size);

  Future<void> filter(Role? role) {
    _role = role;
    return load();
  }

  Future<ActionResult<Member>> toggle(Member member) async {
    final result = await runAction(() => _setEnabled(member.id, !member.enabled));
    if (result.isSuccess && !isClosed) {
      emit(state.copyWith(items: [
        for (final item in state.items) item.id == member.id ? item.copyWith(enabled: !member.enabled) : item,
      ]));
    }
    return result;
  }
}

/// Tài khoản của toàn hệ thống cho ADMIN: lọc theo vai trò, khoá / mở khoá.
@RoutePage()
class AccountsScreen extends StatelessWidget {
  const AccountsScreen({super.key});

  @override
  Widget build(BuildContext context) => const AccountsView(showAppBar: true);
}

/// Nội dung danh sách; nhúng được vào tab của khung ADMIN ([showAppBar] = false).
class AccountsView extends StatelessWidget {
  const AccountsView({super.key, this.showAppBar = false});

  final bool showAppBar;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<AccountsCubit>()..load(),
      child: _AccountsBody(showAppBar: showAppBar),
    );
  }
}

class _AccountsBody extends StatefulWidget {
  const _AccountsBody({required this.showAppBar});

  final bool showAppBar;

  @override
  State<_AccountsBody> createState() => _AccountsBodyState();
}

class _AccountsBodyState extends State<_AccountsBody> {
  static const _filters = <(String, Role?)>[
    ('Tất cả', null),
    ('Khách hàng', Role.user),
    ('Chủ cửa hàng', Role.storeOwner),
    ('Quản lý', Role.storeManager),
    ('Nhân viên', Role.staff),
  ];

  Future<void> _toggle(Member member) async {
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
    if (!ok || !mounted) return;
    await AppAction.run(
      context,
      () => context.read<AccountsCubit>().toggle(member),
      successMessage: locking ? 'Đã khoá tài khoản' : 'Đã mở khoá tài khoản',
    );
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<AccountsCubit>();
    final content = Column(
      children: [
        SizedBox(
          height: 52,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 8),
            itemCount: _filters.length,
            separatorBuilder: (_, __) => const Gap(AppSpacing.xs),
            itemBuilder: (context, index) {
              final (label, role) = _filters[index];
              return ChoiceChip(
                label: Text(label),
                selected: cubit.role == role,
                onSelected: (_) {
                  setState(() {});
                  cubit.filter(role);
                },
              );
            },
          ),
        ),
        Expanded(
          child: BlocBuilder<AccountsCubit, PagedState<Member>>(
            builder: (context, state) => PagedListView<Member>(
              state: state,
              onRefresh: cubit.load,
              onLoadMore: cubit.loadMore,
              empty: const AppEmptyView(title: 'Không có tài khoản'),
              itemBuilder: (context, member) => MemberTile(
                member: member,
                // Tài khoản quản trị không bị khoá.
                onToggleEnabled: member.role == Role.admin ? null : () => _toggle(member),
              ),
            ),
          ),
        ),
      ],
    );
    if (!widget.showAppBar) return content;
    return AppPage(title: 'Tài khoản', body: content);
  }
}

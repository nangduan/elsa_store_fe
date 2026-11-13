import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../core/bloc/load_state.dart';
import '../../../core/color/app_colors.dart';
import '../../../core/color/status_colors.dart';
import '../../../core/component/component.dart';
import '../../../core/di/injector.dart';
import '../../../core/enums/app_enums.dart';
import '../../../core/navigation/app_router.dart';
import '../../../core/style/style.dart';
import '../../../core/text/text.dart';
import '../../../core/utils/formatters.dart';
import '../../auth/presentation/session/session_cubit.dart';
import '../domain/entities/customer.dart';
import '../domain/usecases/customer_usecases.dart';

@injectable
class CustomersCubit extends LoadCubit<List<Customer>> {
  CustomersCubit(this._customers, this._delete);

  final GetCustomers _customers;
  final DeleteCustomer _delete;

  @override
  Future<void> load() => guard(_customers.call);

  Future<ActionResult<void>> remove(Customer customer) async {
    final result = await runAction(() => _delete(customer.id));
    if (result.isSuccess) await load();
    return result;
  }
}

/// Khách hàng của cửa hàng: nhân viên tạo / sửa, chỉ quản lý và chủ được xoá.
/// [embedded]: nằm trong một tab của khung làm việc (không có nút quay lại).
@RoutePage()
class CustomersScreen extends StatelessWidget {
  const CustomersScreen({super.key, this.embedded = false});

  final bool embedded;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<CustomersCubit>()..load(),
      child: _CustomersView(embedded: embedded),
    );
  }
}

class _CustomersView extends StatefulWidget {
  const _CustomersView({required this.embedded});

  final bool embedded;

  @override
  State<_CustomersView> createState() => _CustomersViewState();
}

class _CustomersViewState extends State<_CustomersView> {
  final _search = TextEditingController();
  String _query = '';

  bool get _canDelete => (getIt<SessionCubit>().session?.role ?? Role.unknown).canDelete;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  bool _matches(Customer c) {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return true;
    return c.fullName.toLowerCase().contains(q) ||
        (c.phone ?? '').contains(q) ||
        (c.email ?? '').toLowerCase().contains(q);
  }

  Future<void> _edit([Customer? customer]) async {
    final saved = await context.router.root.push<bool>(CustomerFormRoute(customer: customer));
    if (saved == true && mounted) context.read<CustomersCubit>().load();
  }

  Future<void> _delete(Customer customer) async {
    final ok = await AppDialogs.confirm(
      context,
      title: 'Xoá khách hàng?',
      message: 'Khách có tài khoản hoặc đã có đơn hàng sẽ không xoá được.',
      confirmLabel: AppStrings.delete,
      destructive: true,
      icon: Icons.delete_outline_rounded,
    );
    if (!ok || !mounted) return;
    await AppAction.run(
      context,
      () => context.read<CustomersCubit>().remove(customer),
      successMessage: 'Đã xoá khách hàng',
    );
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<CustomersCubit>();
    return AppPage(
      title: 'Khách hàng',
      automaticallyImplyLeading: !widget.embedded,
      actions: [
        if ((getIt<SessionCubit>().session?.role ?? Role.unknown).isStoreManager)
          IconButton(
            tooltip: 'Phân nhóm khách',
            icon: const Icon(Icons.insights_rounded),
            onPressed: () => context.router.root.push(const CustomerSegmentsRoute()),
          ),
      ],
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _edit,
        icon: const Icon(Icons.person_add_alt_1_rounded),
        label: const Text('Thêm khách'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: TextField(
              controller: _search,
              onChanged: (value) => setState(() => _query = value),
              decoration: InputDecoration(
                hintText: 'Tìm theo tên, số điện thoại, email',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () => setState(() {
                          _search.clear();
                          _query = '';
                        }),
                      ),
                filled: true,
                fillColor: AppColors.surfaceSunk,
                border: OutlineInputBorder(borderRadius: AppRadius.smAll, borderSide: BorderSide.none),
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
          Expanded(
            child: BlocBuilder<CustomersCubit, LoadState<List<Customer>>>(
              builder: (context, state) => LoadStateView<List<Customer>>(
                state: state,
                onRetry: cubit.load,
                builder: (context, customers) {
                  final visible = customers.where(_matches).toList();
                  return RefreshIndicator(
                    onRefresh: cubit.load,
                    child: visible.isEmpty
                        ? ListView(
                            children: [
                              const Gap(AppSpacing.xxl),
                              AppEmptyView(
                                title: customers.isEmpty ? 'Chưa có khách hàng' : 'Không tìm thấy khách hàng',
                                message: customers.isEmpty
                                    ? 'Thêm khách vãng lai để lập đơn tại quầy và theo dõi mua hàng.'
                                    : null,
                                showButton: false,
                              ),
                            ],
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.fromLTRB(16, 8, 16, AppSpacing.bottomBarClearance),
                            itemCount: visible.length,
                            separatorBuilder: (_, __) => const Gap(AppSpacing.xs),
                            itemBuilder: (context, index) => _CustomerTile(
                              customer: visible[index],
                              onTap: () => _edit(visible[index]),
                              onDelete: _canDelete && !visible[index].hasAccount
                                  ? () => _delete(visible[index])
                                  : null,
                            ),
                          ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CustomerTile extends StatelessWidget {
  const _CustomerTile({required this.customer, required this.onTap, this.onDelete});

  final Customer customer;
  final VoidCallback onTap;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final contact = [
      if ((customer.phone ?? '').isNotEmpty) customer.phone!,
      if ((customer.email ?? '').isNotEmpty) customer.email!,
    ].join(' · ');
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.fromLTRB(14, 12, 6, 12),
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: AppColors.primarySoft,
            child: Text(Fmt.initials(customer.title), style: AppTextStyles.bodyStrong.colored(AppColors.primary)),
          ),
          const Gap(AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(customer.title, style: AppTextStyles.bodyStrong, maxLines: 1, overflow: TextOverflow.ellipsis),
                if (contact.isNotEmpty)
                  Text(contact, style: AppTextStyles.bodySmall, maxLines: 1, overflow: TextOverflow.ellipsis),
                const Gap(6),
                StatusBadge(
                  label: customer.hasAccount ? 'Có tài khoản' : 'Khách vãng lai',
                  tone: customer.hasAccount ? StatusTone.info : StatusTone.neutral,
                ),
              ],
            ),
          ),
          if (onDelete != null)
            IconButton(
              tooltip: AppStrings.delete,
              onPressed: onDelete,
              icon: const Icon(Icons.delete_outline_rounded, color: AppColors.danger),
            ),
        ],
      ),
    );
  }
}

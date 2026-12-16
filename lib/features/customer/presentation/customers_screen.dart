import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../core/bloc/load_state.dart';
import '../../../core/bloc/paged_cubit.dart';
import '../../../core/network/paged.dart';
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
class CustomersCubit extends PagedCubit<Customer> {
  CustomersCubit(this._customers, this._delete) : super(pageSize: 20);

  final GetCustomers _customers;
  final DeleteCustomer _delete;

  /// Từ khoá đang tìm (máy chủ tìm theo tên, số điện thoại, email).
  String keyword = '';

  @override
  Future<Paged<Customer>> fetch({required int page, required int size}) =>
      _customers.page(keyword: keyword, page: page, size: size);

  Future<void> search(String value) {
    keyword = value.trim();
    return load();
  }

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
  Timer? _debounce;

  bool get _canDelete => (getIt<SessionCubit>().session?.role ?? Role.unknown).canDelete;

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  /// Gõ xong 350 ms mới tìm trên máy chủ.
  void _onQuery(String value) {
    setState(() => _query = value);
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () {
      if (mounted) context.read<CustomersCubit>().search(value);
    });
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
              onChanged: _onQuery,
              decoration: InputDecoration(
                hintText: 'Tìm theo tên, số điện thoại, email',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () {
                          _search.clear();
                          _onQuery('');
                        },
                      ),
                filled: true,
                fillColor: AppColors.surfaceSunk,
                border: OutlineInputBorder(borderRadius: AppRadius.smAll, borderSide: BorderSide.none),
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
          Expanded(
            child: BlocBuilder<CustomersCubit, PagedState<Customer>>(
              builder: (context, state) => PagedListView<Customer>(
                state: state,
                onRefresh: cubit.load,
                onLoadMore: cubit.loadMore,
                empty: AppEmptyView(
                  title: _query.trim().isEmpty ? 'Chưa có khách hàng' : 'Không tìm thấy khách hàng',
                  message: _query.trim().isEmpty ? 'Thêm khách vãng lai để lập đơn tại quầy và theo dõi mua hàng.' : null,
                  showButton: false,
                ),
                itemBuilder: (context, customer) => _CustomerTile(
                  customer: customer,
                  onTap: () => _edit(customer),
                  onDelete: _canDelete && !customer.hasAccount ? () => _delete(customer) : null,
                ),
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

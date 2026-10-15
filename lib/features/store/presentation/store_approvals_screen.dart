import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../core/bloc/paged_cubit.dart';
import '../../../core/color/app_colors.dart';
import '../../../core/component/component.dart';
import '../../../core/di/injector.dart';
import '../../../core/enums/app_enums.dart';
import '../../../core/navigation/app_router.dart';
import '../../../core/network/paged.dart';
import '../../../core/style/style.dart';
import '../../../core/utils/formatters.dart';
import '../../notification/services/notification_events.dart';
import '../domain/entities/store.dart';
import '../domain/usecases/store_usecases.dart';
import 'widgets/approval_badge.dart';

@injectable
class StoreApprovalsCubit extends PagedCubit<Store> {
  StoreApprovalsCubit(this._registrations);

  final GetStoreRegistrations _registrations;

  ApprovalStatus? _status = ApprovalStatus.pending;

  ApprovalStatus? get status => _status;

  @override
  Future<Paged<Store>> fetch({required int page, required int size}) =>
      _registrations(status: _status, page: page, size: size);

  Future<void> filter(ApprovalStatus? status) {
    _status = status;
    return load();
  }
}

/// Danh sách hồ sơ mở cửa hàng cho ADMIN xét duyệt (mặc định: chờ duyệt).
@RoutePage()
class StoreApprovalsScreen extends StatelessWidget {
  const StoreApprovalsScreen({super.key});

  @override
  Widget build(BuildContext context) => const StoreApprovalsView(showAppBar: true);
}

/// Nội dung danh sách; nhúng được vào tab của khung ADMIN ([showAppBar] = false).
class StoreApprovalsView extends StatelessWidget {
  const StoreApprovalsView({super.key, this.showAppBar = false});

  final bool showAppBar;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<StoreApprovalsCubit>()..load(),
      child: _ApprovalsBody(showAppBar: showAppBar),
    );
  }
}

class _ApprovalsBody extends StatefulWidget {
  const _ApprovalsBody({required this.showAppBar});

  final bool showAppBar;

  @override
  State<_ApprovalsBody> createState() => _ApprovalsBodyState();
}

class _ApprovalsBodyState extends State<_ApprovalsBody> {
  StreamSubscription<void>? _events;

  @override
  void initState() {
    super.initState();
    // Có hồ sơ mới gửi lên (thông báo đẩy / kiểm tra định kỳ) → tải lại danh sách.
    _events = getIt<NotificationEvents>().onChanged.listen((_) {
      if (mounted) context.read<StoreApprovalsCubit>().load();
    });
  }

  @override
  void dispose() {
    _events?.cancel();
    super.dispose();
  }

  Future<void> _open(Store store) async {
    final changed = await context.router.root.push<bool>(StoreApprovalDetailRoute(id: store.id));
    if (changed == true && mounted) context.read<StoreApprovalsCubit>().load();
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<StoreApprovalsCubit>();
    final content = Column(
      children: [
        BlocBuilder<StoreApprovalsCubit, PagedState<Store>>(
          buildWhen: (a, b) => false,
          builder: (context, _) => _StatusFilter(cubit: cubit),
        ),
        Expanded(
          child: BlocBuilder<StoreApprovalsCubit, PagedState<Store>>(
            builder: (context, state) => PagedListView<Store>(
              state: state,
              onRefresh: cubit.load,
              onLoadMore: cubit.loadMore,
              empty: const AppEmptyView(
                title: 'Không có hồ sơ',
                message: 'Chưa có hồ sơ mở cửa hàng nào ở trạng thái này.',
              ),
              itemBuilder: (context, store) => _StoreTile(store: store, onTap: () => _open(store)),
            ),
          ),
        ),
      ],
    );
    if (!widget.showAppBar) return content;
    return AppPage(title: 'Xét duyệt cửa hàng', body: content);
  }
}

class _StatusFilter extends StatefulWidget {
  const _StatusFilter({required this.cubit});

  final StoreApprovalsCubit cubit;

  @override
  State<_StatusFilter> createState() => _StatusFilterState();
}

class _StatusFilterState extends State<_StatusFilter> {
  static const _options = <(String, ApprovalStatus?)>[
    ('Chờ duyệt', ApprovalStatus.pending),
    ('Đã duyệt', ApprovalStatus.approved),
    ('Bị từ chối', ApprovalStatus.rejected),
    ('Tất cả', null),
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 8),
        itemCount: _options.length,
        separatorBuilder: (_, __) => const Gap(AppSpacing.xs),
        itemBuilder: (context, index) {
          final (label, status) = _options[index];
          return ChoiceChip(
            label: Text(label),
            selected: widget.cubit.status == status,
            onSelected: (_) {
              setState(() {});
              widget.cubit.filter(status);
            },
          );
        },
      ),
    );
  }
}

class _StoreTile extends StatelessWidget {
  const _StoreTile({required this.store, required this.onTap});

  final Store store;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final submitted = store.submittedAt;
    return AppCard(
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.primarySoft,
              borderRadius: AppRadius.smAll,
            ),
            child: const Icon(Icons.storefront_outlined, color: AppColors.primary),
          ),
          const Gap(AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(store.name, style: AppTextStyles.bodyStrong, maxLines: 1, overflow: TextOverflow.ellipsis),
                const Gap(2),
                Text(
                  [
                    if ((store.ownerName ?? '').isNotEmpty) store.ownerName!,
                    if ((store.phone ?? '').isNotEmpty) store.phone!,
                  ].join(' · '),
                  style: AppTextStyles.bodySmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (submitted != null) ...[
                  const Gap(2),
                  Text('Gửi ${Format.dateTime(submitted)}', style: AppTextStyles.caption),
                ],
              ],
            ),
          ),
          const Gap(AppSpacing.xs),
          ApprovalBadge(store.approvalStatus),
        ],
      ),
    );
  }
}

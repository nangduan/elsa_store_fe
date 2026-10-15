import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/bloc/paged_cubit.dart';
import '../../../core/component/component.dart';
import '../../../core/di/injector.dart';
import '../../../core/enums/app_enums.dart';
import '../../../core/navigation/app_router.dart';
import '../../../core/style/style.dart';
import '../../auth/presentation/session/session_cubit.dart';
import '../domain/return_request.dart';
import 'return_cubits.dart';
import 'widgets/return_tile.dart';

/// Yêu cầu trả hàng: khách thấy yêu cầu của mình; người của cửa hàng / ADMIN thấy yêu cầu gửi tới cửa hàng, mặc định lọc
/// "Chờ duyệt".
@RoutePage()
class ReturnsScreen extends StatelessWidget {
  const ReturnsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final role = getIt<SessionCubit>().session?.role ?? Role.user;
    final storeSide = role.isStoreRole || role.isAdmin;
    return BlocProvider(
      create: (_) => getIt<ReturnsCubit>()
        ..init(storeSide: storeSide, status: storeSide ? ReturnStatus.pending : null)
        ..load(),
      child: _ReturnsView(storeSide: storeSide),
    );
  }
}

class _ReturnsView extends StatelessWidget {
  const _ReturnsView({required this.storeSide});

  final bool storeSide;

  Future<void> _open(BuildContext context, ReturnRequest request) async {
    await context.router.push(ReturnDetailRoute(id: request.id));
    if (context.mounted) context.read<ReturnsCubit>().refresh();
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ReturnsCubit>();
    return AppPage(
      title: storeSide ? 'Yêu cầu trả hàng' : 'Trả hàng của tôi',
      body: Column(
        children: [
          if (storeSide)
            BlocBuilder<ReturnsCubit, PagedState<ReturnRequest>>(
              buildWhen: (a, b) => a.status != b.status,
              builder: (context, _) => SizedBox(
                height: 52,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  children: [
                    for (final status in <ReturnStatus?>[
                      ReturnStatus.pending,
                      ReturnStatus.approved,
                      ReturnStatus.refunded,
                      ReturnStatus.rejected,
                      null,
                    ])
                      Padding(
                        padding: const EdgeInsets.only(right: AppSpacing.xs),
                        child: ChoiceChip(
                          label: Text(status == null ? 'Tất cả' : status.label),
                          selected: cubit.status == status,
                          onSelected: (_) => cubit.filter(() => status),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          Expanded(
            child: BlocBuilder<ReturnsCubit, PagedState<ReturnRequest>>(
              builder: (context, state) => PagedListView<ReturnRequest>(
                state: state,
                onRefresh: cubit.load,
                onLoadMore: cubit.loadMore,
                empty: AppEmptyView(
                  title: storeSide ? 'Không có yêu cầu nào' : 'Bạn chưa gửi yêu cầu trả hàng nào',
                  message: storeSide ? null : 'Mở một đơn đã hoàn thành để gửi yêu cầu trả hàng.',
                  showButton: false,
                ),
                itemBuilder: (context, request) => ReturnTile(
                  request: request,
                  storeSide: storeSide,
                  onTap: () => _open(context, request),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

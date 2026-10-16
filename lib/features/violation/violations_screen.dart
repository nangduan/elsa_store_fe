import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../core/bloc/load_state.dart';
import '../../core/bloc/paged_cubit.dart';
import '../../core/color/app_colors.dart';
import '../../core/color/status_colors.dart';
import '../../core/component/component.dart';
import '../../core/di/injector.dart';
import '../../core/navigation/app_router.dart';
import '../../core/network/paged.dart';
import '../../core/style/style.dart';
import '../../core/utils/formatters.dart';
import '../home/data/models/product_response.dart';
import 'violation_reports.dart';

/// Báo cáo vi phạm cho ADMIN, lọc theo trạng thái (mặc định chờ xử lý); chốt tại chỗ.
@injectable
class ViolationsCubit extends PagedCubit<ViolationReport> {
  ViolationsCubit(this._repository) : super(pageSize: 20);

  final ViolationRepository _repository;
  ViolationStatus? status = ViolationStatus.pending;

  @override
  Future<Paged<ViolationReport>> fetch({required int page, required int size}) =>
      _repository.list(status: status, page: page, size: size);

  Future<void> filter(ViolationStatus? value) {
    status = value;
    return load();
  }

  Future<ActionResult<ViolationReport>> handle(ViolationReport report, ViolationStatus result, String? note) async {
    final action = await runAction(() => _repository.handle(report.id, result, note: note));
    if (action.isSuccess && !isClosed) {
      final updated = action.value!;
      final leaves = status == ViolationStatus.pending;
      emit(state.copyWith(
        // Đang xem "chờ xử lý" thì báo cáo vừa chốt rời danh sách.
        items: leaves
            ? state.items.where((r) => r.id != report.id).toList()
            : [for (final r in state.items) r.id == report.id ? updated : r],
        total: leaves ? state.total - 1 : state.total,
      ));
    }
    return action;
  }
}

@RoutePage()
class ViolationsScreen extends StatelessWidget {
  const ViolationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(create: (_) => getIt<ViolationsCubit>()..load(), child: const _ViolationsView());
  }
}

class _ViolationsView extends StatelessWidget {
  const _ViolationsView();

  Future<void> _handle(BuildContext context, ViolationReport report, ViolationStatus result) async {
    final cubit = context.read<ViolationsCubit>();
    final note = await AppDialogs.sheet<String>(
      context,
      title: result == ViolationStatus.resolved ? 'Đã xử lý báo cáo' : 'Bỏ qua báo cáo',
      builder: (_) => _NoteForm(result: result),
    );
    if (note == null || !context.mounted) return;
    await AppAction.run(
      context,
      () => cubit.handle(report, result, note),
      successMessage: result == ViolationStatus.resolved ? 'Đã đánh dấu đã xử lý' : 'Đã bỏ qua báo cáo',
    );
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ViolationsCubit>();
    return AppPage(
      title: 'Báo cáo vi phạm',
      body: Column(
        children: [
          BlocBuilder<ViolationsCubit, PagedState<ViolationReport>>(
            buildWhen: (a, b) => a.status != b.status,
            builder: (context, _) => SizedBox(
              height: 52,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                children: [
                  for (final status in <ViolationStatus?>[...ViolationStatus.values, null])
                    Padding(
                      padding: const EdgeInsets.only(right: AppSpacing.xs),
                      child: ChoiceChip(
                        label: Text(status?.label ?? 'Tất cả'),
                        selected: cubit.status == status,
                        onSelected: (_) => cubit.filter(status),
                      ),
                    ),
                ],
              ),
            ),
          ),
          Expanded(
            child: BlocBuilder<ViolationsCubit, PagedState<ViolationReport>>(
              builder: (context, state) => PagedListView<ViolationReport>(
                state: state,
                onRefresh: cubit.load,
                onLoadMore: cubit.loadMore,
                empty: AppEmptyView(
                  title: cubit.status == ViolationStatus.pending ? 'Không có báo cáo nào chờ xử lý' : 'Chưa có báo cáo',
                  showButton: false,
                ),
                itemBuilder: (context, report) => ViolationCard(
                  report: report,
                  onResolve: () => _handle(context, report, ViolationStatus.resolved),
                  onDismiss: () => _handle(context, report, ViolationStatus.dismissed),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Một báo cáo: sản phẩm, cửa hàng, lý do, ghi chú của khách; còn chờ thì có nút chốt và mở hồ sơ cửa hàng.
class ViolationCard extends StatelessWidget {
  const ViolationCard({super.key, required this.report, this.onResolve, this.onDismiss});

  final ViolationReport report;
  final VoidCallback? onResolve;
  final VoidCallback? onDismiss;

  @override
  Widget build(BuildContext context) {
    final r = report;
    final tone = switch (r.status) {
      ViolationStatus.pending => StatusTone.warning,
      ViolationStatus.resolved => StatusTone.success,
      ViolationStatus.dismissed => StatusTone.neutral,
    };
    return AppCard(
      onTap: () => context.router.push(ProductDetailFullRoute(product: ProductResponse(id: r.productId))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              NetworkThumb(path: r.productImageUrl, size: 44),
              const Gap(AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(r.productName, style: AppTextStyles.bodyStrong, maxLines: 1, overflow: TextOverflow.ellipsis),
                    Text(
                      [r.storeName ?? 'Cửa hàng', if (r.storeSuspended) 'đang bị đình chỉ'].join(' · '),
                      style: AppTextStyles.caption,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              StatusBadge(label: r.status.label, tone: tone),
            ],
          ),
          const Gap(AppSpacing.xs),
          Text(r.reason.label, style: AppTextStyles.bodyMedium.colored(AppColors.danger)),
          if ((r.note ?? '').isNotEmpty) Text('"${r.note}"', style: AppTextStyles.bodySmall),
          Text(
            [
              r.reporterName ?? 'Khách hàng',
              if (r.createdAt != null) Fmt.dateTime(r.createdAt),
              if (r.isPending && r.pendingForProduct > 1) '${r.pendingForProduct} báo cáo đang chờ về sản phẩm này',
            ].join(' · '),
            style: AppTextStyles.caption,
          ),
          if ((r.adminNote ?? '').isNotEmpty) ...[
            const Gap(AppSpacing.xxs),
            Text('Ghi chú xử lý: ${r.adminNote}', style: AppTextStyles.caption.colored(AppColors.inkSecondary)),
          ],
          if (r.isPending) ...[
            const Gap(AppSpacing.xs),
            Wrap(
              alignment: WrapAlignment.end,
              spacing: AppSpacing.xs,
              children: [
                if (r.storeId != null)
                  AppButton.text(
                    label: 'Hồ sơ cửa hàng',
                    icon: Icons.storefront_outlined,
                    onPressed: () => context.router.push(StoreApprovalDetailRoute(id: r.storeId!)),
                  ),
                AppButton.text(label: 'Bỏ qua', onPressed: onDismiss),
                AppButton.text(label: 'Đã xử lý', icon: Icons.check_rounded, onPressed: onResolve),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _NoteForm extends StatefulWidget {
  const _NoteForm({required this.result});

  final ViolationStatus result;

  @override
  State<_NoteForm> createState() => _NoteFormState();
}

class _NoteFormState extends State<_NoteForm> {
  final _note = TextEditingController();

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final resolved = widget.result == ViolationStatus.resolved;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppTextField(
          label: 'Ghi chú gửi người báo cáo (không bắt buộc)',
          hint: resolved ? 'Ví dụ: Đã ẩn sản phẩm, nhắc nhở cửa hàng' : 'Ví dụ: Ảnh đúng với sản phẩm thật',
          controller: _note,
          maxLines: 3,
          maxLength: 500,
          autofocus: true,
        ),
        const Gap(AppSpacing.sm),
        AppButton(
          label: resolved ? 'Đánh dấu đã xử lý' : 'Bỏ qua báo cáo',
          expand: true,
          onPressed: () => Navigator.of(context).pop(_note.text.trim()),
        ),
      ],
    );
  }
}

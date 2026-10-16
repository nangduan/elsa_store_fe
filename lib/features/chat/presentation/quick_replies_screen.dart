import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../core/bloc/load_state.dart';
import '../../../core/color/app_colors.dart';
import '../../../core/component/component.dart';
import '../../../core/di/injector.dart';
import '../../../core/navigation/app_router.dart';
import '../../../core/style/style.dart';
import '../../../core/text/text.dart';
import '../quick_replies.dart';

@injectable
class QuickRepliesCubit extends LoadCubit<List<QuickReply>> {
  QuickRepliesCubit(this._repository);

  final QuickReplyRepository _repository;

  @override
  Future<void> load() => guard(_repository.list);

  Future<ActionResult<QuickReply>> save({int? id, required String title, required String content}) async {
    final result = await runAction(() => _repository.save(id: id, title: title, content: content));
    if (result.isSuccess && !isClosed) {
      final saved = result.value!;
      final items = state.data ?? const <QuickReply>[];
      emit(state.toSuccess(id == null ? [...items, saved] : [for (final r in items) r.id == id ? saved : r]));
    }
    return result;
  }

  Future<ActionResult<void>> delete(QuickReply reply) async {
    final result = await runAction(() => _repository.delete(reply.id));
    if (result.isSuccess && !isClosed) {
      emit(state.toSuccess([for (final r in state.data ?? const <QuickReply>[]) if (r.id != reply.id) r]));
    }
    return result;
  }
}

/// Quản lý câu trả lời nhanh của cửa hàng (chủ, quản lý, nhân viên dùng chung).
@RoutePage()
class QuickRepliesScreen extends StatelessWidget {
  const QuickRepliesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(create: (_) => getIt<QuickRepliesCubit>()..load(), child: const _QuickRepliesView());
  }
}

class _QuickRepliesView extends StatelessWidget {
  const _QuickRepliesView();

  Future<void> _edit(BuildContext context, [QuickReply? reply]) async {
    final cubit = context.read<QuickRepliesCubit>();
    final draft = await AppDialogs.sheet<(String, String)>(
      context,
      title: reply == null ? 'Thêm câu trả lời nhanh' : 'Sửa câu trả lời nhanh',
      builder: (_) => _QuickReplyForm(reply: reply),
    );
    if (draft == null || !context.mounted) return;
    await AppAction.run(
      context,
      () => cubit.save(id: reply?.id, title: draft.$1, content: draft.$2),
      successMessage: reply == null ? 'Đã thêm' : 'Đã lưu',
    );
  }

  Future<void> _delete(BuildContext context, QuickReply reply) async {
    final cubit = context.read<QuickRepliesCubit>();
    final ok = await AppDialogs.confirm(
      context,
      title: 'Xoá "${reply.title}"?',
      message: 'Mọi người của cửa hàng sẽ không dùng được mẫu này nữa.',
      confirmLabel: AppStrings.delete,
      destructive: true,
    );
    if (ok && context.mounted) await AppAction.run(context, () => cubit.delete(reply), successMessage: 'Đã xoá');
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<QuickRepliesCubit>();
    return BlocBuilder<QuickRepliesCubit, LoadState<List<QuickReply>>>(
      builder: (context, state) {
        final full = (state.data?.length ?? 0) >= maxQuickReplies;
        return AppPage(
          title: 'Câu trả lời nhanh',
          bottomBar: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: AppButton(
                label: full ? 'Đã đủ $maxQuickReplies mẫu' : 'Thêm câu trả lời nhanh',
                icon: Icons.add_rounded,
                expand: true,
                onPressed: full || state.data == null ? null : () => _edit(context),
              ),
            ),
          ),
          body: LoadStateView<List<QuickReply>>(
            state: state,
            onRetry: cubit.load,
            isEmpty: (items) => items.isEmpty,
            empty: const AppEmptyView(
              title: 'Chưa có câu trả lời nhanh',
              message: 'Lưu những câu hay dùng (chào khách, phí giao, đổi trả…) để chèn nhanh khi nhắn tin.',
              showButton: false,
            ),
            builder: (context, items) => ListView.separated(
              padding: AppSpacing.page,
              itemCount: items.length,
              separatorBuilder: (_, __) => const Gap(AppSpacing.xs),
              itemBuilder: (context, index) {
                final reply = items[index];
                return AppCard(
                  onTap: () => _edit(context, reply),
                  child: Row(
                    children: [
                      const Icon(Icons.bolt_rounded, color: AppColors.warning),
                      const Gap(AppSpacing.sm),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(reply.title, style: AppTextStyles.bodyStrong),
                            Text(reply.content, style: AppTextStyles.bodySmall, maxLines: 2, overflow: TextOverflow.ellipsis),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Xoá ${reply.title}',
                        icon: const Icon(Icons.delete_outline_rounded, color: AppColors.inkTertiary),
                        onPressed: () => _delete(context, reply),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }
}

class _QuickReplyForm extends StatefulWidget {
  const _QuickReplyForm({this.reply});

  final QuickReply? reply;

  @override
  State<_QuickReplyForm> createState() => _QuickReplyFormState();
}

class _QuickReplyFormState extends State<_QuickReplyForm> {
  late final _title = TextEditingController(text: widget.reply?.title);
  late final _content = TextEditingController(text: widget.reply?.content);

  @override
  void dispose() {
    _title.dispose();
    _content.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppTextField(label: 'Tên gợi nhớ', hint: 'Ví dụ: Chào khách', controller: _title, maxLength: 60, autofocus: true),
        const Gap(AppSpacing.sm),
        AppTextField(label: 'Nội dung tin nhắn', controller: _content, maxLines: 4, maxLength: 1000),
        const Gap(AppSpacing.sm),
        ListenableBuilder(
          listenable: Listenable.merge([_title, _content]),
          builder: (context, _) => AppButton(
            label: 'Lưu',
            expand: true,
            onPressed: _title.text.trim().isEmpty || _content.text.trim().isEmpty
                ? null
                : () => Navigator.of(context).pop((_title.text.trim(), _content.text.trim())),
          ),
        ),
      ],
    );
  }
}

/// Bảng chọn câu trả lời nhanh trong ô soạn tin của cửa hàng; chọn thì trả nội dung để chèn.
class QuickReplyPicker extends StatelessWidget {
  const QuickReplyPicker({super.key});

  static Future<String?> show(BuildContext context) =>
      AppDialogs.sheet<String>(context, title: 'Câu trả lời nhanh', builder: (_) => const QuickReplyPicker());

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<QuickReply>>(
      future: getIt<QuickReplyRepository>().list(),
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const SizedBox(height: 120, child: Center(child: CircularProgressIndicator(strokeWidth: 2)));
        }
        final items = snapshot.data ?? const <QuickReply>[];
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (snapshot.hasError)
              Text('Không tải được câu trả lời nhanh.', style: AppTextStyles.bodySmall)
            else if (items.isEmpty)
              Text('Chưa có mẫu nào. Thêm những câu hay dùng để chèn nhanh khi nhắn.', style: AppTextStyles.bodySmall),
            ConstrainedBox(
              constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.5),
              child: ListView(
                shrinkWrap: true,
                children: [
                  for (final reply in items)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.bolt_rounded, color: AppColors.warning),
                      title: Text(reply.title),
                      subtitle: Text(reply.content, maxLines: 2, overflow: TextOverflow.ellipsis),
                      onTap: () => Navigator.of(context).pop(reply.content),
                    ),
                ],
              ),
            ),
            AppButton.text(
              label: 'Quản lý câu trả lời nhanh',
              icon: Icons.tune_rounded,
              onPressed: () {
                Navigator.of(context).pop();
                context.router.push(const QuickRepliesRoute());
              },
            ),
          ],
        );
      },
    );
  }
}

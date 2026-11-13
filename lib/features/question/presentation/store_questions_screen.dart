import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/bloc/paged_cubit.dart';
import '../../../core/component/component.dart';
import '../../../core/di/injector.dart';
import '../../../core/style/style.dart';
import '../../ai/domain/usecases/ai_usecases.dart';
import '../domain/question.dart';
import 'question_cubits.dart';
import 'widgets/question_tile.dart';

/// Câu hỏi của khách về sản phẩm của cửa hàng: mặc định chỉ câu chưa trả lời; chủ, quản lý, nhân viên đều trả lời và gỡ
/// được câu hỏi không phù hợp.
@RoutePage()
class StoreQuestionsScreen extends StatelessWidget {
  const StoreQuestionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(create: (_) => getIt<StoreQuestionsCubit>()..load(), child: const _StoreQuestionsView());
  }
}

class _StoreQuestionsView extends StatelessWidget {
  const _StoreQuestionsView();

  Future<void> _answer(BuildContext context, Question question) async {
    final cubit = context.read<StoreQuestionsCubit>();
    final text = await AppDialogs.sheet<String>(
      context,
      title: question.answered ? 'Sửa câu trả lời' : 'Trả lời câu hỏi',
      builder: (_) => QuestionTextForm(
        label: 'Câu trả lời (khách và mọi người đều thấy)',
        buttonLabel: 'Gửi câu trả lời',
        maxLength: 1000,
        initial: question.answer ?? '',
        onSuggest: () => getIt<SuggestQuestionAnswer>()(question.id),
      ),
    );
    if (text == null || !context.mounted) return;
    await AppAction.run(context, () => cubit.answer(question, text), successMessage: 'Đã gửi câu trả lời');
  }

  Future<void> _remove(BuildContext context, Question question) async {
    final cubit = context.read<StoreQuestionsCubit>();
    final ok = await AppDialogs.confirm(
      context,
      title: 'Gỡ câu hỏi?',
      message: 'Dùng cho câu hỏi spam hoặc không liên quan. Câu hỏi sẽ bị xoá khỏi sản phẩm.',
      confirmLabel: 'Gỡ',
      destructive: true,
    );
    if (ok && context.mounted) await AppAction.run(context, () => cubit.remove(question), successMessage: 'Đã gỡ câu hỏi');
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<StoreQuestionsCubit>();
    return AppPage(
      title: 'Câu hỏi của khách',
      body: Column(
        children: [
          BlocBuilder<StoreQuestionsCubit, PagedState<Question>>(
            buildWhen: (a, b) => a.status != b.status,
            builder: (context, _) => Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Row(
                children: [
                  ChoiceChip(
                    label: const Text('Chưa trả lời'),
                    selected: cubit.unanswered,
                    onSelected: (_) => cubit.filter(unanswered: true),
                  ),
                  const Gap(AppSpacing.xs),
                  ChoiceChip(
                    label: const Text('Tất cả'),
                    selected: !cubit.unanswered,
                    onSelected: (_) => cubit.filter(unanswered: false),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: BlocBuilder<StoreQuestionsCubit, PagedState<Question>>(
              builder: (context, state) => PagedListView<Question>(
                state: state,
                onRefresh: cubit.load,
                onLoadMore: cubit.loadMore,
                empty: AppEmptyView(
                  title: cubit.unanswered ? 'Không còn câu hỏi nào chờ trả lời' : 'Chưa có câu hỏi',
                  showButton: false,
                ),
                itemBuilder: (context, question) => AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      QuestionTile(question: question, showProduct: true),
                      const Gap(AppSpacing.xs),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          AppButton.text(
                            label: 'Gỡ',
                            icon: Icons.delete_outline_rounded,
                            onPressed: () => _remove(context, question),
                          ),
                          AppButton.text(
                            label: question.answered ? 'Sửa câu trả lời' : 'Trả lời',
                            icon: Icons.reply_rounded,
                            onPressed: () => _answer(context, question),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

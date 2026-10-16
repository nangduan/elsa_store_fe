import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/bloc/paged_cubit.dart';
import '../../../core/component/component.dart';
import '../../../core/di/injector.dart';
import '../../../core/style/style.dart';
import '../domain/question.dart';
import 'product_questions_section.dart';
import 'question_cubits.dart';
import 'widgets/question_tile.dart';

/// Mọi câu hỏi đã được trả lời của một sản phẩm (và câu của chính khách), có nút đặt câu hỏi.
@RoutePage()
class ProductQuestionsScreen extends StatelessWidget {
  const ProductQuestionsScreen({super.key, required this.productId, this.productName});

  final int productId;
  final String? productName;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<ProductQuestionsCubit>().init(productId)..load(),
      child: Builder(
        builder: (context) {
          final cubit = context.read<ProductQuestionsCubit>();
          return AppPage(
            title: productName == null ? 'Hỏi đáp' : 'Hỏi đáp · $productName',
            body: Column(
              children: [
                Expanded(
                  child: BlocBuilder<ProductQuestionsCubit, PagedState<Question>>(
                    builder: (context, state) => PagedListView<Question>(
                      state: state,
                      onRefresh: cubit.load,
                      onLoadMore: cubit.loadMore,
                      empty: const AppEmptyView(
                        title: 'Chưa có câu hỏi nào',
                        message: 'Đặt câu hỏi để cửa hàng tư vấn cho bạn.',
                        showButton: false,
                      ),
                      itemBuilder: (context, question) => AppCard(
                        child: QuestionTile(question: question, trailing: deleteQuestionButton(context, cubit, question)),
                      ),
                    ),
                  ),
                ),
                if (canAskQuestions)
                  SafeArea(
                    top: false,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, AppSpacing.sm),
                      child: AppButton(
                        label: 'Đặt câu hỏi',
                        icon: Icons.help_outline_rounded,
                        expand: true,
                        onPressed: () => askQuestion(context, cubit, productName: productName),
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

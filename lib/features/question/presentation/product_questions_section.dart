import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/bloc/load_state.dart';
import '../../../core/bloc/paged_cubit.dart';
import '../../../core/color/app_colors.dart';
import '../../../core/component/component.dart';
import '../../../core/di/injector.dart';
import '../../../core/enums/app_enums.dart';
import '../../../core/navigation/app_router.dart';
import '../../../core/style/style.dart';
import '../../../core/text/text.dart';
import '../../auth/presentation/session/session_cubit.dart';
import '../domain/question.dart';
import 'question_cubits.dart';
import 'widgets/question_tile.dart';

/// Khách vãng lai được mời đăng nhập; tài khoản cửa hàng / ADMIN không đặt câu hỏi.
bool get canAskQuestions {
  final session = getIt<SessionCubit>().session;
  return session == null || session.role.isCustomer;
}

/// Mở ô đặt câu hỏi (chưa đăng nhập thì mở màn đăng nhập) rồi gửi qua [cubit].
Future<void> askQuestion(BuildContext context, ProductQuestionsCubit cubit, {String? productName}) async {
  if (getIt<SessionCubit>().session == null) {
    await context.router.push(LoginRoute());
    return;
  }
  final text = await AppDialogs.sheet<String>(
    context,
    title: 'Đặt câu hỏi',
    builder: (_) => QuestionTextForm(
      label: productName == null ? 'Câu hỏi của bạn' : 'Câu hỏi về $productName',
      hint: 'Ví dụ: Giày có size 45 không?',
      buttonLabel: 'Gửi câu hỏi',
      maxLength: 500,
    ),
  );
  if (text == null || !context.mounted) return;
  await AppAction.run(context, () => cubit.ask(text), successMessage: 'Đã gửi câu hỏi — cửa hàng sẽ trả lời sớm');
}

/// Xoá câu hỏi của chính khách (hỏi lại trước khi xoá).
Future<void> deleteQuestion(BuildContext context, ProductQuestionsCubit cubit, Question question) async {
  final ok = await AppDialogs.confirm(
    context,
    title: 'Xoá câu hỏi?',
    message: 'Câu hỏi (và câu trả lời nếu có) sẽ bị xoá khỏi sản phẩm.',
    confirmLabel: AppStrings.delete,
    destructive: true,
  );
  if (ok && context.mounted) await AppAction.run(context, () => cubit.delete(question), successMessage: 'Đã xoá câu hỏi');
}

Widget? deleteQuestionButton(BuildContext context, ProductQuestionsCubit cubit, Question question) => question.mine
    ? IconButton(
        tooltip: 'Xoá câu hỏi',
        icon: const Icon(Icons.delete_outline_rounded, color: AppColors.inkTertiary),
        onPressed: () => deleteQuestion(context, cubit, question),
      )
    : null;

/// Phần "Hỏi đáp" ở trang sản phẩm: 3 câu mới nhất, nút đặt câu hỏi và xem tất cả.
class ProductQuestionsSection extends StatelessWidget {
  const ProductQuestionsSection({super.key, required this.productId, this.productName});

  final int productId;
  final String? productName;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<ProductQuestionsCubit>().init(productId)..load(),
      child: BlocBuilder<ProductQuestionsCubit, PagedState<Question>>(
        builder: (context, state) {
          if (state.status != ViewStatus.success) return const SizedBox.shrink();
          final cubit = context.read<ProductQuestionsCubit>();
          return Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, AppSpacing.xl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Divider(height: AppSpacing.xl),
                Row(
                  children: [
                    Expanded(child: Text('Hỏi đáp (${state.total})', style: AppTextStyles.subtitle)),
                    if (state.total > 3)
                      AppButton.text(
                        label: 'Xem tất cả',
                        onPressed: () async {
                          await context.router.push(ProductQuestionsRoute(productId: productId, productName: productName));
                          if (context.mounted) await cubit.refresh();
                        },
                      ),
                  ],
                ),
                if (state.items.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                    child: Text('Chưa có câu hỏi nào. Bạn băn khoăn điều gì về sản phẩm?', style: AppTextStyles.bodySmall),
                  ),
                for (final question in state.items.take(3)) ...[
                  const Gap(AppSpacing.sm),
                  QuestionTile(question: question, trailing: deleteQuestionButton(context, cubit, question)),
                ],
                if (canAskQuestions) ...[
                  const Gap(AppSpacing.sm),
                  AppButton.secondary(
                    label: 'Đặt câu hỏi',
                    icon: Icons.help_outline_rounded,
                    expand: true,
                    onPressed: () => askQuestion(context, cubit, productName: productName),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

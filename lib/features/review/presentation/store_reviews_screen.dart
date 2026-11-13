import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/bloc/paged_cubit.dart';
import '../../../core/component/component.dart';
import '../../../core/di/injector.dart';
import '../../../core/style/style.dart';
import '../../ai/domain/entities/ai.dart';
import '../../ai/domain/usecases/ai_usecases.dart';
import '../../ai/presentation/ai_draft_button.dart';
import '../domain/review.dart';
import 'review_cubits.dart';
import 'widgets/review_tile.dart';

/// Đánh giá của khách về sản phẩm của cửa hàng: mặc định chỉ những đánh giá chưa trả lời; chủ, quản lý, nhân viên đều trả
/// lời được.
@RoutePage()
class StoreReviewsScreen extends StatelessWidget {
  const StoreReviewsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(create: (_) => getIt<StoreReviewsCubit>()..load(), child: const _StoreReviewsView());
  }
}

class _StoreReviewsView extends StatelessWidget {
  const _StoreReviewsView();

  Future<void> _reply(BuildContext context, Review review) async {
    final cubit = context.read<StoreReviewsCubit>();
    final text = await AppDialogs.sheet<String>(
      context,
      title: review.replied ? 'Sửa phản hồi' : 'Trả lời đánh giá',
      builder: (_) => ReviewReplyForm(
        initial: review.storeReply ?? '',
        onSuggest: () => getIt<SuggestReviewReply>()(review.id),
      ),
    );
    if (text == null || !context.mounted) return;
    await AppAction.run(context, () => cubit.reply(review, text), successMessage: 'Đã gửi phản hồi');
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<StoreReviewsCubit>();
    return AppPage(
      title: 'Đánh giá của khách',
      body: Column(
        children: [
          BlocBuilder<StoreReviewsCubit, PagedState<Review>>(
            buildWhen: (a, b) => a.status != b.status,
            builder: (context, _) => SizedBox(
              height: 52,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                children: [
                  Padding(
                    padding: const EdgeInsets.only(right: AppSpacing.xs),
                    child: ChoiceChip(
                      label: const Text('Chưa trả lời'),
                      selected: cubit.unreplied,
                      onSelected: (_) => cubit.filter(unreplied: !cubit.unreplied),
                    ),
                  ),
                  for (final stars in <int?>[null, 5, 4, 3, 2, 1])
                    Padding(
                      padding: const EdgeInsets.only(right: AppSpacing.xs),
                      child: ChoiceChip(
                        label: Text(stars == null ? 'Mọi số sao' : '$stars sao'),
                        selected: cubit.rating == stars,
                        onSelected: (_) => cubit.filter(rating: () => stars),
                      ),
                    ),
                ],
              ),
            ),
          ),
          Expanded(
            child: BlocBuilder<StoreReviewsCubit, PagedState<Review>>(
              builder: (context, state) => PagedListView<Review>(
                state: state,
                onRefresh: cubit.load,
                onLoadMore: cubit.loadMore,
                empty: AppEmptyView(
                  title: cubit.unreplied ? 'Không còn đánh giá nào chờ trả lời' : 'Chưa có đánh giá',
                  showButton: false,
                ),
                itemBuilder: (context, review) => AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ReviewTile(review: review, showProduct: true),
                      const Gap(AppSpacing.xs),
                      Align(
                        alignment: Alignment.centerRight,
                        child: AppButton.text(
                          label: review.replied ? 'Sửa phản hồi' : 'Trả lời',
                          icon: Icons.reply_rounded,
                          onPressed: () => _reply(context, review),
                        ),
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

/// Ô phản hồi đánh giá kèm nút "Gợi ý bằng AI" ([onSuggest]) điền bản nháp vào ô.
@visibleForTesting
class ReviewReplyForm extends StatefulWidget {
  const ReviewReplyForm({super.key, required this.initial, this.onSuggest});

  final String initial;
  final Future<AiDraft> Function()? onSuggest;

  @override
  State<ReviewReplyForm> createState() => _ReviewReplyFormState();
}

class _ReviewReplyFormState extends State<ReviewReplyForm> {
  late final _text = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppTextField(
          label: 'Phản hồi (khách và mọi người đều thấy)',
          controller: _text,
          maxLines: 4,
          maxLength: 1000,
          autofocus: true,
        ),
        if (widget.onSuggest != null)
          AiDraftButton(controller: _text, request: (_) => widget.onSuggest!()),
        const Gap(AppSpacing.sm),
        ValueListenableBuilder<TextEditingValue>(
          valueListenable: _text,
          builder: (context, value, _) => AppButton(
            label: 'Gửi phản hồi',
            icon: Icons.send_rounded,
            expand: true,
            onPressed: value.text.trim().isEmpty ? null : () => Navigator.of(context).pop(value.text.trim()),
          ),
        ),
      ],
    );
  }
}

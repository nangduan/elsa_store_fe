import 'package:flutter/material.dart';

import '../../../../core/color/app_colors.dart';
import '../../../../core/component/component.dart';
import '../../../../core/style/style.dart';
import '../../../../core/utils/formatters.dart';
import '../../../ai/domain/entities/ai.dart';
import '../../../ai/presentation/ai_draft_button.dart';
import '../../domain/question.dart';

/// Một câu hỏi: người hỏi (đã che tên), nội dung, câu trả lời của cửa hàng hoặc nhãn "Chờ cửa hàng trả lời".
class QuestionTile extends StatelessWidget {
  const QuestionTile({super.key, required this.question, this.showProduct = false, this.trailing});

  final Question question;

  /// Màn của cửa hàng: hiện tên sản phẩm được hỏi.
  final bool showProduct;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final q = question;
    final asker = q.mine ? 'Bạn' : (q.askerName ?? 'Khách hàng');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showProduct && q.productName != null) ...[
          Row(
            children: [
              NetworkThumb(path: q.productImageUrl, size: 32),
              const Gap(AppSpacing.xs),
              Expanded(child: Text(q.productName!, style: AppTextStyles.bodyStrong, maxLines: 1, overflow: TextOverflow.ellipsis)),
            ],
          ),
          const Gap(AppSpacing.xs),
        ],
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppAvatar(name: q.askerName ?? '?', size: 28, imageUrl: q.askerAvatarUrl),
            const Gap(AppSpacing.xs),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(q.question, style: AppTextStyles.bodyMedium),
                  const Gap(2),
                  Text([asker, if (q.createdAt != null) Fmt.date(q.createdAt)].join(' · '), style: AppTextStyles.caption),
                ],
              ),
            ),
            if (trailing != null) trailing!,
          ],
        ),
        const Gap(AppSpacing.xs),
        if (q.answered)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppSpacing.sm),
            decoration: BoxDecoration(color: AppColors.surfaceSunk, borderRadius: AppRadius.smAll),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Phản hồi từ ${q.storeName ?? 'cửa hàng'}', style: AppTextStyles.caption.colored(AppColors.primary)),
                const Gap(2),
                Text(q.answer!, style: AppTextStyles.bodySmall),
              ],
            ),
          )
        else
          Text('Chờ cửa hàng trả lời', style: AppTextStyles.caption.colored(AppColors.warning)),
      ],
    );
  }
}

/// Ô nhập một đoạn chữ trong bottom sheet (đặt câu hỏi, trả lời); bấm nút thì trả chuỗi đã cắt khoảng trắng.
class QuestionTextForm extends StatefulWidget {
  const QuestionTextForm({
    super.key,
    required this.label,
    required this.buttonLabel,
    required this.maxLength,
    this.initial = '',
    this.hint,
    this.onSuggest,
  });

  final String label;
  final String buttonLabel;
  final int maxLength;
  final String initial;
  final String? hint;

  /// Có thì hiện nút "Gợi ý bằng AI" điền bản nháp vào ô (phía cửa hàng).
  final Future<AiDraft> Function()? onSuggest;

  @override
  State<QuestionTextForm> createState() => _QuestionTextFormState();
}

class _QuestionTextFormState extends State<QuestionTextForm> {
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
          label: widget.label,
          hint: widget.hint,
          controller: _text,
          maxLines: 4,
          maxLength: widget.maxLength,
          autofocus: true,
        ),
        if (widget.onSuggest != null)
          AiDraftButton(controller: _text, request: (_) => widget.onSuggest!()),
        const Gap(AppSpacing.sm),
        ValueListenableBuilder<TextEditingValue>(
          valueListenable: _text,
          builder: (context, value, _) => AppButton(
            label: widget.buttonLabel,
            icon: Icons.send_rounded,
            expand: true,
            onPressed: value.text.trim().isEmpty ? null : () => Navigator.of(context).pop(value.text.trim()),
          ),
        ),
      ],
    );
  }
}

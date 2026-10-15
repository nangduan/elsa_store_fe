import 'package:flutter/material.dart';

import '../../../../core/component/component.dart';
import '../../../../core/style/style.dart';
import '../../domain/review.dart';
import 'stars.dart';

/// Kết quả form: số sao và nhận xét.
typedef ReviewDraft = ({int rating, String comment});

/// Chấm sao và viết nhận xét; [existing] = đánh giá cũ của khách (viết lại là sửa).
class ReviewFormSheet extends StatefulWidget {
  const ReviewFormSheet({super.key, this.productName, this.existing});

  final String? productName;
  final Review? existing;

  static Future<ReviewDraft?> show(BuildContext context, {String? productName, Review? existing}) =>
      AppDialogs.sheet<ReviewDraft>(
        context,
        title: existing == null ? 'Đánh giá sản phẩm' : 'Sửa đánh giá',
        builder: (_) => ReviewFormSheet(productName: productName, existing: existing),
      );

  @override
  State<ReviewFormSheet> createState() => _ReviewFormSheetState();
}

class _ReviewFormSheetState extends State<ReviewFormSheet> {
  late int _rating = widget.existing?.rating ?? 0;
  late final _comment = TextEditingController(text: widget.existing?.comment ?? '');

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.productName != null)
          Text(widget.productName!, style: AppTextStyles.bodyStrong, textAlign: TextAlign.center),
        const Gap(AppSpacing.xs),
        StarPicker(value: _rating, onChanged: (v) => setState(() => _rating = v)),
        const Gap(AppSpacing.md),
        AppTextField(
          label: 'Nhận xét (không bắt buộc)',
          hint: 'Chất lượng, kích cỡ, màu sắc có đúng mô tả không?',
          controller: _comment,
          maxLines: 4,
          maxLength: 1000,
        ),
        const Gap(AppSpacing.sm),
        AppButton(
          label: widget.existing == null ? 'Gửi đánh giá' : 'Lưu đánh giá',
          icon: Icons.send_rounded,
          expand: true,
          onPressed: _rating == 0 ? null : () => Navigator.of(context).pop((rating: _rating, comment: _comment.text)),
        ),
      ],
    );
  }
}

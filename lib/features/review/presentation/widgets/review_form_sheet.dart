import 'package:flutter/material.dart';

import '../../../../core/color/app_colors.dart';
import '../../../../core/color/status_colors.dart';
import '../../../../core/component/component.dart';
import '../../../../core/di/injector.dart';
import '../../../../core/style/style.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/utils/image_file_picker.dart';
import '../../domain/review.dart';
import 'stars.dart';

/// Kết quả form: số sao, nhận xét, ảnh cũ giữ lại và ảnh mới chọn.
class ReviewDraft {
  const ReviewDraft({
    required this.rating,
    required this.comment,
    this.removed = const [],
    this.added = const [],
  });

  final int rating;
  final String comment;

  /// Ảnh cũ khách bỏ đi.
  final List<String> removed;

  /// Ảnh mới chọn trên máy.
  final List<PickedImage> added;

  Future<Review> submitTo(ReviewRepository repository, int productId) => repository.submit(
        productId,
        rating: rating,
        comment: comment,
        removeImages: removed,
        addImages: added,
      );
}

/// Chấm sao, viết nhận xét, đính kèm tối đa 5 ảnh; [existing] = đánh giá cũ của khách (viết lại là sửa).
class ReviewFormSheet extends StatefulWidget {
  const ReviewFormSheet({super.key, this.productName, this.existing, this.rewardCoins = 0});

  final String? productName;
  final Review? existing;

  /// Xu còn nhận được (BE tính): hiện lời mời "Đánh giá nhận +N xu".
  final int rewardCoins;

  static Future<ReviewDraft?> show(BuildContext context, {String? productName, Review? existing, int rewardCoins = 0}) =>
      AppDialogs.sheet<ReviewDraft>(
        context,
        title: existing == null ? 'Đánh giá sản phẩm' : 'Sửa đánh giá',
        builder: (_) => ReviewFormSheet(productName: productName, existing: existing, rewardCoins: rewardCoins),
      );

  /// Lời cảm ơn sau khi gửi, kèm số xu vừa nhận.
  static String thanks(Review review, {required bool edited}) {
    final base = edited ? 'Đã lưu đánh giá' : 'Cảm ơn bạn đã đánh giá!';
    return review.rewardCoins > 0 ? '$base +${Fmt.number(review.rewardCoins)} xu' : base;
  }

  @override
  State<ReviewFormSheet> createState() => _ReviewFormSheetState();
}

class _ReviewFormSheetState extends State<ReviewFormSheet> {
  late int _rating = widget.existing?.rating ?? 0;
  late final _comment = TextEditingController(text: widget.existing?.comment ?? '');
  late final List<String> _kept = [...?widget.existing?.images];
  final List<PickedImage> _added = [];

  int get _count => _kept.length + _added.length;

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  Future<void> _pick() async {
    final picked = await getIt<ImageFilePicker>().pick();
    if (picked.isEmpty || !mounted) return;
    final fitting = picked.where((image) => !image.tooLarge).toList();
    final room = maxReviewImages - _count;
    final skipped = picked.length - fitting.length + (fitting.length > room ? fitting.length - room : 0);
    setState(() => _added.addAll(fitting.take(room)));
    if (skipped > 0) {
      AppToast.info(context, 'Bỏ qua $skipped ảnh (quá 5MB hoặc vượt $maxReviewImages ảnh)');
    }
  }

  void _submit() {
    final existing = widget.existing?.images ?? const <String>[];
    Navigator.of(context).pop(ReviewDraft(
      rating: _rating,
      comment: _comment.text,
      removed: existing.where((url) => !_kept.contains(url)).toList(),
      added: List.of(_added),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.productName != null)
          Text(widget.productName!, style: AppTextStyles.bodyStrong, textAlign: TextAlign.center),
        if (widget.rewardCoins > 0) ...[
          const Gap(AppSpacing.xs),
          NoticeBanner(
            text: 'Đánh giá nhận thêm xu: tổng cộng +${Fmt.number(widget.rewardCoins)} xu khi đánh giá kèm ảnh thực tế',
            icon: Icons.monetization_on_outlined,
            tone: StatusTone.warning,
          ),
        ],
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
        const Gap(AppSpacing.xs),
        Text('Ảnh thực tế ($_count/$maxReviewImages)', style: AppTextStyles.captionStrong),
        const Gap(AppSpacing.xs),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: [
            for (final url in _kept)
              _Thumb(
                image: NetworkThumb(path: url, size: 64),
                onRemove: () => setState(() => _kept.remove(url)),
              ),
            for (final image in _added)
              _Thumb(
                image: ClipRRect(
                  borderRadius: AppRadius.smAll,
                  child: Image.memory(image.bytes, width: 64, height: 64, fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => NetworkThumb(path: null, size: 64)),
                ),
                onRemove: () => setState(() => _added.remove(image)),
              ),
            if (_count < maxReviewImages)
              Tooltip(
                message: 'Thêm ảnh',
                child: InkWell(
                  borderRadius: AppRadius.smAll,
                  onTap: _pick,
                  child: Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      borderRadius: AppRadius.smAll,
                      border: Border.all(color: AppColors.line),
                    ),
                    child: const Icon(Icons.add_a_photo_outlined, color: AppColors.inkSecondary),
                  ),
                ),
              ),
          ],
        ),
        const Gap(AppSpacing.md),
        AppButton(
          label: widget.existing == null ? 'Gửi đánh giá' : 'Lưu đánh giá',
          icon: Icons.send_rounded,
          expand: true,
          onPressed: _rating == 0 ? null : _submit,
        ),
      ],
    );
  }
}

/// Ảnh thu nhỏ có nút gỡ ở góc.
class _Thumb extends StatelessWidget {
  const _Thumb({required this.image, required this.onRemove});

  final Widget image;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        image,
        Positioned(
          top: -6,
          right: -6,
          child: Material(
            color: AppColors.ink,
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onRemove,
              child: const Padding(
                padding: EdgeInsets.all(3),
                child: Icon(Icons.close_rounded, size: 14, color: AppColors.onPrimary, semanticLabel: 'Bỏ ảnh'),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

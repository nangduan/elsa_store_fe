import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../../../core/color/app_colors.dart';
import '../../../../core/component/component.dart';
import '../../../../core/enums/app_enums.dart';
import '../../../../core/style/style.dart';
import '../../../../core/text/ai_strings.dart';
import '../../../../core/text/chat_strings.dart';
import '../../../../core/utils/formatters.dart';
import '../../domain/entities/chat.dart';
import '../widgets/chat_product_card.dart';

/// Bong bóng tin. Tin của phía mình nằm bên phải, nền màu chủ đạo. Các tin liền nhau của cùng người gửi được gom
/// nhóm: tên chỉ ở tin đầu, giờ chỉ ở tin cuối. Sản phẩm đính kèm hiện thành thẻ ngay dưới bong bóng.
class MessageBubble extends StatelessWidget {
  const MessageBubble({
    super.key,
    required this.content,
    required this.mine,
    this.products = const [],
    this.senderLabel,
    this.time,
    this.firstInGroup = true,
    this.lastInGroup = true,
    this.pending = false,
    this.failed = false,
    this.aiGenerated = false,
    this.onTap,
    this.images = const [],
    this.localImages = const [],
  });

  factory MessageBubble.message(
    ChatMessage message, {
    Key? key,
    required bool mine,
    required bool showSender,
    required bool firstInGroup,
    required bool lastInGroup,
  }) =>
      MessageBubble(
        key: key,
        content: message.content,
        products: message.products,
        images: message.images,
        mine: mine,
        senderLabel: showSender ? senderLabelOf(message) : null,
        time: lastInGroup ? Fmt.time(message.sentAt) : null,
        firstInGroup: firstInGroup,
        lastInGroup: lastInGroup,
        aiGenerated: message.aiGenerated,
      );

  /// "Lan · Nhân viên" — khách biết ai của cửa hàng đang trả lời; tin do AI viết ghi rõ "Trợ lý AI".
  static String senderLabelOf(ChatMessage message) {
    if (message.aiGenerated) return AiStrings.assistantName;
    final role = message.senderSide == ChatSide.store ? message.senderRole?.label : null;
    final name = message.senderName.isEmpty ? ChatStrings.guest : message.senderName;
    return role == null ? name : '$name · $role';
  }

  final String content;
  final bool mine;
  final List<ChatProduct> products;
  final String? senderLabel;
  final String? time;
  final bool firstInGroup;
  final bool lastInGroup;
  final bool pending;
  final bool failed;
  final bool aiGenerated;
  final VoidCallback? onTap;

  /// Ảnh đã gửi (đường dẫn BE) — chạm để xem lớn.
  final List<String> images;

  /// Ảnh của tin đang gửi (đọc từ máy).
  final List<Uint8List> localImages;

  @override
  Widget build(BuildContext context) {
    const round = Radius.circular(18);
    const tight = Radius.circular(5);
    final radius = BorderRadius.only(
      topLeft: !mine && !firstInGroup ? tight : round,
      bottomLeft: !mine && !lastInGroup ? tight : round,
      topRight: mine && !firstInGroup ? tight : round,
      bottomRight: mine && !lastInGroup ? tight : round,
    );
    final maxWidth = MediaQuery.sizeOf(context).width * 0.78;
    final status = failed
        ? ChatStrings.failed
        : pending
            ? ChatStrings.sending
            : time;
    final aiBubble = aiGenerated && !mine;
    return Padding(
      padding: EdgeInsets.only(top: firstInGroup ? AppSpacing.xs : 2),
      child: Column(
        crossAxisAlignment: mine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          if (senderLabel != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 3),
              child: aiGenerated
                  ? Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.auto_awesome_rounded, size: 13, color: AppColors.accent),
                        const SizedBox(width: 4),
                        Text(senderLabel!, style: AppTextStyles.captionStrong.colored(AppColors.accent)),
                      ],
                    )
                  : Text(senderLabel!, style: AppTextStyles.caption),
            ),
          if (images.isNotEmpty || localImages.isNotEmpty)
            Padding(
              padding: EdgeInsets.only(bottom: content.isEmpty ? 0 : 4),
              child: ChatImages(
                remote: images,
                local: localImages,
                alignEnd: mine,
                maxWidth: maxWidth,
                dimmed: pending || failed,
              ),
            ),
          if (content.isNotEmpty || (images.isEmpty && localImages.isEmpty))
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxWidth),
              child: Material(
                color: failed
                    ? AppColors.dangerSoft
                    : mine
                        ? AppColors.primary.withValues(alpha: pending ? 0.7 : 1)
                        : aiBubble
                            ? AppColors.accentSoft
                            : AppColors.surface,
                shape: RoundedRectangleBorder(
                  borderRadius: radius,
                  side: mine && !failed ? BorderSide.none : const BorderSide(color: AppColors.lineSoft),
                ),
                child: InkWell(
                  onTap: onTap,
                  borderRadius: radius,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                    child: SelectableText(
                      content,
                      onTap: onTap,
                      style: AppTextStyles.body.colored(
                        failed
                            ? AppColors.danger
                            : mine
                                ? AppColors.onPrimary
                                : AppColors.ink,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ChatProductList(products: products, alignEnd: mine, maxWidth: maxWidth),
          if (status != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 3, 12, 0),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (failed) ...[
                    const Icon(Icons.error_outline_rounded, size: 13, color: AppColors.danger),
                    const SizedBox(width: 4),
                  ] else if (pending) ...[
                    const Icon(Icons.schedule_rounded, size: 12, color: AppColors.inkTertiary),
                    const SizedBox(width: 4),
                  ],
                  Text(
                    status,
                    style: AppTextStyles.caption.colored(failed ? AppColors.danger : AppColors.inkTertiary),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// Ảnh trong tin: một ảnh thì lớn, nhiều ảnh thì lưới ô vuông; ảnh đã gửi chạm để xem toàn màn hình.
class ChatImages extends StatelessWidget {
  const ChatImages({
    super.key,
    this.remote = const [],
    this.local = const [],
    required this.alignEnd,
    required this.maxWidth,
    this.dimmed = false,
  });

  final List<String> remote;
  final List<Uint8List> local;
  final bool alignEnd;
  final double maxWidth;
  final bool dimmed;

  @override
  Widget build(BuildContext context) {
    final count = remote.length + local.length;
    final size = count == 1 ? (maxWidth < 220 ? maxWidth : 220.0) : 116.0;
    final radius = BorderRadius.circular(14);
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: Opacity(
        opacity: dimmed ? 0.6 : 1,
        child: Wrap(
          alignment: alignEnd ? WrapAlignment.end : WrapAlignment.start,
          spacing: 4,
          runSpacing: 4,
          children: [
            for (var i = 0; i < remote.length; i++)
              Semantics(
                button: true,
                label: 'Ảnh ${i + 1}',
                child: InkWell(
                  borderRadius: radius,
                  onTap: () => ImageViewer.show(context, remote, initial: i),
                  child: NetworkThumb(path: remote[i], size: size, radius: radius),
                ),
              ),
            for (final bytes in local)
              ClipRRect(
                borderRadius: radius,
                child: Image.memory(bytes, width: size, height: size, fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => NetworkThumb(path: null, size: size, radius: radius)),
              ),
          ],
        ),
      ),
    );
  }
}

/// Dòng "Trợ lý AI đang soạn câu trả lời…" khi khách vừa nhờ trợ lý.
class AssistantThinkingBubble extends StatelessWidget {
  const AssistantThinkingBubble({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xs),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          decoration: BoxDecoration(
            color: AppColors.accentSoft,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.lineSoft),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(
                width: 14,
                height: 14,
                child: CircularProgressIndicator(strokeWidth: 1.8, color: AppColors.accent),
              ),
              const SizedBox(width: 8),
              Text(ChatStrings.assistantThinking, style: AppTextStyles.bodySmall.colored(AppColors.accent)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Mốc ngày giữa các tin: "Hôm nay", "Hôm qua", "T5, 02/10".
class ChatDateDivider extends StatelessWidget {
  const ChatDateDivider(this.day, {super.key});

  final DateTime day;

  static String label(DateTime day, {DateTime? now}) {
    final current = now ?? DateTime.now();
    final today = DateUtils.dateOnly(current);
    final days = today.difference(DateUtils.dateOnly(day)).inDays;
    if (days == 0) return ChatStrings.today;
    if (days == 1) return ChatStrings.yesterday;
    return day.year == today.year ? Fmt.weekdayDate(day) : Fmt.date(day);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: AppColors.surfaceSunk,
            borderRadius: BorderRadius.circular(AppRadius.pill),
          ),
          child: Text(label(day), style: AppTextStyles.captionStrong.colored(AppColors.inkSecondary)),
        ),
      ),
    );
  }
}

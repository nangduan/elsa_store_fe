import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/load_state.dart';
import '../../../../core/color/app_colors.dart';
import '../../../../core/color/status_colors.dart';
import '../../../../core/component/component.dart';
import '../../../../core/di/injector.dart';
import '../../../../core/style/style.dart';
import '../../../../core/text/ai_strings.dart';
import '../../../../core/text/chat_strings.dart';
import '../../../ai/domain/usecases/ai_usecases.dart';
import '../../../auth/presentation/session/session_cubit.dart';
import '../../domain/entities/chat.dart';
import '../../services/chat_socket.dart';
import '../widgets/chat_product_card.dart';
import 'chat_cubit.dart';
import 'message_bubble.dart';
import '../../../../core/utils/image_file_picker.dart';
import '../quick_replies_screen.dart';

/// Một cuộc trò chuyện — dùng chung cho khách hàng và đội ngũ cửa hàng.
@RoutePage()
class ChatScreen extends StatelessWidget {
  const ChatScreen({
    super.key,
    @PathParam('id') required this.conversationId,
    this.initial,
    this.draft,
    this.attachProduct,
  });

  final int conversationId;

  /// Bản tóm tắt đã có ở danh sách, để tiêu đề hiện ngay trong lúc tải.
  final Conversation? initial;

  /// Nội dung điền sẵn vào ô nhập (ví dụ câu hỏi về một sản phẩm).
  final String? draft;

  /// Sản phẩm đính kèm sẵn vào tin đầu tiên khách gửi (mở từ trang sản phẩm).
  final ChatProduct? attachProduct;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<ChatCubit>()..start(conversationId, initial: initial),
      child: _ChatView(draft: draft, attachProduct: attachProduct),
    );
  }
}

class _ChatView extends StatelessWidget {
  const _ChatView({this.draft, this.attachProduct});

  final String? draft;
  final ChatProduct? attachProduct;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ChatCubit, ChatState>(
      builder: (context, state) {
        final cubit = context.read<ChatCubit>();
        final conversation = state.conversation;
        return Scaffold(
          appBar: AppBar(
            titleSpacing: 0,
            title: conversation == null ? null : _ChatTitle(conversation: conversation),
          ),
          body: Column(
            children: [
              const _ConnectionBanner(),
              if (conversation != null && !conversation.isCustomerView && conversation.needsStaff)
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                  child: NoticeBanner(
                    text: AiStrings.handedOff(conversation.handoffReason),
                    icon: Icons.support_agent_rounded,
                    tone: StatusTone.warning,
                  ),
                ),
              Expanded(
                child: switch (state.status) {
                  ViewStatus.failure when state.isEmpty => AppFailureView(
                      message: state.error ?? '',
                      kind: state.errorKind,
                      onRetry: cubit.retry,
                    ),
                  ViewStatus.success || ViewStatus.failure => state.isEmpty && conversation != null
                      ? _EmptyChat(
                          conversation: conversation,
                          onAsk: (text) => cubit.send(text, askAi: true),
                        )
                      : _MessageList(state: state),
                  _ => const AppLoadingView(),
                },
              ),
              if (conversation != null && state.status == ViewStatus.success)
                _Composer(
                  conversation: conversation,
                  onSend: (text, products, askAi) => cubit.send(text, products: products, askAi: askAi),
                  onSendImages: (images, caption) => cubit.sendImages(images, caption: caption),
                  initialText: draft,
                  initialProducts: attachProduct == null ? const [] : [attachProduct!],
                ),
            ],
          ),
        );
      },
    );
  }
}

class _ChatTitle extends StatelessWidget {
  const _ChatTitle({required this.conversation});

  final Conversation conversation;

  @override
  Widget build(BuildContext context) {
    final customerView = conversation.isCustomerView;
    final subtitle = customerView
        ? conversation.storeAddress
        : [conversation.customerPhone, conversation.storeName].where((s) => s.isNotEmpty).join(' · ');
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          customerView
              ? NetworkThumb(
                  path: conversation.storeImageUrl,
                  size: 38,
                  icon: Icons.storefront_outlined,
                )
              : AppAvatar(name: conversation.customerName, size: 38, tone: StatusTone.info),
          const Gap(AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  conversation.counterpartName.isEmpty ? ChatStrings.guest : conversation.counterpartName,
                  style: AppTextStyles.subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (subtitle.isNotEmpty)
                  Text(subtitle, style: AppTextStyles.caption, maxLines: 1, overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Dải báo mất kết nối realtime. Gửi tin vẫn chạy (REST); chỉ tin đến bị chậm.
class _ConnectionBanner extends StatelessWidget {
  const _ConnectionBanner();

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ChatConnection>(
      valueListenable: getIt<ChatSocket>().connection,
      builder: (context, connection, _) => AnimatedSize(
        duration: AppDurations.normal,
        child: connection == ChatConnection.online
            ? const SizedBox(width: double.infinity)
            : Container(
                width: double.infinity,
                color: AppColors.warningSoft,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                child: Row(
                  children: [
                    const SizedBox(
                      width: 12,
                      height: 12,
                      child: CircularProgressIndicator(strokeWidth: 1.6, color: AppColors.warning),
                    ),
                    const Gap(AppSpacing.xs),
                    Expanded(
                      child: Text(
                        ChatStrings.reconnecting,
                        style: AppTextStyles.caption.colored(AppColors.warning),
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}

sealed class _Item {
  const _Item();
}

class _ThinkingItem extends _Item {
  const _ThinkingItem();
}

class _PendingItem extends _Item {
  const _PendingItem(this.message);

  final PendingMessage message;
}

class _MessageItem extends _Item {
  const _MessageItem(this.message, {required this.first, required this.last, required this.showSender});

  final ChatMessage message;
  final bool first;
  final bool last;
  final bool showSender;
}

class _DayItem extends _Item {
  const _DayItem(this.day);

  final DateTime day;
}

class _OlderItem extends _Item {
  const _OlderItem();
}

class _MessageList extends StatelessWidget {
  const _MessageList({required this.state});

  final ChatState state;

  static bool _sameGroup(ChatMessage? a, ChatMessage b) =>
      a != null &&
      a.senderSide == b.senderSide &&
      a.senderUserId == b.senderUserId &&
      a.aiGenerated == b.aiGenerated &&
      DateUtils.isSameDay(a.sentAt, b.sentAt) &&
      a.sentAt.difference(b.sentAt).inMinutes.abs() < 5;

  /// Danh sách đảo ngược: phần tử 0 nằm dưới cùng (mới nhất).
  static List<_Item> itemsOf(ChatState state, int? myUserId) {
    final conversation = state.conversation!;
    final items = <_Item>[
      if (state.assistantThinking) const _ThinkingItem(),
      for (final pending in state.pending) _PendingItem(pending),
    ];
    final messages = state.messages;
    for (var i = 0; i < messages.length; i++) {
      final message = messages[i];
      final newer = i > 0 ? messages[i - 1] : null;
      final older = i + 1 < messages.length ? messages[i + 1] : null;
      final first = !_sameGroup(older, message);
      final mine = message.senderSide == conversation.mySide;
      // Khách thấy ai của cửa hàng đang trả lời; nhân viên thấy tin của đồng nghiệp và của trợ lý.
      final showSender =
          first && (conversation.isCustomerView ? !mine : mine && message.senderUserId != myUserId);
      items.add(_MessageItem(
        message,
        first: first,
        last: !_sameGroup(newer, message),
        showSender: showSender,
      ));
      final dayChanges =
          older == null ? !state.hasOlder : !DateUtils.isSameDay(older.sentAt, message.sentAt);
      if (dayChanges) items.add(_DayItem(message.sentAt));
    }
    if (state.hasOlder) items.add(const _OlderItem());
    return items;
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ChatCubit>();
    final myUserId = context.select((SessionCubit c) => c.state.session?.userId);
    final conversation = state.conversation!;
    final items = itemsOf(state, myUserId);
    return ListView.builder(
      reverse: true,
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
      itemCount: items.length,
      itemBuilder: (context, index) => switch (items[index]) {
        _ThinkingItem() => const AssistantThinkingBubble(),
        _PendingItem(:final message) => MessageBubble(
            key: ValueKey(message.localId),
            content: message.content,
            products: message.products,
            localImages: [for (final image in message.images) image.bytes],
            mine: true,
            pending: !message.failed,
            failed: message.failed,
            onTap: message.failed ? () => _pendingActions(context, cubit, message) : null,
          ),
        _MessageItem(:final message, :final first, :final last, :final showSender) =>
          MessageBubble.message(
            message,
            key: ValueKey(message.id),
            mine: message.senderSide == conversation.mySide,
            showSender: showSender,
            firstInGroup: first,
            lastInGroup: last,
          ),
        _DayItem(:final day) => ChatDateDivider(day),
        _OlderItem() => _OlderLoader(state: state, onLoad: cubit.loadOlder),
      },
    );
  }

  Future<void> _pendingActions(BuildContext context, ChatCubit cubit, PendingMessage message) async {
    final action = await AppDialogs.choose<bool>(
      context,
      title: ChatStrings.failed,
      choices: const [
        AppChoice(value: true, label: ChatStrings.retry, icon: Icons.refresh_rounded),
        AppChoice(
          value: false,
          label: ChatStrings.discard,
          icon: Icons.delete_outline_rounded,
          destructive: true,
        ),
      ],
    );
    if (action == true) {
      await cubit.resend(message.localId);
    } else if (action == false) {
      cubit.discard(message.localId);
    }
  }
}

/// Đầu danh sách (trên cùng): tự tải tin cũ hơn khi cuộn tới.
class _OlderLoader extends StatelessWidget {
  const _OlderLoader({required this.state, required this.onLoad});

  final ChatState state;
  final Future<void> Function() onLoad;

  @override
  Widget build(BuildContext context) {
    if (state.olderFailed) {
      return Center(
        child: AppButton.text(
          label: ChatStrings.loadOlderFailed,
          icon: Icons.refresh_rounded,
          onPressed: onLoad,
        ),
      );
    }
    if (!state.loadingOlder) WidgetsBinding.instance.addPostFrameCallback((_) => onLoad());
    return const Padding(
      padding: EdgeInsets.all(AppSpacing.sm),
      child: Center(
        child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)),
      ),
    );
  }
}

class _EmptyChat extends StatelessWidget {
  const _EmptyChat({required this.conversation, required this.onAsk});

  final Conversation conversation;
  final ValueChanged<String> onAsk;

  @override
  Widget build(BuildContext context) {
    if (!conversation.isCustomerView) {
      return const AppEmptyView(icon: Icons.forum_outlined, title: ChatStrings.storeEmptyHint, compact: true);
    }
    return ListView(
      padding: AppSpacing.page,
      children: [
        const Gap(AppSpacing.xl),
        Center(
          child: NetworkThumb(
            path: conversation.storeImageUrl,
            size: 72,
            icon: Icons.storefront_outlined,
            radius: AppRadius.mdAll,
          ),
        ),
        const Gap(AppSpacing.md),
        Text(
          ChatStrings.greeting(conversation.storeName),
          textAlign: TextAlign.center,
          style: AppTextStyles.title,
        ),
        const Gap(AppSpacing.xs),
        Text(ChatStrings.greetingHint, textAlign: TextAlign.center, style: AppTextStyles.bodySmall),
        const Gap(AppSpacing.lg),
        ValueListenableBuilder<bool>(
          valueListenable: getIt<AiAvailability>().enabled,
          builder: (context, enabled, _) => !enabled
              ? const SizedBox.shrink()
              : Column(
                  children: [
                    for (final text in ChatStrings.quickAsks) ...[
                      Center(
                        child: ActionChip(
                          label: Text(text),
                          avatar: const Icon(Icons.auto_awesome_rounded, size: 16, color: AppColors.accent),
                          onPressed: () => onAsk(text),
                        ),
                      ),
                      const Gap(AppSpacing.xs),
                    ],
                  ],
                ),
        ),
      ],
    );
  }
}

/// Ô soạn tin. Khách: nút AI bật chế độ "hỏi trợ lý" (tin gửi đi kèm yêu cầu AI trả lời ngay). Cửa hàng: nút AI xin bản
/// nháp trả lời, kèm sản phẩm trợ lý gợi ý (gỡ được trước khi gửi). Sản phẩm đính kèm hiện thành thẻ phía trên ô nhập.
class _Composer extends StatefulWidget {
  const _Composer({
    required this.conversation,
    required this.onSend,
    required this.onSendImages,
    this.initialText,
    this.initialProducts = const [],
  });

  final Conversation conversation;
  final void Function(String text, List<ChatProduct> products, bool askAi) onSend;

  /// Gửi ảnh đã chọn, chữ đang gõ làm chú thích.
  final void Function(List<PickedImage> images, String caption) onSendImages;
  final String? initialText;
  final List<ChatProduct> initialProducts;

  @override
  State<_Composer> createState() => _ComposerState();
}

class _ComposerState extends State<_Composer> {
  static const _maxLength = 2000;
  late final _controller = TextEditingController(text: widget.initialText);
  late List<ChatProduct> _attachments = [...widget.initialProducts];
  bool _askAi = false;
  bool _suggesting = false;
  String? _aiNote;

  bool get _customer => widget.conversation.isCustomerView;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _send() {
    final text = _controller.text.trim();
    if (text.isEmpty || text.length > _maxLength) return;
    widget.onSend(text, _attachments, _customer && _askAi);
    _controller.clear();
    setState(() {
      _attachments = [];
      _askAi = false;
      _aiNote = null;
    });
  }

  static const _maxImages = 4;

  Future<void> _pickImages() async {
    final picked = await getIt<ImageFilePicker>().pick();
    if (picked.isEmpty || !mounted) return;
    final fitting = picked.where((image) => !image.tooLarge).toList();
    final skipped = picked.length - fitting.length + (fitting.length > _maxImages ? fitting.length - _maxImages : 0);
    if (skipped > 0) AppToast.info(context, 'Bỏ qua $skipped ảnh (quá 5MB hoặc vượt $_maxImages ảnh một lần)');
    if (fitting.isEmpty) return;
    final caption = _controller.text.trim();
    if (caption.length > _maxLength) return;
    widget.onSendImages(fitting.take(_maxImages).toList(), caption);
    _controller.clear();
  }

  /// Chèn câu trả lời nhanh: ô đang trống thì thay, đang gõ dở thì nối thêm.
  Future<void> _pickQuickReply() async {
    final content = await QuickReplyPicker.show(context);
    if (content == null || !mounted) return;
    final current = _controller.text.trimRight();
    final text = current.isEmpty ? content : '$current $content';
    _controller.text = text;
    _controller.selection = TextSelection.collapsed(offset: text.length);
  }

  Future<void> _suggest() async {
    setState(() => _suggesting = true);
    final result = await runAction(() => getIt<SuggestChatReply>()(widget.conversation.id));
    if (!mounted) return;
    setState(() => _suggesting = false);
    final suggestion = result.value;
    if (suggestion == null) {
      AppToast.error(context, result.error!);
      return;
    }
    _controller.text = suggestion.content;
    _controller.selection = TextSelection.collapsed(offset: suggestion.content.length);
    setState(() {
      _attachments = [...suggestion.products];
      _aiNote = suggestion.needsStaff && suggestion.handoffReason != null
          ? AiStrings.suggestionHandoff(suggestion.handoffReason!)
          : AiStrings.suggestionNote;
    });
  }

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.lineSoft)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
          child: ValueListenableBuilder<TextEditingValue>(
            valueListenable: _controller,
            builder: (context, value, _) {
              final text = value.text.trim();
              final tooLong = text.length > _maxLength;
              final row = Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  ValueListenableBuilder<bool>(
                    valueListenable: getIt<AiAvailability>().enabled,
                    builder: (context, enabled, _) => !enabled ? const SizedBox.shrink() : _aiButton(),
                  ),
                  IconButton(
                    tooltip: 'Gửi ảnh',
                    onPressed: _pickImages,
                    icon: const Icon(Icons.image_outlined, color: AppColors.inkSecondary),
                  ),
                  if (!_customer)
                    IconButton(
                      tooltip: 'Câu trả lời nhanh',
                      visualDensity: VisualDensity.compact,
                      onPressed: _pickQuickReply,
                      icon: const Icon(Icons.bolt_rounded, color: AppColors.warning),
                    ),
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      minLines: 1,
                      maxLines: 5,
                      keyboardType: TextInputType.multiline,
                      textCapitalization: TextCapitalization.sentences,
                      style: AppTextStyles.body,
                      decoration: InputDecoration(
                        hintText: _askAi ? ChatStrings.askAiHint : ChatStrings.inputHint,
                        isDense: true,
                        errorText: tooLong ? ChatStrings.tooLong : null,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      ),
                    ),
                  ),
                  const Gap(AppSpacing.xs),
                  IconButton.filled(
                    tooltip: ChatStrings.send,
                    onPressed: text.isEmpty || tooLong ? null : _send,
                    icon: const Icon(Icons.send_rounded),
                  ),
                ],
              );
              final note = _askAi && _customer ? AiStrings.askAssistantOn : (text.isEmpty ? null : _aiNote);
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final product in _attachments)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6, right: 4),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: ChatProductCard(
                          product: product,
                          width: 280,
                          onRemove: () => setState(() => _attachments = [
                                for (final p in _attachments)
                                  if (p.id != product.id) p,
                              ]),
                        ),
                      ),
                    ),
                  if (note != null)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(4, 0, 4, 6),
                      child: IconText(
                        icon: Icons.auto_awesome_rounded,
                        iconColor: AppColors.accent,
                        iconSize: 14,
                        text: note,
                        maxLines: 2,
                        style: AppTextStyles.caption,
                      ),
                    ),
                  row,
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _aiButton() {
    if (_customer) {
      return IconButton(
        tooltip: AiStrings.askAssistant,
        isSelected: _askAi,
        onPressed: () => setState(() => _askAi = !_askAi),
        style: _askAi ? IconButton.styleFrom(backgroundColor: AppColors.accentSoft) : null,
        icon: const Icon(Icons.auto_awesome_rounded, color: AppColors.accent),
      );
    }
    return IconButton(
      tooltip: AiStrings.suggest,
      onPressed: _suggesting ? null : _suggest,
      icon: _suggesting
          ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
          : const Icon(Icons.auto_awesome_rounded, color: AppColors.accent),
    );
  }
}

import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/bloc/load_state.dart';
import '../../../../core/network/app_exception.dart';
import '../../domain/entities/chat.dart';
import '../../domain/usecases/chat_usecases.dart';
import '../../services/chat_socket.dart';
import '../chat_hub.dart';
import '../../../../core/utils/image_file_picker.dart';

/// Tin đang gửi (chưa có id máy chủ) hoặc gửi lỗi chờ gửi lại.
class PendingMessage extends Equatable {
  const PendingMessage({
    required this.localId,
    required this.content,
    this.products = const [],
    this.askAi = false,
    this.failed = false,
    this.images = const [],
  });

  final String localId;
  final String content;
  final List<ChatProduct> products;

  /// Ảnh đang gửi (đọc từ máy, hiện ngay trong bong bóng chờ).
  final List<PickedImage> images;

  /// Khách nhờ trợ lý AI trả lời tin này.
  final bool askAi;
  final bool failed;

  PendingMessage copyWith({bool? failed}) => PendingMessage(
        localId: localId,
        content: content,
        products: products,
        askAi: askAi,
        failed: failed ?? this.failed,
        images: images,
      );

  @override
  List<Object?> get props => [localId, content, products, askAi, failed, images];
}

class ChatState extends Equatable {
  const ChatState({
    this.conversation,
    this.messages = const [],
    this.pending = const [],
    this.status = ViewStatus.initial,
    this.error,
    this.errorKind,
    this.hasOlder = false,
    this.loadingOlder = false,
    this.olderFailed = false,
    this.assistantThinking = false,
  });

  final Conversation? conversation;

  /// Mới nhất trước (khớp danh sách đảo ngược trên màn hình).
  final List<ChatMessage> messages;

  /// Mới nhất trước; luôn nằm dưới cùng, sau các tin đã gửi.
  final List<PendingMessage> pending;
  final ViewStatus status;
  final String? error;

  /// Nhóm lỗi của lần tải đầu (mất mạng, lỗi hệ thống…).
  final AppErrorKind? errorKind;
  final bool hasOlder;
  final bool loadingOlder;
  final bool olderFailed;

  /// Khách vừa nhờ trợ lý AI và đang chờ câu trả lời.
  final bool assistantThinking;

  bool get isEmpty => messages.isEmpty && pending.isEmpty;

  ChatState copyWith({
    Conversation? conversation,
    List<ChatMessage>? messages,
    List<PendingMessage>? pending,
    ViewStatus? status,
    String? error,
    AppErrorKind? errorKind,
    bool? hasOlder,
    bool? loadingOlder,
    bool? olderFailed,
    bool? assistantThinking,
  }) =>
      ChatState(
        conversation: conversation ?? this.conversation,
        messages: messages ?? this.messages,
        pending: pending ?? this.pending,
        status: status ?? this.status,
        error: error ?? this.error,
        errorKind: errorKind ?? this.errorKind,
        hasOlder: hasOlder ?? this.hasOlder,
        loadingOlder: loadingOlder ?? this.loadingOlder,
        olderFailed: olderFailed ?? this.olderFailed,
        assistantThinking: assistantThinking ?? this.assistantThinking,
      );

  @override
  List<Object?> get props => [
        conversation,
        messages,
        pending,
        status,
        error,
        errorKind,
        hasOlder,
        loadingOlder,
        olderFailed,
        assistantThinking,
      ];
}

/// Một cuộc trò chuyện: tải tin theo trang (cũ dần), gửi qua REST, nhận tin mới qua WebSocket, tự đánh dấu đã đọc
/// khi đang mở. Khách bấm hỏi trợ lý AI thì hiện "đang soạn" cho tới khi câu trả lời về (hoặc quá [thinkingTimeout]).
@injectable
class ChatCubit extends Cubit<ChatState> {
  ChatCubit(
    this._getConversation,
    this._getMessages,
    this._send,
    this._markRead,
    this._socket,
    this._hub,
  ) : super(const ChatState());

  static const pageSize = 30;
  static const thinkingTimeout = Duration(seconds: 75);

  final GetConversation _getConversation;
  final GetChatMessages _getMessages;
  final SendChatMessage _send;
  final MarkConversationRead _markRead;
  final ChatSocket _socket;
  final ChatHub _hub;

  late int _id;
  StreamSubscription<ChatEvent>? _events;
  Timer? _readDebounce;
  Timer? _thinking;
  int _localSeq = 0;

  Future<void> start(int conversationId, {Conversation? initial}) {
    _id = conversationId;
    _hub.activeConversationId = conversationId;
    _events ??= _socket.events.listen(_onEvent);
    emit(ChatState(conversation: initial, status: ViewStatus.loading));
    return _loadLatest(initial: true);
  }

  Future<void> retry() => start(_id, initial: state.conversation);

  Future<void> _loadLatest({bool initial = false}) async {
    try {
      final conversation = _getConversation(_id);
      final latest = await _getMessages(_id, size: pageSize);
      final loaded = await conversation;
      if (isClosed) return;
      final merged = _merge(initial ? const [] : state.messages, latest);
      emit(state.copyWith(
        conversation: loaded,
        messages: merged,
        status: ViewStatus.success,
        hasOlder: initial ? latest.length == pageSize : state.hasOlder,
      ));
      // Câu trả lời của trợ lý có thể đã về trong lúc mất kết nối.
      if (state.assistantThinking && latest.any((m) => m.aiGenerated)) _stopThinking();
      _scheduleRead(immediately: true);
    } catch (error) {
      if (isClosed || !initial) return;
      final exception = AppException.from(error);
      emit(state.copyWith(
        status: ViewStatus.failure,
        error: exception.message,
        errorKind: exception.kind,
      ));
    }
  }

  Future<void> loadOlder() async {
    if (!state.hasOlder ||
        state.loadingOlder ||
        state.messages.isEmpty ||
        state.status != ViewStatus.success) {
      return;
    }
    emit(state.copyWith(loadingOlder: true, olderFailed: false));
    try {
      final older = await _getMessages(_id, beforeId: state.messages.last.id, size: pageSize);
      if (isClosed) return;
      emit(state.copyWith(
        messages: _merge(state.messages, older),
        hasOlder: older.length == pageSize,
        loadingOlder: false,
      ));
    } catch (_) {
      if (!isClosed) emit(state.copyWith(loadingOlder: false, olderFailed: true));
    }
  }

  /// Gửi một tin. [products] là sản phẩm đính kèm; [askAi] nhờ trợ lý AI trả lời (chỉ phía khách).
  Future<void> send(String text, {List<ChatProduct> products = const [], bool askAi = false}) async {
    final content = text.trim();
    if (content.isEmpty) return;
    final pending = PendingMessage(
      localId: 'local-${_localSeq++}',
      content: content,
      products: products,
      askAi: askAi,
    );
    emit(state.copyWith(pending: [pending, ...state.pending]));
    await _deliver(pending);
  }

  /// Gửi ảnh (tối đa 4) kèm chú thích; hiện ngay bản chờ có ảnh xem trước.
  Future<void> sendImages(List<PickedImage> images, {String caption = ''}) async {
    if (images.isEmpty) return;
    final pending = PendingMessage(localId: 'local-${_localSeq++}', content: caption.trim(), images: images);
    emit(state.copyWith(pending: [pending, ...state.pending]));
    await _deliver(pending);
  }

  Future<void> resend(String localId) async {
    final pending = state.pending.where((p) => p.localId == localId).firstOrNull;
    if (pending == null) return;
    emit(state.copyWith(
      pending: [for (final p in state.pending) p.localId == localId ? p.copyWith(failed: false) : p],
    ));
    await _deliver(pending);
  }

  void discard(String localId) =>
      emit(state.copyWith(pending: state.pending.where((p) => p.localId != localId).toList()));

  Future<void> _deliver(PendingMessage pending) async {
    try {
      final message = pending.images.isNotEmpty
          ? await _send.images(_id, pending.images, caption: pending.content)
          : await _send(
              _id,
              pending.content,
              productIds: [for (final p in pending.products) p.id],
              askAi: pending.askAi,
            );
      if (isClosed) return;
      // Trợ lý có thể đã trả lời (qua socket) trước khi REST về: khi đó không cần "đang soạn" nữa.
      final answered = state.messages.any((m) => m.aiGenerated && m.id > message.id);
      emit(state.copyWith(
        pending: state.pending.where((p) => p.localId != pending.localId).toList(),
        messages: _merge(state.messages, [message]),
      ));
      if (pending.askAi && !answered) _startThinking();
    } catch (_) {
      if (isClosed) return;
      emit(state.copyWith(
        pending: [
          for (final p in state.pending) p.localId == pending.localId ? p.copyWith(failed: true) : p,
        ],
      ));
    }
  }

  void _onEvent(ChatEvent event) {
    if (event.type == ChatEventType.connected) {
      // Nối lại sau khi mất mạng: lấy phần tin có thể đã lỡ.
      if (state.status == ViewStatus.success) _loadLatest();
      return;
    }
    final conversation = event.conversation;
    if (conversation == null || conversation.id != _id) return;
    final message = event.message;
    if (event.type != ChatEventType.message || message == null) {
      emit(state.copyWith(conversation: conversation));
      return;
    }
    var pending = state.pending;
    if (message.senderSide == conversation.mySide && !state.messages.any((m) => m.id == message.id)) {
      // Tin của chính phía mình về qua socket trước khi REST trả lời: bỏ bản chờ trùng nội dung.
      final index = pending.lastIndexWhere((p) => !p.failed && p.content == message.content);
      if (index >= 0) pending = [...pending]..removeAt(index);
    }
    emit(state.copyWith(
      conversation: conversation,
      messages: _merge(state.messages, [message]),
      pending: pending,
    ));
    if (message.aiGenerated) _stopThinking();
    if (message.senderSide != conversation.mySide) _scheduleRead();
  }

  void _startThinking() {
    _thinking?.cancel();
    emit(state.copyWith(assistantThinking: true));
    _thinking = Timer(thinkingTimeout, _stopThinking);
  }

  void _stopThinking() {
    _thinking?.cancel();
    _thinking = null;
    if (!isClosed && state.assistantThinking) emit(state.copyWith(assistantThinking: false));
  }

  void _scheduleRead({bool immediately = false}) {
    _readDebounce?.cancel();
    _readDebounce = Timer(
      immediately ? Duration.zero : const Duration(milliseconds: 400),
      () async {
        if ((state.conversation?.unread ?? 1) == 0) return;
        try {
          final updated = await _markRead(_id);
          if (!isClosed) emit(state.copyWith(conversation: updated));
        } catch (_) {
          // Lần sau mở lại sẽ đánh dấu.
        }
      },
    );
  }

  static List<ChatMessage> _merge(List<ChatMessage> current, List<ChatMessage> incoming) {
    final byId = {for (final m in current) m.id: m, for (final m in incoming) m.id: m};
    return byId.values.toList()..sort((a, b) => b.id.compareTo(a.id));
  }

  @override
  Future<void> close() async {
    if (_hub.activeConversationId == _id) _hub.activeConversationId = null;
    _readDebounce?.cancel();
    _thinking?.cancel();
    await _events?.cancel();
    return super.close();
  }
}

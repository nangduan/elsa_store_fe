import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../core/component/feedback.dart';
import '../../../core/enums/app_enums.dart';
import '../../auth/domain/entities/session.dart';
import '../domain/entities/chat.dart';
import '../domain/usecases/chat_usecases.dart';
import '../services/chat_socket.dart';

/// Tổng số tin chưa đọc của người đang đăng nhập (số trên biểu tượng tin nhắn).
@lazySingleton
class ChatUnreadCubit extends Cubit<int> {
  ChatUnreadCubit(this._count) : super(0);

  final GetChatUnreadCount _count;

  Future<void> refresh() async {
    try {
      final unread = await _count();
      if (!isClosed) emit(unread);
    } catch (_) {
      // Giữ số cũ khi mất mạng.
    }
  }

  void reset() => emit(0);
}

/// Nối kênh chat với phiên đăng nhập và vòng đời app:
/// - đăng nhập (khách, chủ / quản lý / nhân viên đã được duyệt): mở WebSocket, đếm tin chưa đọc;
/// - app xuống nền: đóng kết nối để máy chủ gửi thông báo đẩy thay thế;
/// - có tin mới khi đang ở màn khác: hiện toast và cập nhật số chưa đọc.
@lazySingleton
class ChatHub {
  ChatHub(this._socket, this._unread) {
    _socket.refreshSession = _unread.refresh;
    _socket.events.listen(_onEvent);
  }

  final ChatSocket _socket;
  final ChatUnreadCubit _unread;

  Session? _session;
  bool _foreground = true;
  Timer? _refreshDebounce;

  /// Cuộc trò chuyện đang mở trên màn hình — không toast tin của chính nó.
  int? activeConversationId;

  bool isViewing(int conversationId) => activeConversationId == conversationId;

  /// ADMIN không có chat; chủ cửa hàng chưa được duyệt chưa có hộp thư.
  bool get _canChat {
    final session = _session;
    return session != null && session.role != Role.admin && !session.needsStoreApproval;
  }

  void onSession(Session? session) {
    _session = session;
    if (!_canChat) {
      _socket.disconnect();
      _unread.reset();
      activeConversationId = null;
      return;
    }
    _unread.refresh();
    if (_foreground) _socket.connect();
  }

  void onLifecycle(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.resumed:
        if (_foreground) return;
        _foreground = true;
        if (!_canChat) return;
        _unread.refresh();
        _socket.connect();
      case AppLifecycleState.hidden:
      case AppLifecycleState.paused:
      case AppLifecycleState.detached:
        if (!_foreground) return;
        _foreground = false;
        _socket.disconnect();
      case AppLifecycleState.inactive:
        // Kéo thanh thông báo, hộp thoại hệ thống: vẫn đang xem app.
        break;
    }
  }

  void _onEvent(ChatEvent event) {
    _scheduleUnreadRefresh();
    if (event.type == ChatEventType.connected) return;
    final conversation = event.conversation;
    final message = event.message;
    if (event.type != ChatEventType.message || conversation == null || message == null) return;
    if (message.senderSide == conversation.mySide || isViewing(conversation.id)) return;
    final from = conversation.counterpartName;
    final text = message.content.trim().isEmpty && message.products.isNotEmpty ? 'Đã gửi sản phẩm' : message.content;
    AppToast.infoGlobal('$from: $text');
  }

  void _scheduleUnreadRefresh() {
    _refreshDebounce?.cancel();
    _refreshDebounce = Timer(const Duration(milliseconds: 300), _unread.refresh);
  }
}

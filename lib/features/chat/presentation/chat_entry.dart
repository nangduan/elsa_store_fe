import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/bloc/load_state.dart';
import '../../../core/color/app_colors.dart';
import '../../../core/component/component.dart';
import '../../../core/di/injector.dart';
import '../../../core/enums/app_enums.dart';
import '../../../core/navigation/app_router.dart';
import '../../../core/navigation/router_extensions.dart';
import '../../../core/text/chat_strings.dart';
import '../../auth/presentation/session/session_cubit.dart';
import '../../auth/presentation/session/session_navigator.dart';
import '../domain/entities/chat.dart';
import '../domain/usecases/chat_usecases.dart';
import 'chat_hub.dart';

extension ChatLauncher on BuildContext {
  /// Khách hàng mở cuộc trò chuyện với cửa hàng (đăng nhập nếu cần). [draft] điền sẵn vào ô nhập và [attach] đính kèm
  /// một sản phẩm vào tin đầu tiên — khách sửa rồi mới gửi.
  Future<void> openStoreChat(int storeId, {String? draft, ChatProduct? attach}) async {
    if (!await SessionNavigator.ensureSignedIn(this) || !mounted) return;
    final session = getIt<SessionCubit>().session;
    // Chủ / quản lý / nhân viên nhắn tin trong hộp thư của cửa hàng, không nhắn như khách.
    if (session == null || !session.role.isCustomer) {
      AppToast.info(this, 'Chỉ tài khoản khách hàng mới nhắn tin với cửa hàng.');
      return;
    }
    final result = await AppAction.run(
      this,
      () => runAction(() => getIt<OpenConversation>()(storeId)),
    );
    final conversation = result.value;
    if (conversation == null || !mounted) return;
    await rootRouter.push(
      ChatRoute(conversationId: conversation.id, initial: conversation, draft: draft, attachProduct: attach),
    );
  }
}

/// Biểu tượng tin nhắn kèm số chưa đọc — mở hộp thư (khách hàng hoặc cửa hàng).
class ChatInboxButton extends StatelessWidget {
  const ChatInboxButton({super.key});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: ChatStrings.title,
      onPressed: () => context.rootRouter.push(const ChatInboxRoute()),
      icon: const ChatBadge(child: Icon(Icons.chat_bubble_outline_rounded)),
    );
  }
}

/// Chấm đỏ kèm số tin chưa đọc (lấy từ [ChatUnreadCubit]).
class ChatBadge extends StatelessWidget {
  const ChatBadge({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final unread = context.watch<ChatUnreadCubit>().state;
    return Badge(
      isLabelVisible: unread > 0,
      backgroundColor: AppColors.danger,
      label: Text(ChatStrings.unreadCount(unread)),
      child: child,
    );
  }
}

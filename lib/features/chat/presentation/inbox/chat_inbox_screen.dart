import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/paged_cubit.dart';
import '../../../../core/component/component.dart';
import '../../../../core/di/injector.dart';
import '../../../../core/enums/app_enums.dart';
import '../../../../core/navigation/app_router.dart';
import '../../../../core/navigation/router_extensions.dart';
import '../../../../core/text/chat_strings.dart';
import '../../../ai/presentation/ai_widgets.dart';
import '../../../auth/presentation/session/session_cubit.dart';
import '../../domain/entities/chat.dart';
import 'conversation_tile.dart';
import 'conversations_cubit.dart';

/// Hộp thư tin nhắn: của khách hàng (các cửa hàng đã nhắn) hoặc của cửa hàng (khách nhắn tới — chủ, quản lý, nhân viên
/// dùng chung). Chủ / quản lý bật tắt trợ lý AI tự trả lời ngay đầu hộp thư.
@RoutePage()
class ChatInboxScreen extends StatelessWidget {
  const ChatInboxScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final session = context.select((SessionCubit cubit) => cubit.state.session);
    if (session == null) {
      return AppPage(
        title: ChatStrings.title,
        body: LoginPromptView(
          message: ChatStrings.loginPrompt,
          icon: Icons.chat_bubble_outline_rounded,
          onLogin: () => context.rootRouter.push(LoginRoute(popOnSuccess: true)),
          onRegister: () => context.rootRouter.push(const RegisterRoute()),
        ),
      );
    }
    final asCustomer = session.role == Role.user;
    // Admin không có chat; chủ cửa hàng chưa duyệt chưa có hộp thư.
    if (session.role == Role.admin || session.needsStoreApproval) {
      return const AppPage(
        title: ChatStrings.title,
        body: AppEmptyView(icon: Icons.forum_outlined, title: ChatStrings.emptyStore),
      );
    }
    return BlocProvider(
      key: ValueKey(session.userId),
      create: (_) => getIt<ConversationsCubit>()..start(asCustomer: asCustomer),
      child: AppPage(
        title: asCustomer ? ChatStrings.title : ChatStrings.storeInbox,
        subtitle: asCustomer ? null : session.store?.name,
        body: Column(
          children: [
            if (!asCustomer) const AiAutoReplyBar(),
            Expanded(child: ConversationListView(asCustomer: asCustomer)),
          ],
        ),
      ),
    );
  }
}

class ConversationListView extends StatelessWidget {
  const ConversationListView({super.key, required this.asCustomer});

  final bool asCustomer;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ConversationsCubit, PagedState<Conversation>>(
      builder: (context, state) {
        final cubit = context.read<ConversationsCubit>();
        return PagedListView<Conversation>(
          state: state,
          onRefresh: cubit.load,
          onLoadMore: cubit.loadMore,
          empty: AppEmptyView(
            icon: Icons.forum_outlined,
            title: asCustomer ? ChatStrings.emptyCustomer : ChatStrings.emptyStore,
            message: asCustomer ? ChatStrings.emptyCustomerHint : ChatStrings.emptyStoreHint,
          ),
          itemBuilder: (context, conversation) => ConversationTile(
            conversation: conversation,
            onTap: () => context.rootRouter.push(
              ChatRoute(conversationId: conversation.id, initial: conversation),
            ),
          ),
        );
      },
    );
  }
}

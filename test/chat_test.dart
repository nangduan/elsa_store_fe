import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_skeleton/core/bloc/load_state.dart';
import 'package:flutter_skeleton/core/enums/app_enums.dart';
import 'package:flutter_skeleton/core/network/api_response.dart';
import 'package:flutter_skeleton/core/network/paged.dart';
import 'package:flutter_skeleton/core/storage/token_storage.dart';
import 'package:flutter_skeleton/core/utils/formatters.dart';
import 'package:flutter_skeleton/features/ai/data/datasources/ai_api.dart';
import 'package:flutter_skeleton/features/ai/data/repositories/ai_repository_impl.dart';
import 'package:flutter_skeleton/features/ai/domain/entities/ai.dart';
import 'package:flutter_skeleton/features/ai/domain/repositories/ai_repository.dart';
import 'package:flutter_skeleton/features/ai/domain/usecases/ai_usecases.dart';
import 'package:flutter_skeleton/features/ai/presentation/shopping_assistant_screen.dart';
import 'package:flutter_skeleton/features/auth/domain/entities/session.dart';
import 'package:flutter_skeleton/features/chat/data/models/chat_models.dart';
import 'package:flutter_skeleton/features/chat/domain/entities/chat.dart';
import 'package:flutter_skeleton/features/chat/domain/repositories/chat_repository.dart';
import 'package:flutter_skeleton/features/chat/domain/usecases/chat_usecases.dart';
import 'package:flutter_skeleton/features/chat/presentation/chat/chat_cubit.dart';
import 'package:flutter_skeleton/features/chat/presentation/chat/message_bubble.dart';
import 'package:flutter_skeleton/features/chat/presentation/chat_hub.dart';
import 'package:flutter_skeleton/features/chat/presentation/inbox/conversations_cubit.dart';
import 'package:flutter_skeleton/features/chat/services/chat_socket.dart';
import 'package:flutter_skeleton/features/notification/services/app_link.dart';
import 'package:flutter_skeleton/features/store/domain/entities/store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_skeleton/core/utils/image_file_picker.dart';

Conversation _conversation({
  int id = 1,
  ChatSide mySide = ChatSide.customer,
  int unread = 0,
  String lastMessage = '',
  bool needsStaff = false,
}) =>
    Conversation(
      id: id,
      storeId: 7,
      storeName: 'Store A',
      customerId: 3,
      customerName: 'Khách 001',
      mySide: mySide,
      unread: unread,
      lastMessage: lastMessage,
      needsStaff: needsStaff,
    );

ChatMessage _message(
  int id, {
  ChatSide side = ChatSide.customer,
  String content = 'xin chào',
  bool ai = false,
  List<ChatProduct> products = const [],
  int conversationId = 1,
}) =>
    ChatMessage(
      id: id,
      conversationId: conversationId,
      senderSide: side,
      content: content,
      sentAt: DateTime(2026, 10, 4, 10, id),
      aiGenerated: ai,
      products: products,
    );

const _product = ChatProduct(id: 12, name: 'Giày Samba OG', price: 1250000, storeId: 7, storeName: 'Store A');

/// Kho chat giả trong bộ nhớ: ghi lại tin gửi đi và có thể bắt lỗi gửi.
class _FakeChatRepository implements ChatRepository {
  _FakeChatRepository({List<ChatMessage>? history}) : history = history ?? [];

  final List<ChatMessage> history;
  Conversation conversation = _conversation(unread: 1);
  bool failSend = false;

  /// Giữ phản hồi REST lại tới khi hoàn thành — mô phỏng mạng chậm để tin phản chiếu về qua socket trước.
  Completer<void>? gate;

  /// Id máy chủ gán cho tin gửi tiếp theo (mặc định 100 + số tin đã gửi).
  int? nextId;
  int reads = 0;
  final sent = <({String content, List<int> productIds, bool askAi})>[];

  @override
  Future<Conversation> getById(int id) async => conversation;

  @override
  Future<List<ChatMessage>> messages(int conversationId, {int? beforeId, int size = 30}) async =>
      [for (final m in history.reversed) if (beforeId == null || m.id < beforeId) m].take(size).toList();

  @override
  Future<ChatMessage> send(
    int conversationId,
    String content, {
    List<int> productIds = const [],
    bool askAi = false,
  }) async {
    if (failSend) throw StateError('offline');
    sent.add((content: content, productIds: productIds, askAi: askAi));
    await gate?.future;
    final message = _message(nextId ?? 100 + sent.length, content: content);
    history.add(message);
    return message;
  }

  final sentImages = <({List<String> names, String? caption})>[];

  @override
  Future<ChatMessage> sendImages(int conversationId, List<PickedImage> images, {String? caption}) async {
    if (failSend) throw StateError('offline');
    sentImages.add((names: [for (final i in images) i.name], caption: caption));
    final message = ChatMessage(
      id: nextId ?? 200 + sentImages.length,
      conversationId: conversationId,
      senderSide: ChatSide.customer,
      content: caption ?? '',
      sentAt: DateTime(2026, 10, 4, 11),
      images: [for (final i in images) '/uploads/chat/${i.name}'],
    );
    history.add(message);
    return message;
  }

  @override
  Future<Conversation> markRead(int conversationId) async {
    reads++;
    conversation = _conversation(unread: 0);
    return conversation;
  }

  @override
  Future<Conversation> open(int storeId) async => conversation;

  @override
  Future<Paged<Conversation>> mine({required int page, required int size}) async => _page([conversation]);

  @override
  Future<Paged<Conversation>> inbox({required int page, required int size}) async => _page([conversation]);

  @override
  Future<int> unreadCount() async => 4;

  Paged<Conversation> _page(List<Conversation> items) =>
      Paged(items: items, page: 0, size: 20, totalElements: items.length, totalPages: 1);
}

ChatSocket _socket() => ChatSocket(TokenStorage(const FlutterSecureStorage()));

ChatCubit _cubit(_FakeChatRepository repo, ChatSocket socket) {
  final hub = ChatHub(socket, ChatUnreadCubit(GetChatUnreadCount(repo)));
  return ChatCubit(
    GetConversation(repo),
    GetChatMessages(repo),
    SendChatMessage(repo),
    MarkConversationRead(repo),
    socket,
    hub,
  );
}

Future<void> _settle() => Future<void>.delayed(const Duration(milliseconds: 50));

void main() {
  group('Dữ liệu chat từ BE', () {
    test('tin nhắn đọc đủ người gửi, nhãn AI và thẻ sản phẩm', () {
      final message = ChatMessageModel.fromJson({
        'id': 9,
        'conversationId': 1,
        'senderSide': 'STORE',
        'senderName': 'Trợ lý AI',
        'content': 'Em gợi ý Giày Samba OG',
        'aiGenerated': true,
        'createdAt': '2026-10-04T21:09:49.123456',
        'products': [
          {'id': 12, 'name': 'Giày Samba OG', 'price': 1250000.0, 'storeId': 7, 'storeName': 'Store A', 'available': true},
        ],
      });

      expect(message.senderSide, ChatSide.store);
      expect(message.aiGenerated, isTrue);
      expect(message.senderUserId, isNull);
      expect(message.products.single.name, 'Giày Samba OG');
      expect(message.products.single.price, 1250000);
      expect(message.sentAt.hour, 21);
      expect(MessageBubble.senderLabelOf(message), 'Trợ lý AI');
    });

    test('tin của nhân viên ghi tên kèm vai trò', () {
      final message = ChatMessageModel.fromJson({
        'id': 10,
        'conversationId': 1,
        'senderSide': 'STORE',
        'senderUserId': 5,
        'senderName': 'Nhân viên A',
        'senderRole': 'STAFF',
        'content': 'Còn hàng ạ',
        'createdAt': '2026-10-04T21:10:00',
      });

      expect(message.products, isEmpty);
      expect(message.aiGenerated, isFalse);
      expect(MessageBubble.senderLabelOf(message), 'Nhân viên A · Nhân viên');
    });

    test('cuộc trò chuyện nhìn từ phía cửa hàng có cờ chuyển giao', () {
      final conversation = ConversationModel.fromJson({
        'id': 1,
        'storeId': 7,
        'storeName': 'Store A',
        'customerId': 3,
        'customerName': 'Khách 001',
        'mySide': 'STORE',
        'unread': 2,
        'needsStaff': true,
        'handoffReason': 'Khách muốn huỷ đơn',
        'lastSenderSide': 'CUSTOMER',
        'lastMessage': 'Huỷ đơn giúp mình',
        'lastMessageAt': '2026-10-04T21:10:00',
      });

      expect(conversation.isCustomerView, isFalse);
      expect(conversation.counterpartName, 'Khách 001');
      expect(conversation.needsStaff, isTrue);
      expect(conversation.unread, 2);
      expect(conversation.lastSentByMe, isFalse);
    });

    test('khung WebSocket: đọc MESSAGE, bỏ qua PONG và loại lạ', () {
      final event = ChatEventModel.fromJson({
        'type': 'MESSAGE',
        'conversation': {'id': 1, 'storeId': 7, 'storeName': 'Store A', 'customerId': 3, 'mySide': 'CUSTOMER'},
        'message': {'id': 5, 'conversationId': 1, 'senderSide': 'CUSTOMER', 'content': 'hi', 'createdAt': '2026-10-04T10:00:00'},
      });

      expect(event?.type, ChatEventType.message);
      expect(event?.message?.content, 'hi');
      expect(ChatEventModel.fromJson({'type': 'PONG'}), isNull);
      expect(ChatEventModel.fromJson({'type': 'CONNECTED'})?.type, ChatEventType.connected);
    });

    test('địa chỉ WebSocket suy ra từ địa chỉ API', () {
      expect(
        ChatSocket.endpoint('http://192.168.1.16:8080/elsa-store/api', 'tok').toString(),
        'ws://192.168.1.16:8080/elsa-store/api/ws/chat?token=tok',
      );
      expect(
        ChatSocket.endpoint('https://shop.example.com/elsa-store/api', 'tok').toString(),
        'wss://shop.example.com/elsa-store/api/ws/chat?token=tok',
      );
    });

    test('mốc thời gian gọn của hộp thư', () {
      final now = DateTime(2026, 10, 4, 15, 0);

      expect(Fmt.chatTime(DateTime(2026, 10, 4, 9, 5), now: now), '09:05');
      expect(Fmt.chatTime(DateTime(2026, 10, 3, 22, 0), now: now), 'Hôm qua');
      expect(Fmt.chatTime(DateTime(2026, 10, 1, 8, 0), now: now), 'T5');
      expect(Fmt.chatTime(DateTime(2026, 8, 12), now: now), '12/08');
      expect(Fmt.chatTime(DateTime(2025, 8, 12), now: now), '12/08/25');
      expect(Fmt.chatTime(null), '');
    });

    test('nhãn ngày giữa các tin', () {
      final now = DateTime(2026, 10, 4);

      expect(ChatDateDivider.label(DateTime(2026, 10, 4, 1), now: now), 'Hôm nay');
      expect(ChatDateDivider.label(DateTime(2026, 10, 3), now: now), 'Hôm qua');
    });

    test('deep link chat', () {
      expect(AppLink.parse('elsastore://chat/12'), const ChatLink(12));
      expect(AppLink.parse('elsastore://chat/abc'), isNull);
    });
  });

  group('ChatCubit', () {
    late _FakeChatRepository repo;
    late ChatSocket socket;
    late ChatCubit cubit;

    setUp(() {
      repo = _FakeChatRepository(history: [_message(1), _message(2, side: ChatSide.store, content: 'chào anh')]);
      socket = _socket();
      cubit = _cubit(repo, socket);
    });

    tearDown(() => cubit.close());

    test('mở cuộc trò chuyện: tải tin mới nhất trước và đánh dấu đã đọc', () async {
      await cubit.start(1);
      await _settle();

      expect(cubit.state.status, ViewStatus.success);
      expect(cubit.state.messages.map((m) => m.id), [2, 1]);
      expect(repo.reads, 1);
      expect(cubit.state.conversation?.unread, 0);
    });

    test('gửi tin: hiện bản chờ rồi thay bằng tin thật, kèm sản phẩm', () async {
      await cubit.start(1);
      await cubit.send('  Mình muốn hỏi sản phẩm này ', products: const [_product]);

      expect(cubit.state.pending, isEmpty);
      expect(cubit.state.messages.first.content, 'Mình muốn hỏi sản phẩm này');
      expect(repo.sent.single.productIds, [12]);
      expect(repo.sent.single.askAi, isFalse);
      expect(cubit.state.assistantThinking, isFalse);
    });

    test('gửi ảnh: bản chờ có ảnh xem trước, thay bằng tin thật có ảnh; lỗi thì gửi lại được', () async {
      await cubit.start(1);
      final photos = [PickedImage(name: 'a.png', bytes: Uint8List(3)), PickedImage(name: 'b.png', bytes: Uint8List(3))];
      repo.failSend = true;
      await cubit.sendImages(photos, caption: ' Màu này ');
      expect(cubit.state.pending.single.images, hasLength(2));
      expect(cubit.state.pending.single.failed, isTrue);

      repo.failSend = false;
      await cubit.resend(cubit.state.pending.single.localId);
      expect(cubit.state.pending, isEmpty);
      expect(cubit.state.messages.first.images, ['/uploads/chat/a.png', '/uploads/chat/b.png']);
      expect(repo.sentImages.single.caption, 'Màu này');
      expect(repo.sent, isEmpty, reason: 'không gửi thành tin chữ');
    });

    test('gửi lỗi: giữ bản chờ đánh dấu lỗi, gửi lại được', () async {
      await cubit.start(1);
      repo.failSend = true;
      await cubit.send('Còn hàng không');

      expect(cubit.state.pending.single.failed, isTrue);
      expect(cubit.state.messages.length, 2);

      repo.failSend = false;
      await cubit.resend(cubit.state.pending.single.localId);

      expect(cubit.state.pending, isEmpty);
      expect(cubit.state.messages.first.content, 'Còn hàng không');
    });

    test('bỏ tin gửi lỗi', () async {
      await cubit.start(1);
      repo.failSend = true;
      await cubit.send('x');
      cubit.discard(cubit.state.pending.single.localId);

      expect(cubit.state.pending, isEmpty);
    });

    test('tin trống không được gửi', () async {
      await cubit.start(1);
      await cubit.send('   ');

      expect(repo.sent, isEmpty);
      expect(cubit.state.pending, isEmpty);
    });

    test('hỏi trợ lý AI: hiện "đang soạn" tới khi câu trả lời về qua socket', () async {
      await cubit.start(1);
      await cubit.send('Gợi ý giày dưới 2 triệu', askAi: true);

      expect(repo.sent.single.askAi, isTrue);
      expect(cubit.state.assistantThinking, isTrue);

      socket.debugEmit(ChatEvent(
        type: ChatEventType.message,
        conversation: _conversation(unread: 1),
        message: _message(200, side: ChatSide.store, content: 'Em gợi ý Giày Samba OG', ai: true, products: const [_product]),
      ));
      await _settle();

      expect(cubit.state.assistantThinking, isFalse);
      expect(cubit.state.messages.first.aiGenerated, isTrue);
      expect(cubit.state.messages.first.products.single.id, 12);
    });

    test('tin thường không bật "đang soạn"', () async {
      await cubit.start(1);
      await cubit.send('Chào shop');

      expect(cubit.state.assistantThinking, isFalse);
    });

    test('tin của cuộc khác bị bỏ qua', () async {
      await cubit.start(1);
      socket.debugEmit(ChatEvent(
        type: ChatEventType.message,
        conversation: _conversation(id: 2),
        message: _message(300, conversationId: 2),
      ));
      await _settle();

      expect(cubit.state.messages.any((m) => m.id == 300), isFalse);
    });

    test('tin của chính mình về qua socket trước REST thì bỏ bản chờ, không hiện hai lần', () async {
      await cubit.start(1);
      repo
        ..gate = Completer<void>()
        ..nextId = 150;
      final sending = cubit.send('Chào shop');
      await _settle();
      expect(cubit.state.pending.single.failed, isFalse);

      socket.debugEmit(ChatEvent(
        type: ChatEventType.message,
        conversation: _conversation(),
        message: _message(150, content: 'Chào shop'),
      ));
      await _settle();

      // Bản chờ đã nhường chỗ cho tin thật ngay khi tin về qua socket.
      expect(cubit.state.pending, isEmpty);
      expect(cubit.state.messages.where((m) => m.id == 150).length, 1);

      repo.gate!.complete();
      await sending;

      expect(cubit.state.pending, isEmpty);
      expect(cubit.state.messages.where((m) => m.content == 'Chào shop').length, 1);
    });

    test('tin của phía bên kia đến thì đánh dấu đã đọc', () async {
      await cubit.start(1);
      await _settle();
      final readsBefore = repo.reads;
      repo.conversation = _conversation(unread: 1);

      socket.debugEmit(ChatEvent(
        type: ChatEventType.message,
        conversation: _conversation(unread: 1),
        message: _message(400, side: ChatSide.store, content: 'Cửa hàng trả lời'),
      ));
      await Future<void>.delayed(const Duration(milliseconds: 600));

      expect(repo.reads, greaterThan(readsBefore));
    });

    test('nối lại socket: tải lại để lấy tin đã lỡ', () async {
      await cubit.start(1);
      repo.history.add(_message(500, side: ChatSide.store, content: 'tin lỡ'));
      socket.debugEmit(const ChatEvent(type: ChatEventType.connected));
      await _settle();

      expect(cubit.state.messages.first.content, 'tin lỡ');
    });

    test('tải tin cũ hơn theo trang', () async {
      repo = _FakeChatRepository(history: [for (var i = 1; i <= 45; i++) _message(i)]);
      cubit = _cubit(repo, socket);
      await cubit.start(1);

      expect(cubit.state.messages.length, 30);
      expect(cubit.state.hasOlder, isTrue);

      await cubit.loadOlder();

      expect(cubit.state.messages.length, 45);
      expect(cubit.state.hasOlder, isFalse);
    });
  });

  group('Hộp thư', () {
    late _FakeChatRepository repo;
    late ChatSocket socket;
    late ConversationsCubit cubit;

    setUp(() async {
      repo = _FakeChatRepository();
      repo.conversation = _conversation(id: 1, lastMessage: 'cũ');
      socket = _socket();
      cubit = ConversationsCubit(GetConversations(repo), socket);
      await cubit.start(asCustomer: true);
    });

    tearDown(() => cubit.close());

    test('tải danh sách', () {
      expect(cubit.state.items.single.id, 1);
    });

    test('tin mới đẩy cuộc trò chuyện lên đầu', () async {
      socket.debugEmit(ChatEvent(
        type: ChatEventType.message,
        conversation: _conversation(id: 2, unread: 1, lastMessage: 'mới'),
        message: _message(9, conversationId: 2),
      ));
      await _settle();

      expect(cubit.state.items.map((c) => c.id), [2, 1]);
      expect(cubit.state.total, 2);
    });

    test('đã đọc cập nhật số chưa đọc tại chỗ', () async {
      socket.debugEmit(ChatEvent(type: ChatEventType.read, conversation: _conversation(id: 1, unread: 0)));
      await _settle();

      expect(cubit.state.items.single.unread, 0);
    });

    test('sự kiện nhìn từ phía cửa hàng không lẫn vào hộp thư của khách', () async {
      socket.debugEmit(ChatEvent(
        type: ChatEventType.message,
        conversation: _conversation(id: 3, mySide: ChatSide.store),
        message: _message(10, conversationId: 3),
      ));
      await _settle();

      expect(cubit.state.items.map((c) => c.id), [1]);
    });
  });

  group('ChatHub', () {
    Session session(Role role, {Store? store}) =>
        Session(userId: 1, role: role, username: 'user01', store: store);

    test('quản trị viên và chủ cửa hàng chưa được duyệt không nối kênh chat', () {
      final repo = _FakeChatRepository();
      final socket = _socket();
      final hub = ChatHub(socket, ChatUnreadCubit(GetChatUnreadCount(repo)));

      hub.onSession(session(Role.admin));
      expect(socket.connection.value, ChatConnection.offline);

      hub.onSession(session(
        Role.storeOwner,
        store: const Store(id: 1, name: 'Elsa', approvalStatus: ApprovalStatus.pending),
      ));
      expect(socket.connection.value, ChatConnection.offline);

      hub.onSession(null);
      expect(socket.connection.value, ChatConnection.offline);
    });

    test('theo dõi cuộc trò chuyện đang mở', () {
      final hub = ChatHub(_socket(), ChatUnreadCubit(GetChatUnreadCount(_FakeChatRepository())));

      expect(hub.isViewing(5), isFalse);
      hub.activeConversationId = 5;
      expect(hub.isViewing(5), isTrue);
      hub.onSession(null);
      expect(hub.isViewing(5), isFalse);
    });

    test('đếm tin chưa đọc', () async {
      final unread = ChatUnreadCubit(GetChatUnreadCount(_FakeChatRepository()));

      await unread.refresh();
      expect(unread.state, 4);
      unread.reset();
      expect(unread.state, 0);
    });
  });

  group('Trợ lý mua sắm', () {
    test('gửi câu hỏi kèm lịch sử trước đó, nhận lời tư vấn kèm sản phẩm', () async {
      final repo = _FakeAiRepository();
      final cubit = ShoppingAssistantCubit(AskShoppingAssistant(repo));

      await cubit.ask('Gợi ý giày dưới 2 triệu');
      await cubit.ask('Còn màu đen không?');

      expect(repo.questions, ['Gợi ý giày dưới 2 triệu', 'Còn màu đen không?']);
      expect(repo.histories.first, isEmpty);
      expect(repo.histories.last.map((t) => t.content), ['Gợi ý giày dưới 2 triệu', 'Em gợi ý Giày Samba OG']);
      expect(cubit.state.turns.length, 4);
      expect(cubit.state.turns[1].products.single.id, 12);
      expect(cubit.state.sending, isFalse);
      await cubit.close();
    });

    test('lỗi: hiện lượt lỗi và không đưa vào lịch sử lần sau', () async {
      final repo = _FakeAiRepository(fail: true);
      final cubit = ShoppingAssistantCubit(AskShoppingAssistant(repo));

      await cubit.ask('Gợi ý giày');

      expect(cubit.state.turns.last.failed, isTrue);
      expect(cubit.state.sending, isFalse);
      await cubit.close();
    });

    test('câu hỏi trống bị bỏ qua và làm mới được', () async {
      final repo = _FakeAiRepository();
      final cubit = ShoppingAssistantCubit(AskShoppingAssistant(repo));

      await cubit.ask('   ');
      expect(repo.questions, isEmpty);
      await cubit.ask('hi');
      cubit.reset();
      expect(cubit.state.turns, isEmpty);
      await cubit.close();
    });

    test('lịch sử gửi lên bỏ lượt lỗi và đặt đúng vai', () async {
      final api = _FakeAiApi();
      final repository = AiRepositoryImpl(api);

      await repository.ask('còn màu đen không', const [
        AiTurn(fromUser: true, content: 'gợi ý giày'),
        AiTurn(fromUser: false, content: 'Em gợi ý Giày Samba'),
        AiTurn(fromUser: false, content: 'lỗi mạng', failed: true),
      ]);

      expect(api.lastAsk, {
        'question': 'còn màu đen không',
        'history': [
          {'role': 'user', 'content': 'gợi ý giày'},
          {'role': 'assistant', 'content': 'Em gợi ý Giày Samba'},
        ],
      });
    });
  });
}

class _FakeAiRepository implements AiRepository {
  _FakeAiRepository({this.fail = false});

  final bool fail;
  final questions = <String>[];
  final histories = <List<AiTurn>>[];

  @override
  Future<AiSuggestion> ask(String question, List<AiTurn> history) async {
    questions.add(question);
    histories.add(history);
    if (fail) throw StateError('offline');
    return const AiSuggestion(content: 'Em gợi ý Giày Samba OG', products: [_product]);
  }

  @override
  Future<bool> enabled() async => true;

  @override
  Future<AiSuggestion> suggestReply(int conversationId) async => const AiSuggestion(content: 'nháp');

  @override
  Future<AiStoreSettings> settings() async =>
      const AiStoreSettings(storeId: 7, autoReply: false, aiEnabled: true, autoReplyDelaySeconds: 60);

  @override
  Future<AiStoreSettings> setAutoReply(bool autoReply) async =>
      AiStoreSettings(storeId: 7, autoReply: autoReply, aiEnabled: true, autoReplyDelaySeconds: 60);

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class _FakeAiApi implements AiApi {
  Map<String, dynamic>? lastAsk;

  @override
  Future<ApiResponse> ask(Map<String, dynamic> body) async {
    lastAsk = body;
    return const ApiResponse(success: true, code: 1000, data: {'content': 'ok'});
  }

  @override
  Future<ApiResponse> status() async =>
      const ApiResponse(success: true, code: 1000, data: {'enabled': true});

  @override
  Future<ApiResponse> suggestReply(int conversationId) => throw UnimplementedError();

  @override
  Future<ApiResponse> settings() => throw UnimplementedError();

  @override
  Future<ApiResponse> updateSettings(Map<String, dynamic> body) => throw UnimplementedError();

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

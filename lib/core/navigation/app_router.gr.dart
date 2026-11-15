// dart format width=80
// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// AutoRouterGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

part of 'app_router.dart';

/// generated route for
/// [AccountsScreen]
class AccountsRoute extends PageRouteInfo<void> {
  const AccountsRoute({List<PageRouteInfo>? children})
    : super(AccountsRoute.name, initialChildren: children);

  static const String name = 'AccountsRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const AccountsScreen();
    },
  );
}

/// generated route for
/// [AddressBookScreen]
class AddressBookRoute extends PageRouteInfo<AddressBookRouteArgs> {
  AddressBookRoute({
    Key? key,
    bool selecting = false,
    int? selectedId,
    List<PageRouteInfo>? children,
  }) : super(
         AddressBookRoute.name,
         args: AddressBookRouteArgs(
           key: key,
           selecting: selecting,
           selectedId: selectedId,
         ),
         initialChildren: children,
       );

  static const String name = 'AddressBookRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<AddressBookRouteArgs>(
        orElse: () => const AddressBookRouteArgs(),
      );
      return AddressBookScreen(
        key: args.key,
        selecting: args.selecting,
        selectedId: args.selectedId,
      );
    },
  );
}

class AddressBookRouteArgs {
  const AddressBookRouteArgs({
    this.key,
    this.selecting = false,
    this.selectedId,
  });

  final Key? key;

  final bool selecting;

  final int? selectedId;

  @override
  String toString() {
    return 'AddressBookRouteArgs{key: $key, selecting: $selecting, selectedId: $selectedId}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! AddressBookRouteArgs) return false;
    return key == other.key &&
        selecting == other.selecting &&
        selectedId == other.selectedId;
  }

  @override
  int get hashCode => key.hashCode ^ selecting.hashCode ^ selectedId.hashCode;
}

/// generated route for
/// [AddressFormScreen]
class AddressFormRoute extends PageRouteInfo<AddressFormRouteArgs> {
  AddressFormRoute({
    Key? key,
    ShippingAddress? initial,
    List<PageRouteInfo>? children,
  }) : super(
         AddressFormRoute.name,
         args: AddressFormRouteArgs(key: key, initial: initial),
         initialChildren: children,
       );

  static const String name = 'AddressFormRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<AddressFormRouteArgs>(
        orElse: () => const AddressFormRouteArgs(),
      );
      return AddressFormScreen(key: args.key, initial: args.initial);
    },
  );
}

class AddressFormRouteArgs {
  const AddressFormRouteArgs({this.key, this.initial});

  final Key? key;

  final ShippingAddress? initial;

  @override
  String toString() {
    return 'AddressFormRouteArgs{key: $key, initial: $initial}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! AddressFormRouteArgs) return false;
    return key == other.key && initial == other.initial;
  }

  @override
  int get hashCode => key.hashCode ^ initial.hashCode;
}

/// generated route for
/// [AdminShellScreen]
class AdminShellRoute extends PageRouteInfo<void> {
  const AdminShellRoute({List<PageRouteInfo>? children})
    : super(AdminShellRoute.name, initialChildren: children);

  static const String name = 'AdminShellRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const AdminShellScreen();
    },
  );
}

/// generated route for
/// [BannerFormScreen]
class BannerFormRoute extends PageRouteInfo<BannerFormRouteArgs> {
  BannerFormRoute({Key? key, HomeBanner? banner, List<PageRouteInfo>? children})
    : super(
        BannerFormRoute.name,
        args: BannerFormRouteArgs(key: key, banner: banner),
        initialChildren: children,
      );

  static const String name = 'BannerFormRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<BannerFormRouteArgs>(
        orElse: () => const BannerFormRouteArgs(),
      );
      return BannerFormScreen(key: args.key, banner: args.banner);
    },
  );
}

class BannerFormRouteArgs {
  const BannerFormRouteArgs({this.key, this.banner});

  final Key? key;

  final HomeBanner? banner;

  @override
  String toString() {
    return 'BannerFormRouteArgs{key: $key, banner: $banner}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! BannerFormRouteArgs) return false;
    return key == other.key && banner == other.banner;
  }

  @override
  int get hashCode => key.hashCode ^ banner.hashCode;
}

/// generated route for
/// [BannerManagementScreen]
class BannerManagementRoute extends PageRouteInfo<void> {
  const BannerManagementRoute({List<PageRouteInfo>? children})
    : super(BannerManagementRoute.name, initialChildren: children);

  static const String name = 'BannerManagementRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const BannerManagementScreen();
    },
  );
}

/// generated route for
/// [CartPageScreen]
class CartPageRoute extends PageRouteInfo<void> {
  const CartPageRoute({List<PageRouteInfo>? children})
    : super(CartPageRoute.name, initialChildren: children);

  static const String name = 'CartPageRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const CartPageScreen();
    },
  );
}

/// generated route for
/// [CategoryManagementScreen]
class CategoryManagementRoute extends PageRouteInfo<void> {
  const CategoryManagementRoute({List<PageRouteInfo>? children})
    : super(CategoryManagementRoute.name, initialChildren: children);

  static const String name = 'CategoryManagementRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const CategoryManagementScreen();
    },
  );
}

/// generated route for
/// [ChangePasswordScreen]
class ChangePasswordRoute extends PageRouteInfo<void> {
  const ChangePasswordRoute({List<PageRouteInfo>? children})
    : super(ChangePasswordRoute.name, initialChildren: children);

  static const String name = 'ChangePasswordRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const ChangePasswordScreen();
    },
  );
}

/// generated route for
/// [ChatInboxScreen]
class ChatInboxRoute extends PageRouteInfo<void> {
  const ChatInboxRoute({List<PageRouteInfo>? children})
    : super(ChatInboxRoute.name, initialChildren: children);

  static const String name = 'ChatInboxRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const ChatInboxScreen();
    },
  );
}

/// generated route for
/// [ChatScreen]
class ChatRoute extends PageRouteInfo<ChatRouteArgs> {
  ChatRoute({
    Key? key,
    required int conversationId,
    Conversation? initial,
    String? draft,
    ChatProduct? attachProduct,
    List<PageRouteInfo>? children,
  }) : super(
         ChatRoute.name,
         args: ChatRouteArgs(
           key: key,
           conversationId: conversationId,
           initial: initial,
           draft: draft,
           attachProduct: attachProduct,
         ),
         rawPathParams: {'id': conversationId},
         initialChildren: children,
       );

  static const String name = 'ChatRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final pathParams = data.inheritedPathParams;
      final args = data.argsAs<ChatRouteArgs>(
        orElse: () => ChatRouteArgs(conversationId: pathParams.getInt('id')),
      );
      return ChatScreen(
        key: args.key,
        conversationId: args.conversationId,
        initial: args.initial,
        draft: args.draft,
        attachProduct: args.attachProduct,
      );
    },
  );
}

class ChatRouteArgs {
  const ChatRouteArgs({
    this.key,
    required this.conversationId,
    this.initial,
    this.draft,
    this.attachProduct,
  });

  final Key? key;

  final int conversationId;

  final Conversation? initial;

  final String? draft;

  final ChatProduct? attachProduct;

  @override
  String toString() {
    return 'ChatRouteArgs{key: $key, conversationId: $conversationId, initial: $initial, draft: $draft, attachProduct: $attachProduct}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! ChatRouteArgs) return false;
    return key == other.key &&
        conversationId == other.conversationId &&
        initial == other.initial &&
        draft == other.draft &&
        attachProduct == other.attachProduct;
  }

  @override
  int get hashCode =>
      key.hashCode ^
      conversationId.hashCode ^
      initial.hashCode ^
      draft.hashCode ^
      attachProduct.hashCode;
}

/// generated route for
/// [CheckoutScreen]
class CheckoutRoute extends PageRouteInfo<CheckoutRouteArgs> {
  CheckoutRoute({
    Key? key,
    required List<CheckoutLine> lines,
    bool fromCart = false,
    List<PageRouteInfo>? children,
  }) : super(
         CheckoutRoute.name,
         args: CheckoutRouteArgs(key: key, lines: lines, fromCart: fromCart),
         initialChildren: children,
       );

  static const String name = 'CheckoutRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<CheckoutRouteArgs>();
      return CheckoutScreen(
        key: args.key,
        lines: args.lines,
        fromCart: args.fromCart,
      );
    },
  );
}

class CheckoutRouteArgs {
  const CheckoutRouteArgs({
    this.key,
    required this.lines,
    this.fromCart = false,
  });

  final Key? key;

  final List<CheckoutLine> lines;

  final bool fromCart;

  @override
  String toString() {
    return 'CheckoutRouteArgs{key: $key, lines: $lines, fromCart: $fromCart}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! CheckoutRouteArgs) return false;
    return key == other.key &&
        const ListEquality<CheckoutLine>().equals(lines, other.lines) &&
        fromCart == other.fromCart;
  }

  @override
  int get hashCode =>
      key.hashCode ^
      const ListEquality<CheckoutLine>().hash(lines) ^
      fromCart.hashCode;
}

/// generated route for
/// [CoinsScreen]
class CoinsRoute extends PageRouteInfo<void> {
  const CoinsRoute({List<PageRouteInfo>? children})
    : super(CoinsRoute.name, initialChildren: children);

  static const String name = 'CoinsRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const CoinsScreen();
    },
  );
}

/// generated route for
/// [CompareScreen]
class CompareRoute extends PageRouteInfo<void> {
  const CompareRoute({List<PageRouteInfo>? children})
    : super(CompareRoute.name, initialChildren: children);

  static const String name = 'CompareRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const CompareScreen();
    },
  );
}

/// generated route for
/// [CreateOrderScreen]
class CreateOrderRoute extends PageRouteInfo<void> {
  const CreateOrderRoute({List<PageRouteInfo>? children})
    : super(CreateOrderRoute.name, initialChildren: children);

  static const String name = 'CreateOrderRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const CreateOrderScreen();
    },
  );
}

/// generated route for
/// [CustomerFormScreen]
class CustomerFormRoute extends PageRouteInfo<CustomerFormRouteArgs> {
  CustomerFormRoute({
    Key? key,
    Customer? customer,
    List<PageRouteInfo>? children,
  }) : super(
         CustomerFormRoute.name,
         args: CustomerFormRouteArgs(key: key, customer: customer),
         initialChildren: children,
       );

  static const String name = 'CustomerFormRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<CustomerFormRouteArgs>(
        orElse: () => const CustomerFormRouteArgs(),
      );
      return CustomerFormScreen(key: args.key, customer: args.customer);
    },
  );
}

class CustomerFormRouteArgs {
  const CustomerFormRouteArgs({this.key, this.customer});

  final Key? key;

  final Customer? customer;

  @override
  String toString() {
    return 'CustomerFormRouteArgs{key: $key, customer: $customer}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! CustomerFormRouteArgs) return false;
    return key == other.key && customer == other.customer;
  }

  @override
  int get hashCode => key.hashCode ^ customer.hashCode;
}

/// generated route for
/// [CustomerSegmentsScreen]
class CustomerSegmentsRoute extends PageRouteInfo<void> {
  const CustomerSegmentsRoute({List<PageRouteInfo>? children})
    : super(CustomerSegmentsRoute.name, initialChildren: children);

  static const String name = 'CustomerSegmentsRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const CustomerSegmentsScreen();
    },
  );
}

/// generated route for
/// [CustomersScreen]
class CustomersRoute extends PageRouteInfo<CustomersRouteArgs> {
  CustomersRoute({
    Key? key,
    bool embedded = false,
    List<PageRouteInfo>? children,
  }) : super(
         CustomersRoute.name,
         args: CustomersRouteArgs(key: key, embedded: embedded),
         initialChildren: children,
       );

  static const String name = 'CustomersRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<CustomersRouteArgs>(
        orElse: () => const CustomersRouteArgs(),
      );
      return CustomersScreen(key: args.key, embedded: args.embedded);
    },
  );
}

class CustomersRouteArgs {
  const CustomersRouteArgs({this.key, this.embedded = false});

  final Key? key;

  final bool embedded;

  @override
  String toString() {
    return 'CustomersRouteArgs{key: $key, embedded: $embedded}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! CustomersRouteArgs) return false;
    return key == other.key && embedded == other.embedded;
  }

  @override
  int get hashCode => key.hashCode ^ embedded.hashCode;
}

/// generated route for
/// [FollowingStoresScreen]
class FollowingStoresRoute extends PageRouteInfo<void> {
  const FollowingStoresRoute({List<PageRouteInfo>? children})
    : super(FollowingStoresRoute.name, initialChildren: children);

  static const String name = 'FollowingStoresRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const FollowingStoresScreen();
    },
  );
}

/// generated route for
/// [HomeScreen]
class HomeRoute extends PageRouteInfo<void> {
  const HomeRoute({List<PageRouteInfo>? children})
    : super(HomeRoute.name, initialChildren: children);

  static const String name = 'HomeRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const HomeScreen();
    },
  );
}

/// generated route for
/// [InventoryScreen]
class InventoryRoute extends PageRouteInfo<InventoryRouteArgs> {
  InventoryRoute({
    Key? key,
    StockFilter initialFilter = StockFilter.all,
    List<PageRouteInfo>? children,
  }) : super(
         InventoryRoute.name,
         args: InventoryRouteArgs(key: key, initialFilter: initialFilter),
         initialChildren: children,
       );

  static const String name = 'InventoryRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<InventoryRouteArgs>(
        orElse: () => const InventoryRouteArgs(),
      );
      return InventoryScreen(key: args.key, initialFilter: args.initialFilter);
    },
  );
}

class InventoryRouteArgs {
  const InventoryRouteArgs({this.key, this.initialFilter = StockFilter.all});

  final Key? key;

  final StockFilter initialFilter;

  @override
  String toString() {
    return 'InventoryRouteArgs{key: $key, initialFilter: $initialFilter}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! InventoryRouteArgs) return false;
    return key == other.key && initialFilter == other.initialFilter;
  }

  @override
  int get hashCode => key.hashCode ^ initialFilter.hashCode;
}

/// generated route for
/// [LoginScreen]
class LoginRoute extends PageRouteInfo<LoginRouteArgs> {
  LoginRoute({
    Key? key,
    bool popOnSuccess = false,
    List<PageRouteInfo>? children,
  }) : super(
         LoginRoute.name,
         args: LoginRouteArgs(key: key, popOnSuccess: popOnSuccess),
         initialChildren: children,
       );

  static const String name = 'LoginRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<LoginRouteArgs>(
        orElse: () => const LoginRouteArgs(),
      );
      return LoginScreen(key: args.key, popOnSuccess: args.popOnSuccess);
    },
  );
}

class LoginRouteArgs {
  const LoginRouteArgs({this.key, this.popOnSuccess = false});

  final Key? key;

  final bool popOnSuccess;

  @override
  String toString() {
    return 'LoginRouteArgs{key: $key, popOnSuccess: $popOnSuccess}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! LoginRouteArgs) return false;
    return key == other.key && popOnSuccess == other.popOnSuccess;
  }

  @override
  int get hashCode => key.hashCode ^ popOnSuccess.hashCode;
}

/// generated route for
/// [MainBottomNavScreen]
class MainBottomNavRoute extends PageRouteInfo<void> {
  const MainBottomNavRoute({List<PageRouteInfo>? children})
    : super(MainBottomNavRoute.name, initialChildren: children);

  static const String name = 'MainBottomNavRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const MainBottomNavScreen();
    },
  );
}

/// generated route for
/// [MemberFormScreen]
class MemberFormRoute extends PageRouteInfo<void> {
  const MemberFormRoute({List<PageRouteInfo>? children})
    : super(MemberFormRoute.name, initialChildren: children);

  static const String name = 'MemberFormRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const MemberFormScreen();
    },
  );
}

/// generated route for
/// [MembersScreen]
class MembersRoute extends PageRouteInfo<void> {
  const MembersRoute({List<PageRouteInfo>? children})
    : super(MembersRoute.name, initialChildren: children);

  static const String name = 'MembersRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const MembersScreen();
    },
  );
}

/// generated route for
/// [NewPasswordScreen]
class NewPasswordRoute extends PageRouteInfo<NewPasswordRouteArgs> {
  NewPasswordRoute({
    Key? key,
    required String identifier,
    required String code,
    List<PageRouteInfo>? children,
  }) : super(
         NewPasswordRoute.name,
         args: NewPasswordRouteArgs(
           key: key,
           identifier: identifier,
           code: code,
         ),
         initialChildren: children,
       );

  static const String name = 'NewPasswordRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<NewPasswordRouteArgs>();
      return NewPasswordScreen(
        key: args.key,
        identifier: args.identifier,
        code: args.code,
      );
    },
  );
}

class NewPasswordRouteArgs {
  const NewPasswordRouteArgs({
    this.key,
    required this.identifier,
    required this.code,
  });

  final Key? key;

  final String identifier;

  final String code;

  @override
  String toString() {
    return 'NewPasswordRouteArgs{key: $key, identifier: $identifier, code: $code}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! NewPasswordRouteArgs) return false;
    return key == other.key &&
        identifier == other.identifier &&
        code == other.code;
  }

  @override
  int get hashCode => key.hashCode ^ identifier.hashCode ^ code.hashCode;
}

/// generated route for
/// [NotificationSettingsScreen]
class NotificationSettingsRoute extends PageRouteInfo<void> {
  const NotificationSettingsRoute({List<PageRouteInfo>? children})
    : super(NotificationSettingsRoute.name, initialChildren: children);

  static const String name = 'NotificationSettingsRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const NotificationSettingsScreen();
    },
  );
}

/// generated route for
/// [NotificationSetupScreen]
class NotificationSetupRoute extends PageRouteInfo<void> {
  const NotificationSetupRoute({List<PageRouteInfo>? children})
    : super(NotificationSetupRoute.name, initialChildren: children);

  static const String name = 'NotificationSetupRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const NotificationSetupScreen();
    },
  );
}

/// generated route for
/// [NotificationsScreen]
class NotificationsRoute extends PageRouteInfo<void> {
  const NotificationsRoute({List<PageRouteInfo>? children})
    : super(NotificationsRoute.name, initialChildren: children);

  static const String name = 'NotificationsRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const NotificationsScreen();
    },
  );
}

/// generated route for
/// [OrderDetailScreen]
class OrderDetailRoute extends PageRouteInfo<OrderDetailRouteArgs> {
  OrderDetailRoute({
    Key? key,
    required int orderId,
    List<PageRouteInfo>? children,
  }) : super(
         OrderDetailRoute.name,
         args: OrderDetailRouteArgs(key: key, orderId: orderId),
         rawPathParams: {'id': orderId},
         initialChildren: children,
       );

  static const String name = 'OrderDetailRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final pathParams = data.inheritedPathParams;
      final args = data.argsAs<OrderDetailRouteArgs>(
        orElse: () => OrderDetailRouteArgs(orderId: pathParams.getInt('id')),
      );
      return OrderDetailScreen(key: args.key, orderId: args.orderId);
    },
  );
}

class OrderDetailRouteArgs {
  const OrderDetailRouteArgs({this.key, required this.orderId});

  final Key? key;

  final int orderId;

  @override
  String toString() {
    return 'OrderDetailRouteArgs{key: $key, orderId: $orderId}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! OrderDetailRouteArgs) return false;
    return key == other.key && orderId == other.orderId;
  }

  @override
  int get hashCode => key.hashCode ^ orderId.hashCode;
}

/// generated route for
/// [OrderResultScreen]
class OrderResultRoute extends PageRouteInfo<OrderResultRouteArgs> {
  OrderResultRoute({
    Key? key,
    required OrderResponse order,
    PaymentResult? payment,
    List<PageRouteInfo>? children,
  }) : super(
         OrderResultRoute.name,
         args: OrderResultRouteArgs(key: key, order: order, payment: payment),
         initialChildren: children,
       );

  static const String name = 'OrderResultRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<OrderResultRouteArgs>();
      return OrderResultScreen(
        key: args.key,
        order: args.order,
        payment: args.payment,
      );
    },
  );
}

class OrderResultRouteArgs {
  const OrderResultRouteArgs({this.key, required this.order, this.payment});

  final Key? key;

  final OrderResponse order;

  final PaymentResult? payment;

  @override
  String toString() {
    return 'OrderResultRouteArgs{key: $key, order: $order, payment: $payment}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! OrderResultRouteArgs) return false;
    return key == other.key && order == other.order && payment == other.payment;
  }

  @override
  int get hashCode => key.hashCode ^ order.hashCode ^ payment.hashCode;
}

/// generated route for
/// [OrdersScreen]
class OrdersRoute extends PageRouteInfo<OrdersRouteArgs> {
  OrdersRoute({
    Key? key,
    bool embedded = false,
    int initialFilter = 0,
    List<PageRouteInfo>? children,
  }) : super(
         OrdersRoute.name,
         args: OrdersRouteArgs(
           key: key,
           embedded: embedded,
           initialFilter: initialFilter,
         ),
         initialChildren: children,
       );

  static const String name = 'OrdersRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<OrdersRouteArgs>(
        orElse: () => const OrdersRouteArgs(),
      );
      return OrdersScreen(
        key: args.key,
        embedded: args.embedded,
        initialFilter: args.initialFilter,
      );
    },
  );
}

class OrdersRouteArgs {
  const OrdersRouteArgs({
    this.key,
    this.embedded = false,
    this.initialFilter = 0,
  });

  final Key? key;

  final bool embedded;

  final int initialFilter;

  @override
  String toString() {
    return 'OrdersRouteArgs{key: $key, embedded: $embedded, initialFilter: $initialFilter}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! OrdersRouteArgs) return false;
    return key == other.key &&
        embedded == other.embedded &&
        initialFilter == other.initialFilter;
  }

  @override
  int get hashCode => key.hashCode ^ embedded.hashCode ^ initialFilter.hashCode;
}

/// generated route for
/// [PasswordCodeScreen]
class PasswordCodeRoute extends PageRouteInfo<PasswordCodeRouteArgs> {
  PasswordCodeRoute({
    Key? key,
    required String identifier,
    int resendAfterSeconds = 60,
    int validMinutes = 10,
    List<PageRouteInfo>? children,
  }) : super(
         PasswordCodeRoute.name,
         args: PasswordCodeRouteArgs(
           key: key,
           identifier: identifier,
           resendAfterSeconds: resendAfterSeconds,
           validMinutes: validMinutes,
         ),
         initialChildren: children,
       );

  static const String name = 'PasswordCodeRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<PasswordCodeRouteArgs>();
      return PasswordCodeScreen(
        key: args.key,
        identifier: args.identifier,
        resendAfterSeconds: args.resendAfterSeconds,
        validMinutes: args.validMinutes,
      );
    },
  );
}

class PasswordCodeRouteArgs {
  const PasswordCodeRouteArgs({
    this.key,
    required this.identifier,
    this.resendAfterSeconds = 60,
    this.validMinutes = 10,
  });

  final Key? key;

  final String identifier;

  final int resendAfterSeconds;

  final int validMinutes;

  @override
  String toString() {
    return 'PasswordCodeRouteArgs{key: $key, identifier: $identifier, resendAfterSeconds: $resendAfterSeconds, validMinutes: $validMinutes}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! PasswordCodeRouteArgs) return false;
    return key == other.key &&
        identifier == other.identifier &&
        resendAfterSeconds == other.resendAfterSeconds &&
        validMinutes == other.validMinutes;
  }

  @override
  int get hashCode =>
      key.hashCode ^
      identifier.hashCode ^
      resendAfterSeconds.hashCode ^
      validMinutes.hashCode;
}

/// generated route for
/// [PasswordRecoveryScreen]
class PasswordRecoveryRoute extends PageRouteInfo<PasswordRecoveryRouteArgs> {
  PasswordRecoveryRoute({
    Key? key,
    String initialIdentifier = '',
    List<PageRouteInfo>? children,
  }) : super(
         PasswordRecoveryRoute.name,
         args: PasswordRecoveryRouteArgs(
           key: key,
           initialIdentifier: initialIdentifier,
         ),
         initialChildren: children,
       );

  static const String name = 'PasswordRecoveryRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<PasswordRecoveryRouteArgs>(
        orElse: () => const PasswordRecoveryRouteArgs(),
      );
      return PasswordRecoveryScreen(
        key: args.key,
        initialIdentifier: args.initialIdentifier,
      );
    },
  );
}

class PasswordRecoveryRouteArgs {
  const PasswordRecoveryRouteArgs({this.key, this.initialIdentifier = ''});

  final Key? key;

  final String initialIdentifier;

  @override
  String toString() {
    return 'PasswordRecoveryRouteArgs{key: $key, initialIdentifier: $initialIdentifier}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! PasswordRecoveryRouteArgs) return false;
    return key == other.key && initialIdentifier == other.initialIdentifier;
  }

  @override
  int get hashCode => key.hashCode ^ initialIdentifier.hashCode;
}

/// generated route for
/// [ProductDetailFullScreen]
class ProductDetailFullRoute extends PageRouteInfo<ProductDetailFullRouteArgs> {
  ProductDetailFullRoute({
    Key? key,
    required ProductResponse product,
    List<PageRouteInfo>? children,
  }) : super(
         ProductDetailFullRoute.name,
         args: ProductDetailFullRouteArgs(key: key, product: product),
         initialChildren: children,
       );

  static const String name = 'ProductDetailFullRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<ProductDetailFullRouteArgs>();
      return ProductDetailFullScreen(key: args.key, product: args.product);
    },
  );
}

class ProductDetailFullRouteArgs {
  const ProductDetailFullRouteArgs({this.key, required this.product});

  final Key? key;

  final ProductResponse product;

  @override
  String toString() {
    return 'ProductDetailFullRouteArgs{key: $key, product: $product}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! ProductDetailFullRouteArgs) return false;
    return key == other.key && product == other.product;
  }

  @override
  int get hashCode => key.hashCode ^ product.hashCode;
}

/// generated route for
/// [ProductImagesScreen]
class ProductImagesRoute extends PageRouteInfo<ProductImagesRouteArgs> {
  ProductImagesRoute({
    Key? key,
    required int productId,
    String? productName,
    List<PageRouteInfo>? children,
  }) : super(
         ProductImagesRoute.name,
         args: ProductImagesRouteArgs(
           key: key,
           productId: productId,
           productName: productName,
         ),
         initialChildren: children,
       );

  static const String name = 'ProductImagesRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<ProductImagesRouteArgs>();
      return ProductImagesScreen(
        key: args.key,
        productId: args.productId,
        productName: args.productName,
      );
    },
  );
}

class ProductImagesRouteArgs {
  const ProductImagesRouteArgs({
    this.key,
    required this.productId,
    this.productName,
  });

  final Key? key;

  final int productId;

  final String? productName;

  @override
  String toString() {
    return 'ProductImagesRouteArgs{key: $key, productId: $productId, productName: $productName}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! ProductImagesRouteArgs) return false;
    return key == other.key &&
        productId == other.productId &&
        productName == other.productName;
  }

  @override
  int get hashCode => key.hashCode ^ productId.hashCode ^ productName.hashCode;
}

/// generated route for
/// [ProductImportScreen]
class ProductImportRoute extends PageRouteInfo<void> {
  const ProductImportRoute({List<PageRouteInfo>? children})
    : super(ProductImportRoute.name, initialChildren: children);

  static const String name = 'ProductImportRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const ProductImportScreen();
    },
  );
}

/// generated route for
/// [ProductManagementScreen]
class ProductManagementRoute extends PageRouteInfo<void> {
  const ProductManagementRoute({List<PageRouteInfo>? children})
    : super(ProductManagementRoute.name, initialChildren: children);

  static const String name = 'ProductManagementRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const ProductManagementScreen();
    },
  );
}

/// generated route for
/// [ProductQuestionsScreen]
class ProductQuestionsRoute extends PageRouteInfo<ProductQuestionsRouteArgs> {
  ProductQuestionsRoute({
    Key? key,
    required int productId,
    String? productName,
    List<PageRouteInfo>? children,
  }) : super(
         ProductQuestionsRoute.name,
         args: ProductQuestionsRouteArgs(
           key: key,
           productId: productId,
           productName: productName,
         ),
         initialChildren: children,
       );

  static const String name = 'ProductQuestionsRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<ProductQuestionsRouteArgs>();
      return ProductQuestionsScreen(
        key: args.key,
        productId: args.productId,
        productName: args.productName,
      );
    },
  );
}

class ProductQuestionsRouteArgs {
  const ProductQuestionsRouteArgs({
    this.key,
    required this.productId,
    this.productName,
  });

  final Key? key;

  final int productId;

  final String? productName;

  @override
  String toString() {
    return 'ProductQuestionsRouteArgs{key: $key, productId: $productId, productName: $productName}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! ProductQuestionsRouteArgs) return false;
    return key == other.key &&
        productId == other.productId &&
        productName == other.productName;
  }

  @override
  int get hashCode => key.hashCode ^ productId.hashCode ^ productName.hashCode;
}

/// generated route for
/// [ProductReviewsScreen]
class ProductReviewsRoute extends PageRouteInfo<ProductReviewsRouteArgs> {
  ProductReviewsRoute({
    Key? key,
    required int productId,
    String? productName,
    bool onlyWithImages = false,
    List<PageRouteInfo>? children,
  }) : super(
         ProductReviewsRoute.name,
         args: ProductReviewsRouteArgs(
           key: key,
           productId: productId,
           productName: productName,
           onlyWithImages: onlyWithImages,
         ),
         initialChildren: children,
       );

  static const String name = 'ProductReviewsRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<ProductReviewsRouteArgs>();
      return ProductReviewsScreen(
        key: args.key,
        productId: args.productId,
        productName: args.productName,
        onlyWithImages: args.onlyWithImages,
      );
    },
  );
}

class ProductReviewsRouteArgs {
  const ProductReviewsRouteArgs({
    this.key,
    required this.productId,
    this.productName,
    this.onlyWithImages = false,
  });

  final Key? key;

  final int productId;

  final String? productName;

  final bool onlyWithImages;

  @override
  String toString() {
    return 'ProductReviewsRouteArgs{key: $key, productId: $productId, productName: $productName, onlyWithImages: $onlyWithImages}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! ProductReviewsRouteArgs) return false;
    return key == other.key &&
        productId == other.productId &&
        productName == other.productName &&
        onlyWithImages == other.onlyWithImages;
  }

  @override
  int get hashCode =>
      key.hashCode ^
      productId.hashCode ^
      productName.hashCode ^
      onlyWithImages.hashCode;
}

/// generated route for
/// [ProductVariantManagementScreen]
class ProductVariantManagementRoute
    extends PageRouteInfo<ProductVariantManagementRouteArgs> {
  ProductVariantManagementRoute({
    Key? key,
    required int productId,
    String? productName,
    String? description,
    double? basePrice,
    String? categoryName,
    List<PageRouteInfo>? children,
  }) : super(
         ProductVariantManagementRoute.name,
         args: ProductVariantManagementRouteArgs(
           key: key,
           productId: productId,
           productName: productName,
           description: description,
           basePrice: basePrice,
           categoryName: categoryName,
         ),
         initialChildren: children,
       );

  static const String name = 'ProductVariantManagementRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<ProductVariantManagementRouteArgs>();
      return ProductVariantManagementScreen(
        key: args.key,
        productId: args.productId,
        productName: args.productName,
        description: args.description,
        basePrice: args.basePrice,
        categoryName: args.categoryName,
      );
    },
  );
}

class ProductVariantManagementRouteArgs {
  const ProductVariantManagementRouteArgs({
    this.key,
    required this.productId,
    this.productName,
    this.description,
    this.basePrice,
    this.categoryName,
  });

  final Key? key;

  final int productId;

  final String? productName;

  final String? description;

  final double? basePrice;

  final String? categoryName;

  @override
  String toString() {
    return 'ProductVariantManagementRouteArgs{key: $key, productId: $productId, productName: $productName, description: $description, basePrice: $basePrice, categoryName: $categoryName}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! ProductVariantManagementRouteArgs) return false;
    return key == other.key &&
        productId == other.productId &&
        productName == other.productName &&
        description == other.description &&
        basePrice == other.basePrice &&
        categoryName == other.categoryName;
  }

  @override
  int get hashCode =>
      key.hashCode ^
      productId.hashCode ^
      productName.hashCode ^
      description.hashCode ^
      basePrice.hashCode ^
      categoryName.hashCode;
}

/// generated route for
/// [ProfileScreen]
class ProfileRoute extends PageRouteInfo<void> {
  const ProfileRoute({List<PageRouteInfo>? children})
    : super(ProfileRoute.name, initialChildren: children);

  static const String name = 'ProfileRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const ProfileScreen();
    },
  );
}

/// generated route for
/// [PromotionFormScreen]
class PromotionFormRoute extends PageRouteInfo<PromotionFormRouteArgs> {
  PromotionFormRoute({
    Key? key,
    Promotion? promotion,
    List<PageRouteInfo>? children,
  }) : super(
         PromotionFormRoute.name,
         args: PromotionFormRouteArgs(key: key, promotion: promotion),
         initialChildren: children,
       );

  static const String name = 'PromotionFormRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<PromotionFormRouteArgs>(
        orElse: () => const PromotionFormRouteArgs(),
      );
      return PromotionFormScreen(key: args.key, promotion: args.promotion);
    },
  );
}

class PromotionFormRouteArgs {
  const PromotionFormRouteArgs({this.key, this.promotion});

  final Key? key;

  final Promotion? promotion;

  @override
  String toString() {
    return 'PromotionFormRouteArgs{key: $key, promotion: $promotion}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! PromotionFormRouteArgs) return false;
    return key == other.key && promotion == other.promotion;
  }

  @override
  int get hashCode => key.hashCode ^ promotion.hashCode;
}

/// generated route for
/// [PromotionManagementScreen]
class PromotionManagementRoute extends PageRouteInfo<void> {
  const PromotionManagementRoute({List<PageRouteInfo>? children})
    : super(PromotionManagementRoute.name, initialChildren: children);

  static const String name = 'PromotionManagementRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const PromotionManagementScreen();
    },
  );
}

/// generated route for
/// [PurchaseOrderDetailScreen]
class PurchaseOrderDetailRoute
    extends PageRouteInfo<PurchaseOrderDetailRouteArgs> {
  PurchaseOrderDetailRoute({
    Key? key,
    required int purchaseOrderId,
    List<PageRouteInfo>? children,
  }) : super(
         PurchaseOrderDetailRoute.name,
         args: PurchaseOrderDetailRouteArgs(
           key: key,
           purchaseOrderId: purchaseOrderId,
         ),
         initialChildren: children,
       );

  static const String name = 'PurchaseOrderDetailRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<PurchaseOrderDetailRouteArgs>();
      return PurchaseOrderDetailScreen(
        key: args.key,
        purchaseOrderId: args.purchaseOrderId,
      );
    },
  );
}

class PurchaseOrderDetailRouteArgs {
  const PurchaseOrderDetailRouteArgs({this.key, required this.purchaseOrderId});

  final Key? key;

  final int purchaseOrderId;

  @override
  String toString() {
    return 'PurchaseOrderDetailRouteArgs{key: $key, purchaseOrderId: $purchaseOrderId}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! PurchaseOrderDetailRouteArgs) return false;
    return key == other.key && purchaseOrderId == other.purchaseOrderId;
  }

  @override
  int get hashCode => key.hashCode ^ purchaseOrderId.hashCode;
}

/// generated route for
/// [PurchaseOrderEditorScreen]
class PurchaseOrderEditorRoute
    extends PageRouteInfo<PurchaseOrderEditorRouteArgs> {
  PurchaseOrderEditorRoute({
    Key? key,
    int? purchaseOrderId,
    List<PageRouteInfo>? children,
  }) : super(
         PurchaseOrderEditorRoute.name,
         args: PurchaseOrderEditorRouteArgs(
           key: key,
           purchaseOrderId: purchaseOrderId,
         ),
         initialChildren: children,
       );

  static const String name = 'PurchaseOrderEditorRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<PurchaseOrderEditorRouteArgs>(
        orElse: () => const PurchaseOrderEditorRouteArgs(),
      );
      return PurchaseOrderEditorScreen(
        key: args.key,
        purchaseOrderId: args.purchaseOrderId,
      );
    },
  );
}

class PurchaseOrderEditorRouteArgs {
  const PurchaseOrderEditorRouteArgs({this.key, this.purchaseOrderId});

  final Key? key;

  final int? purchaseOrderId;

  @override
  String toString() {
    return 'PurchaseOrderEditorRouteArgs{key: $key, purchaseOrderId: $purchaseOrderId}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! PurchaseOrderEditorRouteArgs) return false;
    return key == other.key && purchaseOrderId == other.purchaseOrderId;
  }

  @override
  int get hashCode => key.hashCode ^ purchaseOrderId.hashCode;
}

/// generated route for
/// [PurchaseOrdersScreen]
class PurchaseOrdersRoute extends PageRouteInfo<void> {
  const PurchaseOrdersRoute({List<PageRouteInfo>? children})
    : super(PurchaseOrdersRoute.name, initialChildren: children);

  static const String name = 'PurchaseOrdersRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const PurchaseOrdersScreen();
    },
  );
}

/// generated route for
/// [QuickRepliesScreen]
class QuickRepliesRoute extends PageRouteInfo<void> {
  const QuickRepliesRoute({List<PageRouteInfo>? children})
    : super(QuickRepliesRoute.name, initialChildren: children);

  static const String name = 'QuickRepliesRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const QuickRepliesScreen();
    },
  );
}

/// generated route for
/// [ReferralScreen]
class ReferralRoute extends PageRouteInfo<void> {
  const ReferralRoute({List<PageRouteInfo>? children})
    : super(ReferralRoute.name, initialChildren: children);

  static const String name = 'ReferralRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const ReferralScreen();
    },
  );
}

/// generated route for
/// [RegisterScreen]
class RegisterRoute extends PageRouteInfo<void> {
  const RegisterRoute({List<PageRouteInfo>? children})
    : super(RegisterRoute.name, initialChildren: children);

  static const String name = 'RegisterRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const RegisterScreen();
    },
  );
}

/// generated route for
/// [ReportsScreen]
class ReportsRoute extends PageRouteInfo<ReportsRouteArgs> {
  ReportsRoute({
    Key? key,
    int? storeId,
    bool embedded = false,
    List<PageRouteInfo>? children,
  }) : super(
         ReportsRoute.name,
         args: ReportsRouteArgs(key: key, storeId: storeId, embedded: embedded),
         initialChildren: children,
       );

  static const String name = 'ReportsRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<ReportsRouteArgs>(
        orElse: () => const ReportsRouteArgs(),
      );
      return ReportsScreen(
        key: args.key,
        storeId: args.storeId,
        embedded: args.embedded,
      );
    },
  );
}

class ReportsRouteArgs {
  const ReportsRouteArgs({this.key, this.storeId, this.embedded = false});

  final Key? key;

  final int? storeId;

  final bool embedded;

  @override
  String toString() {
    return 'ReportsRouteArgs{key: $key, storeId: $storeId, embedded: $embedded}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! ReportsRouteArgs) return false;
    return key == other.key &&
        storeId == other.storeId &&
        embedded == other.embedded;
  }

  @override
  int get hashCode => key.hashCode ^ storeId.hashCode ^ embedded.hashCode;
}

/// generated route for
/// [ReturnDetailScreen]
class ReturnDetailRoute extends PageRouteInfo<ReturnDetailRouteArgs> {
  ReturnDetailRoute({Key? key, required int id, List<PageRouteInfo>? children})
    : super(
        ReturnDetailRoute.name,
        args: ReturnDetailRouteArgs(key: key, id: id),
        rawPathParams: {'id': id},
        initialChildren: children,
      );

  static const String name = 'ReturnDetailRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final pathParams = data.inheritedPathParams;
      final args = data.argsAs<ReturnDetailRouteArgs>(
        orElse: () => ReturnDetailRouteArgs(id: pathParams.getInt('id')),
      );
      return ReturnDetailScreen(key: args.key, id: args.id);
    },
  );
}

class ReturnDetailRouteArgs {
  const ReturnDetailRouteArgs({this.key, required this.id});

  final Key? key;

  final int id;

  @override
  String toString() {
    return 'ReturnDetailRouteArgs{key: $key, id: $id}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! ReturnDetailRouteArgs) return false;
    return key == other.key && id == other.id;
  }

  @override
  int get hashCode => key.hashCode ^ id.hashCode;
}

/// generated route for
/// [ReturnFormScreen]
class ReturnFormRoute extends PageRouteInfo<ReturnFormRouteArgs> {
  ReturnFormRoute({
    Key? key,
    required OrderResponse order,
    List<PageRouteInfo>? children,
  }) : super(
         ReturnFormRoute.name,
         args: ReturnFormRouteArgs(key: key, order: order),
         initialChildren: children,
       );

  static const String name = 'ReturnFormRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<ReturnFormRouteArgs>();
      return ReturnFormScreen(key: args.key, order: args.order);
    },
  );
}

class ReturnFormRouteArgs {
  const ReturnFormRouteArgs({this.key, required this.order});

  final Key? key;

  final OrderResponse order;

  @override
  String toString() {
    return 'ReturnFormRouteArgs{key: $key, order: $order}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! ReturnFormRouteArgs) return false;
    return key == other.key && order == other.order;
  }

  @override
  int get hashCode => key.hashCode ^ order.hashCode;
}

/// generated route for
/// [ReturnsScreen]
class ReturnsRoute extends PageRouteInfo<void> {
  const ReturnsRoute({List<PageRouteInfo>? children})
    : super(ReturnsRoute.name, initialChildren: children);

  static const String name = 'ReturnsRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const ReturnsScreen();
    },
  );
}

/// generated route for
/// [SearchScreen]
class SearchRoute extends PageRouteInfo<SearchRouteArgs> {
  SearchRoute({
    Key? key,
    String initialKeyword = '',
    bool showAll = false,
    int? initialCategoryId,
    List<PageRouteInfo>? children,
  }) : super(
         SearchRoute.name,
         args: SearchRouteArgs(
           key: key,
           initialKeyword: initialKeyword,
           showAll: showAll,
           initialCategoryId: initialCategoryId,
         ),
         initialChildren: children,
       );

  static const String name = 'SearchRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<SearchRouteArgs>(
        orElse: () => const SearchRouteArgs(),
      );
      return SearchScreen(
        key: args.key,
        initialKeyword: args.initialKeyword,
        showAll: args.showAll,
        initialCategoryId: args.initialCategoryId,
      );
    },
  );
}

class SearchRouteArgs {
  const SearchRouteArgs({
    this.key,
    this.initialKeyword = '',
    this.showAll = false,
    this.initialCategoryId,
  });

  final Key? key;

  final String initialKeyword;

  final bool showAll;

  final int? initialCategoryId;

  @override
  String toString() {
    return 'SearchRouteArgs{key: $key, initialKeyword: $initialKeyword, showAll: $showAll, initialCategoryId: $initialCategoryId}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! SearchRouteArgs) return false;
    return key == other.key &&
        initialKeyword == other.initialKeyword &&
        showAll == other.showAll &&
        initialCategoryId == other.initialCategoryId;
  }

  @override
  int get hashCode =>
      key.hashCode ^
      initialKeyword.hashCode ^
      showAll.hashCode ^
      initialCategoryId.hashCode;
}

/// generated route for
/// [SettingsScreen]
class SettingsRoute extends PageRouteInfo<void> {
  const SettingsRoute({List<PageRouteInfo>? children})
    : super(SettingsRoute.name, initialChildren: children);

  static const String name = 'SettingsRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const SettingsScreen();
    },
  );
}

/// generated route for
/// [ShoppingAssistantScreen]
class ShoppingAssistantRoute extends PageRouteInfo<void> {
  const ShoppingAssistantRoute({List<PageRouteInfo>? children})
    : super(ShoppingAssistantRoute.name, initialChildren: children);

  static const String name = 'ShoppingAssistantRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const ShoppingAssistantScreen();
    },
  );
}

/// generated route for
/// [SplashScreen]
class SplashRoute extends PageRouteInfo<void> {
  const SplashRoute({List<PageRouteInfo>? children})
    : super(SplashRoute.name, initialChildren: children);

  static const String name = 'SplashRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const SplashScreen();
    },
  );
}

/// generated route for
/// [StaffShellScreen]
class StaffShellRoute extends PageRouteInfo<void> {
  const StaffShellRoute({List<PageRouteInfo>? children})
    : super(StaffShellRoute.name, initialChildren: children);

  static const String name = 'StaffShellRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const StaffShellScreen();
    },
  );
}

/// generated route for
/// [StockHistoryScreen]
class StockHistoryRoute extends PageRouteInfo<StockHistoryRouteArgs> {
  StockHistoryRoute({
    Key? key,
    required int variantId,
    required String title,
    String options = '',
    List<PageRouteInfo>? children,
  }) : super(
         StockHistoryRoute.name,
         args: StockHistoryRouteArgs(
           key: key,
           variantId: variantId,
           title: title,
           options: options,
         ),
         initialChildren: children,
       );

  static const String name = 'StockHistoryRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<StockHistoryRouteArgs>();
      return StockHistoryScreen(
        key: args.key,
        variantId: args.variantId,
        title: args.title,
        options: args.options,
      );
    },
  );
}

class StockHistoryRouteArgs {
  const StockHistoryRouteArgs({
    this.key,
    required this.variantId,
    required this.title,
    this.options = '',
  });

  final Key? key;

  final int variantId;

  final String title;

  final String options;

  @override
  String toString() {
    return 'StockHistoryRouteArgs{key: $key, variantId: $variantId, title: $title, options: $options}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! StockHistoryRouteArgs) return false;
    return key == other.key &&
        variantId == other.variantId &&
        title == other.title &&
        options == other.options;
  }

  @override
  int get hashCode =>
      key.hashCode ^ variantId.hashCode ^ title.hashCode ^ options.hashCode;
}

/// generated route for
/// [StoreApprovalDetailScreen]
class StoreApprovalDetailRoute
    extends PageRouteInfo<StoreApprovalDetailRouteArgs> {
  StoreApprovalDetailRoute({
    Key? key,
    required int id,
    List<PageRouteInfo>? children,
  }) : super(
         StoreApprovalDetailRoute.name,
         args: StoreApprovalDetailRouteArgs(key: key, id: id),
         rawPathParams: {'id': id},
         initialChildren: children,
       );

  static const String name = 'StoreApprovalDetailRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final pathParams = data.inheritedPathParams;
      final args = data.argsAs<StoreApprovalDetailRouteArgs>(
        orElse: () => StoreApprovalDetailRouteArgs(id: pathParams.getInt('id')),
      );
      return StoreApprovalDetailScreen(key: args.key, id: args.id);
    },
  );
}

class StoreApprovalDetailRouteArgs {
  const StoreApprovalDetailRouteArgs({this.key, required this.id});

  final Key? key;

  final int id;

  @override
  String toString() {
    return 'StoreApprovalDetailRouteArgs{key: $key, id: $id}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! StoreApprovalDetailRouteArgs) return false;
    return key == other.key && id == other.id;
  }

  @override
  int get hashCode => key.hashCode ^ id.hashCode;
}

/// generated route for
/// [StoreApprovalsScreen]
class StoreApprovalsRoute extends PageRouteInfo<void> {
  const StoreApprovalsRoute({List<PageRouteInfo>? children})
    : super(StoreApprovalsRoute.name, initialChildren: children);

  static const String name = 'StoreApprovalsRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const StoreApprovalsScreen();
    },
  );
}

/// generated route for
/// [StoreInfoScreen]
class StoreInfoRoute extends PageRouteInfo<void> {
  const StoreInfoRoute({List<PageRouteInfo>? children})
    : super(StoreInfoRoute.name, initialChildren: children);

  static const String name = 'StoreInfoRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const StoreInfoScreen();
    },
  );
}

/// generated route for
/// [StorePageScreen]
class StorePageRoute extends PageRouteInfo<StorePageRouteArgs> {
  StorePageRoute({
    Key? key,
    required int storeId,
    List<PageRouteInfo>? children,
  }) : super(
         StorePageRoute.name,
         args: StorePageRouteArgs(key: key, storeId: storeId),
         rawPathParams: {'storeId': storeId},
         initialChildren: children,
       );

  static const String name = 'StorePageRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final pathParams = data.inheritedPathParams;
      final args = data.argsAs<StorePageRouteArgs>(
        orElse: () => StorePageRouteArgs(storeId: pathParams.getInt('storeId')),
      );
      return StorePageScreen(key: args.key, storeId: args.storeId);
    },
  );
}

class StorePageRouteArgs {
  const StorePageRouteArgs({this.key, required this.storeId});

  final Key? key;

  final int storeId;

  @override
  String toString() {
    return 'StorePageRouteArgs{key: $key, storeId: $storeId}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! StorePageRouteArgs) return false;
    return key == other.key && storeId == other.storeId;
  }

  @override
  int get hashCode => key.hashCode ^ storeId.hashCode;
}

/// generated route for
/// [StoreQuestionsScreen]
class StoreQuestionsRoute extends PageRouteInfo<void> {
  const StoreQuestionsRoute({List<PageRouteInfo>? children})
    : super(StoreQuestionsRoute.name, initialChildren: children);

  static const String name = 'StoreQuestionsRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const StoreQuestionsScreen();
    },
  );
}

/// generated route for
/// [StoreRegisterScreen]
class StoreRegisterRoute extends PageRouteInfo<void> {
  const StoreRegisterRoute({List<PageRouteInfo>? children})
    : super(StoreRegisterRoute.name, initialChildren: children);

  static const String name = 'StoreRegisterRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const StoreRegisterScreen();
    },
  );
}

/// generated route for
/// [StoreResubmitScreen]
class StoreResubmitRoute extends PageRouteInfo<StoreResubmitRouteArgs> {
  StoreResubmitRoute({
    Key? key,
    required Store store,
    List<PageRouteInfo>? children,
  }) : super(
         StoreResubmitRoute.name,
         args: StoreResubmitRouteArgs(key: key, store: store),
         initialChildren: children,
       );

  static const String name = 'StoreResubmitRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<StoreResubmitRouteArgs>();
      return StoreResubmitScreen(key: args.key, store: args.store);
    },
  );
}

class StoreResubmitRouteArgs {
  const StoreResubmitRouteArgs({this.key, required this.store});

  final Key? key;

  final Store store;

  @override
  String toString() {
    return 'StoreResubmitRouteArgs{key: $key, store: $store}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! StoreResubmitRouteArgs) return false;
    return key == other.key && store == other.store;
  }

  @override
  int get hashCode => key.hashCode ^ store.hashCode;
}

/// generated route for
/// [StoreReviewsScreen]
class StoreReviewsRoute extends PageRouteInfo<void> {
  const StoreReviewsRoute({List<PageRouteInfo>? children})
    : super(StoreReviewsRoute.name, initialChildren: children);

  static const String name = 'StoreReviewsRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const StoreReviewsScreen();
    },
  );
}

/// generated route for
/// [StoreShellScreen]
class StoreShellRoute extends PageRouteInfo<void> {
  const StoreShellRoute({List<PageRouteInfo>? children})
    : super(StoreShellRoute.name, initialChildren: children);

  static const String name = 'StoreShellRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const StoreShellScreen();
    },
  );
}

/// generated route for
/// [StoreStatusScreen]
class StoreStatusRoute extends PageRouteInfo<void> {
  const StoreStatusRoute({List<PageRouteInfo>? children})
    : super(StoreStatusRoute.name, initialChildren: children);

  static const String name = 'StoreStatusRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const StoreStatusScreen();
    },
  );
}

/// generated route for
/// [SupplierManagementScreen]
class SupplierManagementRoute extends PageRouteInfo<void> {
  const SupplierManagementRoute({List<PageRouteInfo>? children})
    : super(SupplierManagementRoute.name, initialChildren: children);

  static const String name = 'SupplierManagementRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const SupplierManagementScreen();
    },
  );
}

/// generated route for
/// [ViolationsScreen]
class ViolationsRoute extends PageRouteInfo<void> {
  const ViolationsRoute({List<PageRouteInfo>? children})
    : super(ViolationsRoute.name, initialChildren: children);

  static const String name = 'ViolationsRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const ViolationsScreen();
    },
  );
}

/// generated route for
/// [VnPayScreen]
class VnPayRoute extends PageRouteInfo<VnPayRouteArgs> {
  VnPayRoute({Key? key, required String url, List<PageRouteInfo>? children})
    : super(
        VnPayRoute.name,
        args: VnPayRouteArgs(key: key, url: url),
        initialChildren: children,
      );

  static const String name = 'VnPayRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<VnPayRouteArgs>();
      return VnPayScreen(key: args.key, url: args.url);
    },
  );
}

class VnPayRouteArgs {
  const VnPayRouteArgs({this.key, required this.url});

  final Key? key;

  final String url;

  @override
  String toString() {
    return 'VnPayRouteArgs{key: $key, url: $url}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! VnPayRouteArgs) return false;
    return key == other.key && url == other.url;
  }

  @override
  int get hashCode => key.hashCode ^ url.hashCode;
}

/// generated route for
/// [WishlistScreen]
class WishlistRoute extends PageRouteInfo<void> {
  const WishlistRoute({List<PageRouteInfo>? children})
    : super(WishlistRoute.name, initialChildren: children);

  static const String name = 'WishlistRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const WishlistScreen();
    },
  );
}

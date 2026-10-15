import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injector.dart';
import '../../../auth/presentation/session/session_cubit.dart';
import '../../../auth/presentation/widgets/signed_in_gate.dart';
import '../../../cart/presentation/cubit/cart_cubit.dart';
import '../../../cart/presentation/screens/cart_screen.dart';
import '../../../notification/services/notification_events.dart';
import '../../../orders/presentation/screens/orders_screen.dart';
import '../../../home/presentation/screens/home_screen.dart';
import '../../../profile/presentation/screens/profile_screen.dart';
import '../../../search/presentation/screens/search_screen.dart';

@RoutePage()
class MainBottomNavScreen extends StatefulWidget {
  const MainBottomNavScreen({super.key});

  @override
  State<MainBottomNavScreen> createState() => _MainBottomNavScreenState();
}

class _MainBottomNavScreenState extends State<MainBottomNavScreen> {
  int _currentIndex = 0;
  late final CartCubit _cartCubit;
  StreamSubscription<void>? _changes;

  // Xem cửa hàng không cần đăng nhập; đơn hàng và giỏ hàng cần tài khoản nên khách thấy lời mời đăng nhập
  // (màn thật chưa được dựng, không gọi API).
  final List<Widget> _screens = const [
    HomeScreen(),
    SignedInGate(
      title: 'Đơn hàng',
      message: 'Đăng nhập để xem và theo dõi các đơn hàng của bạn.',
      icon: Icons.receipt_long_outlined,
      child: OrdersScreen(embedded: true),
    ),
    SearchScreen(),
    SignedInGate(
      title: 'Giỏ hàng',
      message: 'Đăng nhập để lưu sản phẩm vào giỏ hàng và đặt hàng.',
      icon: Icons.shopping_bag_outlined,
      child: CartScreen(),
    ),
    ProfileScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _cartCubit = getIt<CartCubit>();
    // Vừa thêm vào giỏ / đặt hàng ở màn khác: giỏ đã từng tải thì tải lại cho khớp.
    _changes = getIt<NotificationEvents>().onChanged.listen((_) {
      if (_cartCubit.state.cart != null && getIt<SessionCubit>().session != null) _cartCubit.load();
    });
  }

  @override
  void dispose() {
    _changes?.cancel();
    _cartCubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _cartCubit,
      // Khách đăng nhập ngay từ tab Giỏ hàng: tải giỏ của tài khoản vừa vào.
      child: BlocListener<SessionCubit, SessionState>(
        listenWhen: (previous, current) =>
            previous.session == null && current.session != null,
        listener: (context, state) {
          if (_currentIndex == 3) _cartCubit.load();
        },
        child: Scaffold(
          body: IndexedStack(index: _currentIndex, children: _screens),
          bottomNavigationBar: Container(
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(color: Colors.grey.shade100, width: 1),
              ),
            ),
            child: BottomNavigationBar(
              currentIndex: _currentIndex,
              type: BottomNavigationBarType.fixed,
              backgroundColor: Colors.white,
              selectedItemColor: Colors.black, // Dong bo voi mau nut Login
              unselectedItemColor: Colors.grey.shade400,
              selectedLabelStyle: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
              unselectedLabelStyle: const TextStyle(fontSize: 12),
              elevation: 0,
              onTap: (index) {
                setState(() => _currentIndex = index);
                if (index == 3 && getIt<SessionCubit>().session != null) {
                  _cartCubit.load();
                }
              },
              items: const [
                BottomNavigationBarItem(
                  icon: Icon(Icons.home_outlined),
                  activeIcon: Icon(Icons.home),
                  label: 'Trang chủ',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.receipt_long_outlined),
                  activeIcon: Icon(Icons.receipt_long),
                  label: 'Đơn hàng',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.search_rounded),
                  label: 'Tìm kiếm',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.shopping_bag_outlined),
                  activeIcon: Icon(Icons.shopping_bag),
                  label: 'Giỏ hàng',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.person_outline),
                  activeIcon: Icon(Icons.person),
                  label: 'Tài khoản',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

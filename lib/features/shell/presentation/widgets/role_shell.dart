import 'package:flutter/material.dart';

import '../../../../core/color/app_colors.dart';

/// Một tab của khung làm việc theo vai trò.
class ShellTab {
  const ShellTab({
    required this.label,
    required this.icon,
    required this.activeIcon,
    required this.builder,
  });

  final String label;
  final IconData icon;
  final IconData activeIcon;
  final WidgetBuilder builder;
}

/// Khung làm việc có thanh điều hướng dưới. Tab chỉ được dựng (và gọi API) lần đầu khi người dùng mở tới,
/// sau đó giữ nguyên trạng thái.
class RoleShell extends StatefulWidget {
  const RoleShell({super.key, required this.tabs});

  final List<ShellTab> tabs;

  @override
  State<RoleShell> createState() => _RoleShellState();
}

class _RoleShellState extends State<RoleShell> {
  int _index = 0;
  late final Set<int> _visited = {0};

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: [
          for (var i = 0; i < widget.tabs.length; i++)
            _visited.contains(i) ? widget.tabs[i].builder(context) : const SizedBox.shrink(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        backgroundColor: AppColors.surface,
        onDestinationSelected: (value) => setState(() {
          _index = value;
          _visited.add(value);
        }),
        destinations: [
          for (final tab in widget.tabs)
            NavigationDestination(
              icon: Icon(tab.icon),
              selectedIcon: Icon(tab.activeIcon),
              label: tab.label,
            ),
        ],
      ),
    );
  }
}

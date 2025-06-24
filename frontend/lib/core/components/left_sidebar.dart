import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'ui_constants.dart';

class Sidebar extends StatefulWidget {
  final int selectedIndex;
  final Function(int) onTap;

  const Sidebar({
    super.key,
    required this.selectedIndex,
    required this.onTap,
  });

  @override
  State<Sidebar> createState() => _SidebarState();
}

class _SidebarState extends State<Sidebar> {
  int? _hoveredIndex;

  static const List<_SidebarItem> _menuItems = [
    _SidebarItem(icon: Icons.dashboard, label: 'Dashboard', route: '/dashboard'),
    _SidebarItem(icon: Icons.folder_open, label: 'Projects', route: '/projects'),
    _SidebarItem(icon: Icons.task_outlined, label: 'Tasks', route: '/tasks'),
    _SidebarItem(icon: Icons.check_circle_outline, label: 'Habits', route: '/habits'),
    _SidebarItem(icon: Icons.calendar_today_outlined, label: 'Calendar', route: '/calendar'),
    _SidebarItem(icon: Icons.insert_chart_outlined, label: 'Reports', route: '/reports'),
    _SidebarItem(icon: Icons.settings, label: 'Settings', route: '/settings'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 220,
      color: UIConstants.backgroundSidebar,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'Main Menu',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: UIConstants.textSecondary,
              ),
            ),
          ),
          ..._menuItems.asMap().entries.map((entry) {
            final index = entry.key;
            final item = entry.value;
            final isSelected = widget.selectedIndex == index;
            final isHovered = _hoveredIndex == index;

            Color backgroundColor = Colors.transparent;
            if (isSelected) {
              backgroundColor = UIConstants.primaryColor.withValues(alpha: 0.1);
            } else if (isHovered) {
              backgroundColor = UIConstants.primaryColor.withValues(alpha: 0.05);
            }

            return MouseRegion(
              onEnter: (_) => setState(() => _hoveredIndex = index),
              onExit: (_) => setState(() => _hoveredIndex = null),
              child: InkWell(
                onTap: () {
                  widget.onTap(index);
                  context.go(item.route);
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
                  color: backgroundColor,
                  child: Row(
                    children: [
                      Icon(
                        item.icon,
                        color: isSelected ? UIConstants.primaryColor : UIConstants.textSecondary,
                        size: 20,
                      ),
                      const SizedBox(width: 12),
                      Text(
                        item.label,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          color: isSelected ? UIConstants.primaryColor : UIConstants.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _SidebarItem {
  final IconData icon;
  final String label;
  final String route;

  const _SidebarItem({
    required this.icon,
    required this.label,
    required this.route,
  });
}
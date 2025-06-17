import 'package:flutter/material.dart';
import '../../core/components/left_sidebar.dart';

class MainView extends StatefulWidget {
  final Widget child;
  final String token;

  const MainView({
    super.key,
    required this.child,
    required this.token,
  });

  @override
  State<MainView> createState() => _MainViewState();
}

class _MainViewState extends State<MainView> {
  int _selectedIndex = 0;

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });

    // Optional: Navigation kannst du hier auch einbauen
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          Sidebar(
            selectedIndex: _selectedIndex,
            onTap: _onItemTapped,
            token: widget.token, // <- Falls Sidebar auch Token braucht
          ),
          Expanded(child: widget.child),
        ],
      ),
    );
  }
}

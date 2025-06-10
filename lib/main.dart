import 'package:flutter/material.dart';
import 'views/dashboard_view.dart';
import 'views/calendar_view.dart';
import 'views/task_view.dart';
import 'views/habit_view.dart';
import 'views/project_view.dart';

void main() => runApp(MyApp());

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Task App',
      home: MainView(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class MainView extends StatefulWidget {
  @override
  _MainViewState createState() => _MainViewState();
}

class _MainViewState extends State<MainView> {
  int _selectedIndex = 0;

  static final List<Widget> _views = <Widget>[
    DashboardView(),
    CalendarView(),
    ProjectView(),
    TaskView(),
    HabitView(),
  ];

  static final List<String> _routes = ['Dashboard', 'Calendar', 'Projects', 'Tasks', 'Habits'];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          Container(
            width: 200,
            color: Theme.of(context).primaryColorLight,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: List.generate(_views.length, (index) {
                return InkWell(
                  onTap: () => _onItemTapped(index),
                  child: Container(
                    padding: EdgeInsets.symmetric(vertical: 16, horizontal: 12),
                    color: _selectedIndex == index ? Colors.blue[50] : Colors.transparent,
                    child: Text(
                      _routes[index],
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: _selectedIndex == index ? FontWeight.bold : FontWeight.normal,
                        color: _selectedIndex == index ? Colors.blue : Colors.black,
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
          Expanded(child: _views[_selectedIndex]),
        ],
      ),
    );
  }
}

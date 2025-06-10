import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'habit_detailview.dart';

class HabitView extends StatefulWidget {
  @override
  _HabitViewState createState() => _HabitViewState();
}

class _HabitViewState extends State<HabitView> {
  String selectedFilter = 'All';

  final List<Map<String, dynamic>> allHabits = [
    {
      'title': 'Review finance report',
      'category': 'Daily',
      'label': 'Working Concept',
      'color': Colors.green,
    },
    {
      'title': 'Update website',
      'category': 'Weekly',
      'label': 'Website Redesign',
      'color': Colors.purple,
    },
    {
      'title': 'Review Pull requests',
      'category': 'Daily',
      'label': 'API Integration',
      'color': Colors.blue,
    },
    {
      'title': 'Test app on Android',
      'category': 'Weekly',
      'label': 'Mobile App',
      'color': Colors.orange,
    },
    {
      'title': 'Write documentation',
      'category': 'Daily',
      'label': 'User Manual',
      'color': Colors.indigo,
    },
  ];

  List<String> filters = ['All', 'Daily', 'Weekly'];

  void _showNewHabitDialog() {
    String name = '';
    String category = 'Daily';

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('New Habit'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                decoration: InputDecoration(labelText: 'Habit Name'),
                onChanged: (val) => name = val,
              ),
              DropdownButton<String>(
                value: category,
                items: ['Daily', 'Weekly'].map((String value) {
                  return DropdownMenuItem<String>(
                    value: value,
                    child: Text(value),
                  );
                }).toList(),
                onChanged: (val) {
                  if (val != null) setState(() => category = val);
                },
              )
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (name.isNotEmpty) {
                  setState(() {
                    allHabits.add({
                      'title': name,
                      'category': category,
                      'label': 'New',
                      'color': Colors.grey,
                    });
                  });
                  Navigator.pop(context);
                }
              },
              child: Text('Add'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    List<Map<String, dynamic>> visibleHabits = selectedFilter == 'All'
        ? allHabits
        : allHabits.where((h) => h['category'] == selectedFilter).toList();

    double dailyProgress = allHabits
        .where((h) => h['category'] == 'Daily')
        .length /
        allHabits.length;
    double weeklyProgress = allHabits
        .where((h) => h['category'] == 'Weekly')
        .length /
        allHabits.length;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Habits',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                ElevatedButton(
                  onPressed: _showNewHabitDialog,
                  child: Text('New Habit'),
                )
              ],
            ),
            SizedBox(height: 20),
            Row(
              children: filters.map((filter) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: ChoiceChip(
                    label: Text(filter),
                    selected: selectedFilter == filter,
                    onSelected: (_) => setState(() => selectedFilter = filter),
                  ),
                );
              }).toList(),
            ),
            SizedBox(height: 20),
            Text('Daily Habits'),
            LinearProgressIndicator(value: dailyProgress),
            SizedBox(height: 10),
            Text('Weekly Habits'),
            LinearProgressIndicator(value: weeklyProgress),
            SizedBox(height: 20),
            Expanded(
              child: ListView.builder(
                itemCount: visibleHabits.length,
                itemBuilder: (context, index) {
                  final habit = visibleHabits[index];
                  return Card(
                    margin: EdgeInsets.symmetric(vertical: 6),
                    child: ListTile(
                      title: Text(habit['title']),
                      subtitle: Text(habit['label']),
                      trailing: Container(
                        padding:
                        EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: habit['color'].withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          habit['category'],
                          style: TextStyle(color: habit['color']),
                        ),
                      ),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => HabitDetailPage(
                              title: habit['title'],
                              description: habit['label'],
                            ),
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

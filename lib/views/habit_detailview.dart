import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class HabitDetailPage extends StatefulWidget {
  final String title;
  final String description;

  const HabitDetailPage({
    Key? key,
    required this.title,
    required this.description,
  }) : super(key: key);

  @override
  _HabitDetailPageState createState() => _HabitDetailPageState();
}

class _HabitDetailPageState extends State<HabitDetailPage> {
  late String name;
  late String description;
  bool isEditing = false;

  Map<DateTime, bool> dailyCompletion = {};

  @override
  void initState() {
    super.initState();
    name = widget.title;
    description = widget.description;
    _generateDummyData();
  }

  void _generateDummyData() {
    DateTime today = DateTime.now();
    for (int i = 0; i < 30; i++) {
      DateTime date = today.subtract(Duration(days: i));
      dailyCompletion[DateTime(date.year, date.month, date.day)] = i % 3 != 0;
    }
  }

  int get successCount => dailyCompletion.values.where((e) => e).length;
  int get totalDays => dailyCompletion.length;

  int get streak {
    int count = 0;
    List<DateTime> sortedKeys = dailyCompletion.keys.toList()
      ..sort((a, b) => b.compareTo(a));
    for (DateTime date in sortedKeys) {
      if (dailyCompletion[date] == true) {
        count++;
      } else {
        break;
      }
    }
    return count;
  }

  void _toggleEditing() {
    setState(() => isEditing = !isEditing);
  }

  @override
  Widget build(BuildContext context) {
    double percentage = totalDays > 0 ? successCount / totalDays : 0;
    DateTime now = DateTime.now();
    int daysInMonth = DateUtils.getDaysInMonth(now.year, now.month);

    return Scaffold(
      appBar: AppBar(title: Text('Habit')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            isEditing
                ? TextField(
              decoration: InputDecoration(labelText: 'Name'),
              controller: TextEditingController(text: name),
              onChanged: (val) => name = val,
            )
                : Text(
              name,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            SizedBox(height: 8),
            isEditing
                ? TextField(
              decoration: InputDecoration(labelText: 'Description'),
              controller: TextEditingController(text: description),
              onChanged: (val) => description = val,
              maxLines: 3,
            )
                : Text(description),
            SizedBox(height: 12),
            Align(
              alignment: Alignment.centerRight,
              child: ElevatedButton(
                onPressed: _toggleEditing,
                child: Text(isEditing ? 'Save' : 'Edit'),
              ),
            ),
            SizedBox(height: 20),
            Text('Completion: ${(percentage * 100).toStringAsFixed(1)}%'),
            LinearProgressIndicator(value: percentage),
            SizedBox(height: 10),
            Text('Streak: $streak days in a row'),
            SizedBox(height: 20),
            Text('Current Month Overview:'),
            GridView.builder(
              shrinkWrap: true,
              physics: NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                crossAxisSpacing: 4,
                mainAxisSpacing: 4,
              ),
              itemCount: daysInMonth,
              itemBuilder: (context, index) {
                DateTime date = DateTime(now.year, now.month, index + 1);
                DateTime justDate = DateTime(date.year, date.month, date.day);
                bool? success = dailyCompletion[justDate];

                bool isFuture = justDate.isAfter(DateTime(now.year, now.month, now.day));

                return GestureDetector(
                  onTap: isFuture
                      ? null
                      : () {
                    setState(() {
                      if (success == null || success == false) {
                        dailyCompletion[justDate] = true;
                      } else {
                        dailyCompletion[justDate] = false;
                      }
                    });
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: isFuture
                          ? Colors.grey.withOpacity(0.1)
                          : success == true
                          ? Colors.green.withOpacity(0.2)
                          : success == false
                          ? Colors.red.withOpacity(0.2)
                          : Colors.grey.withOpacity(0.1),
                      border: Border.all(color: Colors.grey),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    alignment: Alignment.center,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('${index + 1}'),
                        Icon(
                          isFuture
                              ? Icons.lock_outline
                              : success == true
                              ? Icons.check_circle_outline
                              : success == false
                              ? Icons.cancel_outlined
                              : Icons.help_outline,
                          size: 16,
                          color: isFuture
                              ? Colors.grey
                              : success == true
                              ? Colors.green
                              : success == false
                              ? Colors.red
                              : Colors.grey,
                        )
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'models/habit.dart';
import 'services/habit_service.dart';

class HabitListWidget extends StatelessWidget {
  final HabitService habitService;

  const HabitListWidget({super.key, required this.habitService});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Habit>>(
      future: habitService.fetchHabits(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        } else if (snapshot.hasError) {
          return Center(child: Text('Fehler: ${snapshot.error}'));
        } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(child: Text('Keine Habits gefunden'));
        } else {
          final habits = snapshot.data!;
          return ListView.builder(
            itemCount: habits.length,
            itemBuilder: (context, index) {
              final habit = habits[index];
              return ListTile(
                title: Text(habit.title),
                subtitle: Text(habit.description),
                trailing: Text('XP: ${habit.xp}, Streak: ${habit.streak}'),
              );
            },
          );
        }
      },
    );
  }
}
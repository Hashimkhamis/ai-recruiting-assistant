import 'package:flutter/material.dart';
import '../../models/habit.dart';
import '../../services/habit_service.dart';

class HabitView extends StatefulWidget {
  const HabitView({super.key});

  @override
  State<HabitView> createState() => _HabitViewState();
}

class _HabitViewState extends State<HabitView> {
  late Future<List<Habit>> _habits;

  @override
  void initState() {
    super.initState();
    _habits = HabitService().fetchHabits();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Habits')),
      body: FutureBuilder<List<Habit>>(
        future: _habits,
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
                  leading: const Icon(Icons.star),
                  title: Text(habit.title),
                  subtitle: Text(habit.description),
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('XP: ${habit.xp}'),
                      Text('Streak: ${habit.streak}'),
                    ],
                  ),
                );
              },
            );
          }
        },
      ),
    );
  }
}
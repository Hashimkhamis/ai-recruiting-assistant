import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../models/habit.dart';
import '../services/habit_service.dart';
import '../widgets/habit_calendar.dart';
import '../widgets/last_7_days_tracker.dart';
import '../widgets/stat_card.dart';
import 'package:intl/intl.dart';

class HabitDetailView extends StatefulWidget {
  final int habitId;
  final String token;

  const HabitDetailView({
    super.key,
    required this.habitId,
    required this.token,
  });

  @override
  State<HabitDetailView> createState() => _HabitDetailViewState();
}

class _HabitDetailViewState extends State<HabitDetailView> {
  Habit? _habit;
  bool _isLoading = true;
  String? _error;
  DateTime _calendarMonth;

  _HabitDetailViewState() : _calendarMonth = DateTime.now();

  @override
  void initState() {
    super.initState();
    _fetchHabitData();
  }

  Future<void> _fetchHabitData() async {
    try {
      final habitData = await HabitService(widget.token).getHabit(widget.habitId);
      if (mounted) {
        setState(() {
          _habit = Habit.fromJson(habitData);
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = 'Failed to load habit: $e';
          _isLoading = false;
        });
      }
    }
  }

  void _onMonthChanged(DateTime newMonth) {
    setState(() {
      _calendarMonth = newMonth;
    });
  }

  void _refreshHabit(DateTime completionDate) {
    if (_habit == null) return;

    setState(() {
      final completions = _habit!.completionDates.map((d) => DateUtils.dateOnly(d)).toSet();
      if (completions.contains(DateUtils.dateOnly(completionDate))) {
        _habit!.completionDates.removeWhere((d) => DateUtils.isSameDay(d, completionDate));
      } else {
        _habit!.completionDates.add(completionDate);
      }
    });
  }

  int _calculateStreak(List<DateTime> dates) {
    if (dates.isEmpty) {
      return 0;
    }

    // Use a Set of date-only values for efficient lookups and to handle duplicates.
    final completionDays = dates.map((d) => DateUtils.dateOnly(d)).toSet();

    int streak = 0;
    // Start from today.
    DateTime checkDate = DateUtils.dateOnly(DateTime.now());

    // If the habit wasn't completed today, the streak is based on completions up to yesterday.
    if (!completionDays.contains(checkDate)) {
      checkDate = checkDate.subtract(const Duration(days: 1));
    }

    // Loop backwards from checkDate as long as the days are in our set.
    while (completionDays.contains(checkDate)) {
      streak++;
      checkDate = checkDate.subtract(const Duration(days: 1));
    }

    return streak;
  }

  double _calculateCompletionRate(List<DateTime> dates) {
    if (dates.isEmpty) return 0.0;
    final firstCompletion = dates.reduce((a,b) => a.isBefore(b) ? a : b);
    final daysSinceStart = DateTime.now().difference(firstCompletion).inDays + 1;
    if (daysSinceStart <= 0) return 0.0;
    return dates.length / daysSinceStart;
  }

  String _calculateBestDay(List<DateTime> dates) {
    if (dates.isEmpty) return 'N/A';
    
    final dayCounts = <int, int>{};
    for (var date in dates) {
      dayCounts.update(date.weekday, (value) => value + 1, ifAbsent: () => 1);
    }
    
    if (dayCounts.isEmpty) return 'N/A';
    
    final bestDayInt = dayCounts.entries.reduce((a, b) => a.value > b.value ? a : b).key;
    
    // Using intl to get the full day name
    return DateFormat('EEEE').format(DateTime(2023, 1, 1 + bestDayInt));
  }

  int _calculateLast7Days(List<DateTime> dates) {
    final sevenDaysAgo = DateTime.now().subtract(const Duration(days: 7));
    return dates.where((date) => date.isAfter(sevenDaysAgo)).length;
  }

  int _calculateLast7Weeks(List<DateTime> dates) {
    if (dates.isEmpty) return 0;

    final completionWeeks = dates.map((d) {
      final dayOfYear = int.parse(DateFormat('D').format(d));
      // Simple week of year calculation
      return (dayOfYear / 7).ceil();
    }).toSet();

    int count = 0;
    for (int i = 0; i < 7; i++) {
      final week = DateTime.now().subtract(Duration(days: i * 7));
      final dayOfYear = int.parse(DateFormat('D').format(week));
      final weekOfYear = (dayOfYear / 7).ceil();
      if (completionWeeks.contains(weekOfYear)) {
        count++;
      }
    }
    return count;
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(child: Text(_error!));
    }

    if (_habit == null) {
      return const Center(child: Text('Habit not found.'));
    }

    final habit = _habit!;
    final streak = _calculateStreak(habit.completionDates);
    final completionRate = _calculateCompletionRate(habit.completionDates);
    final bestDay = _calculateBestDay(habit.completionDates);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            habit.title,
            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            habit.description,
            style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              const Chip(
                label: Text('Active'),
                backgroundColor: Colors.greenAccent,
              ),
              const Spacer(),
              OutlinedButton(onPressed: () {}, child: const Text('Edit')),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: () => _deleteHabit(context, habit.id),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                child: const Text('Delete'),
              ),
            ],
          ),
          const SizedBox(height: 24),
          
          // Completion Rate
          Text('${(completionRate * 100).toStringAsFixed(0)}% Completion rate', style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: completionRate,
            backgroundColor: Colors.grey.shade300,
            valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF6A5AE0)),
            minHeight: 8,
            borderRadius: BorderRadius.circular(4),
          ),
          const SizedBox(height: 24),

          // Stats
          Row(
            children: [
              StatCard(
                title: 'Best day',
                child: Text(bestDay, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(width: 16),
              StatCard(
                title: 'Streak',
                child: Text('$streak', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(width: 16),
              habit.frequency.toLowerCase() == 'weekly'
                  ? StatCard(
                      title: 'Last 7 Weeks',
                      child: Text(
                        '${_calculateLast7Weeks(habit.completionDates)}',
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                    )
                  : StatCard(
                      title: 'Last 7 Days',
                      child: Last7DaysTracker(
                          completionDates: habit.completionDates),
                    ),
            ],
          ),
          const SizedBox(height: 24),

          // Calendar
          HabitCalendar(
            completedDays: habit.completionDates.toSet(),
            month: _calendarMonth,
            onMonthChanged: _onMonthChanged,
            habitId: habit.id,
            token: widget.token,
            frequency: habit.frequency,
            onCompletionChanged: (date) => _refreshHabit(date),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteHabit(BuildContext context, int habitId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Habit?'),
        content: const Text('This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await HabitService(widget.token).deleteHabit(habitId);
        if (mounted) {
          context.go('/habits');
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed to delete habit: $e')),
          );
        }
      }
    }
  }
} 
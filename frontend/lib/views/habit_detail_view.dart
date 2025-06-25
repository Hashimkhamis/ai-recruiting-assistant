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

  double _calculateMonthlyCompletionRate(List<DateTime> dates, DateTime month, String frequency) {
    final year = month.year;
    final monthNum = month.month;
    if (frequency.toLowerCase() == 'weekly') {
      // Find all Mondays in this month
      int mondaysInMonth = 0;
      DateTime firstDay = DateTime(year, monthNum, 1);
      DateTime lastDay = DateTime(year, monthNum + 1, 0);
      for (DateTime d = firstDay;
          !d.isAfter(lastDay);
          d = d.add(const Duration(days: 1))) {
        if (d.weekday == DateTime.monday) mondaysInMonth++;
      }
      if (mondaysInMonth == 0) return 0.0;
      final completedMondays = dates.where((d) =>
        d.year == year && d.month == monthNum && d.weekday == DateTime.monday).length;
      return completedMondays / mondaysInMonth;
    } else {
      // Daily: percent of days in month completed
      int daysInMonth = DateUtils.getDaysInMonth(year, monthNum);
      if (daysInMonth == 0) return 0.0;
      final completedDays = dates.where((d) => d.year == year && d.month == monthNum).map((d) => d.day).toSet().length;
      return completedDays / daysInMonth;
    }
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
    final streak = habit.streak;
    final completionRate = _calculateMonthlyCompletionRate(habit.completionDates, _calendarMonth, habit.frequency);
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
              Chip(
                label: Text(habit.active ? 'Active' : 'Inactive'),
                backgroundColor: habit.active ? Colors.greenAccent : Colors.grey,
              ),
              const Spacer(),
              OutlinedButton(
                onPressed: () async {
                  if (_habit == null) return;
                  final updated = await showDialog<bool>(
                    context: context,
                    builder: (context) => EditHabitDialog(
                      token: widget.token,
                      habit: _habit!,
                    ),
                  );
                  if (updated == true) {
                    _fetchHabitData();
                  }
                },
                child: const Text('Edit'),
              ),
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
          Text('${(completionRate * 100).toStringAsFixed(0)}% Completion rate (for ${DateFormat.yMMM().format(_calendarMonth)})', style: const TextStyle(fontWeight: FontWeight.bold)),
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
            onCompletionChanged: (date) => _fetchHabitData(),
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

class EditHabitDialog extends StatefulWidget {
  final String token;
  final Habit habit;

  const EditHabitDialog({super.key, required this.token, required this.habit});

  @override
  State<EditHabitDialog> createState() => _EditHabitDialogState();
}

class _EditHabitDialogState extends State<EditHabitDialog> {
  final _formKey = GlobalKey<FormState>();
  late String _title;
  late String _description;
  late String _frequency;
  bool _isLoading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _title = widget.habit.title;
    _description = widget.habit.description;
    _frequency = widget.habit.frequency[0].toUpperCase() + widget.habit.frequency.substring(1).toLowerCase();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Edit Habit'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                initialValue: _title,
                decoration: const InputDecoration(labelText: 'Name'),
                validator: (value) => value == null || value.isEmpty ? 'Please enter a name' : null,
                onSaved: (value) => _title = value ?? '',
              ),
              TextFormField(
                initialValue: _description,
                decoration: const InputDecoration(labelText: 'Description'),
                validator: (value) => value == null || value.isEmpty ? 'Please enter a description' : null,
                onSaved: (value) => _description = value ?? '',
              ),
              DropdownButtonFormField<String>(
                value: _frequency,
                decoration: const InputDecoration(labelText: 'Frequency'),
                items: const [
                  DropdownMenuItem(value: 'Daily', child: Text('Daily')),
                  DropdownMenuItem(value: 'Weekly', child: Text('Weekly')),
                ],
                onChanged: (value) => setState(() => _frequency = value ?? 'Daily'),
              ),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8.0),
                  child: Text(_error!, style: const TextStyle(color: Colors.red)),
                ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isLoading ? null : () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _isLoading ? null : _submit,
          child: _isLoading ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)) : const Text('Save'),
        ),
      ],
    );
  }

  void _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    _formKey.currentState!.save();
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      await HabitService(widget.token).updateHabit(widget.habit.id, {
        'title': _title,
        'description': _description,
        'frequency': _frequency.toLowerCase(),
      });
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      setState(() {
        _isLoading = false;
        _error = 'Failed to update habit';
      });
    }
  }
} 
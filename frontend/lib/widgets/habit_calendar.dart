import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/habit_service.dart';

class HabitCalendar extends StatefulWidget {
  final Set<DateTime> completedDays;
  final DateTime month;
  final int habitId;
  final String token;
  final String frequency;
  final ValueChanged<DateTime>? onCompletionChanged;
  final ValueChanged<DateTime>? onMonthChanged;

  const HabitCalendar({
    super.key,
    required this.completedDays,
    required this.month,
    required this.habitId,
    required this.token,
    required this.frequency,
    this.onCompletionChanged,
    this.onMonthChanged,
  });

  @override
  State<HabitCalendar> createState() => _HabitCalendarState();
}

class _HabitCalendarState extends State<HabitCalendar> {
  late Set<DateTime> _completedDays;
  late DateTime _currentMonth;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _completedDays = Set.from(widget.completedDays);
    _currentMonth = widget.month;
  }

  @override
  void didUpdateWidget(HabitCalendar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.completedDays != widget.completedDays) {
      _completedDays = Set.from(widget.completedDays);
    }
  }

  bool _isMonday(DateTime date) {
    return date.weekday == DateTime.monday;
  }

  DateTime _getMondayOfWeek(DateTime date) {
    return date.subtract(Duration(days: date.weekday - DateTime.monday));
  }

  bool _isWeekCompleted(DateTime date) {
    if (widget.frequency.toLowerCase() != 'weekly') return false;
    final mondayOfWeek = _getMondayOfWeek(date);
    return _completedDays.any((d) => DateUtils.isSameDay(_getMondayOfWeek(d), mondayOfWeek));
  }

  DateTime? _getClickedDayOfWeek(DateTime date) {
    if (widget.frequency.toLowerCase() != 'weekly') return null;
    final mondayOfWeek = _getMondayOfWeek(date);
    final weekCompleted = _isWeekCompleted(date);
    if (!weekCompleted) return null;
    
    // Find which day of this week was actually clicked
    return _completedDays.firstWhere(
      (d) => DateUtils.isSameDay(_getMondayOfWeek(d), mondayOfWeek),
      orElse: () => mondayOfWeek,
    );
  }

  bool _isClickedDay(DateTime date) {
    final clickedDay = _getClickedDayOfWeek(date);
    return clickedDay != null && DateUtils.isSameDay(date, clickedDay);
  }

  bool _isClickable(DateTime date) {
    if (widget.frequency.toLowerCase() == 'weekly') {
      // For weekly habits, any day is clickable, but if the week is already completed, only the completed day is clickable
      final mondayOfWeek = _getMondayOfWeek(date);
      final weekCompleted = _isWeekCompleted(date);
      if (weekCompleted) {
        // If week is completed, only the completed day is clickable
        final clickedDay = _getClickedDayOfWeek(date);
        return clickedDay != null && DateUtils.isSameDay(date, clickedDay);
      }
      // If week is not completed, any day is clickable
      return true;
    }
    return true;
  }

  Future<void> _toggleCompletion(DateTime date) async {
    if (!_isClickable(date)) return;
    
    setState(() {
      _isLoading = true;
    });

    try {
      final habitService = HabitService(widget.token);
      
      if (widget.frequency.toLowerCase() == 'weekly') {
        // For weekly habits, check if any day of this week is completed
        final mondayOfWeek = _getMondayOfWeek(date);
        final isCompleted = _completedDays.any((d) => DateUtils.isSameDay(_getMondayOfWeek(d), mondayOfWeek));

        if (isCompleted) {
          await habitService.removeHabitCompletionForDate(widget.habitId, date);
          _completedDays.removeWhere((d) => DateUtils.isSameDay(_getMondayOfWeek(d), mondayOfWeek));
        } else {
          await habitService.completeHabitForDate(widget.habitId, date);
          _completedDays.add(date);
        }
      } else {
        // For daily habits, work with the actual date
        final isCompleted = _completedDays.any((d) => DateUtils.isSameDay(d, date));

        if (isCompleted) {
          await habitService.removeHabitCompletionForDate(widget.habitId, date);
          _completedDays.removeWhere((d) => DateUtils.isSameDay(d, date));
        } else {
          await habitService.completeHabitForDate(widget.habitId, date);
          _completedDays.add(date);
        }
      }

      widget.onCompletionChanged?.call(date);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _previousMonth() {
    setState(() {
      _currentMonth = DateTime(_currentMonth.year, _currentMonth.month - 1);
      widget.onMonthChanged?.call(_currentMonth);
    });
  }

  void _nextMonth() {
    setState(() {
      _currentMonth = DateTime(_currentMonth.year, _currentMonth.month + 1);
      widget.onMonthChanged?.call(_currentMonth);
    });
  }

  @override
  Widget build(BuildContext context) {
    final daysInMonth = DateUtils.getDaysInMonth(_currentMonth.year, _currentMonth.month);
    final firstDayOffset = (DateTime(_currentMonth.year, _currentMonth.month, 1).weekday - DateTime.monday) % 7;
    
    final dayOfWeekHeaders = List.generate(
      7,
      (index) => Center(
        child: Text(
          DateFormat.E().format(DateTime(2023, 1, 2 + index)), // Start from a Monday
          style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Colors.grey.shade600),
        ),
      ),
    );

    final dayCells = List<Widget>.generate(firstDayOffset, (_) => Container());

    for (int i = 0; i < daysInMonth; i++) {
      final date = DateTime(_currentMonth.year, _currentMonth.month, i + 1);
      final isCompleted = _completedDays.any((d) => DateUtils.isSameDay(d, date));
      final isToday = DateUtils.isSameDay(date, DateTime.now());
      final isClickable = _isClickable(date);
      final isMonday = _isMonday(date);
      final isWeekCompleted = _isWeekCompleted(date);
      final isClickedDay = _isClickedDay(date);

      dayCells.add(
        GestureDetector(
          onTap: _isLoading || !isClickable ? null : () => _toggleCompletion(date),
          child: Container(
            margin: const EdgeInsets.all(1.5),
            decoration: BoxDecoration(
              color: _getDayColor(isCompleted, isToday, isClickable, isMonday, isWeekCompleted, isClickedDay),
              borderRadius: BorderRadius.circular(8),
              border: isToday ? Border.all(color: const Color(0xFF6A5AE0), width: 2) : null,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '${i + 1}',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: isToday ? FontWeight.bold : FontWeight.normal,
                    color: _getTextColor(isCompleted, isClickable),
                  ),
                ),
                if (isCompleted)
                  const Padding(
                    padding: EdgeInsets.only(top: 2.0),
                    child: Icon(Icons.check, color: Colors.white, size: 10),
                  )
              ],
            ),
          ),
        ),
      );
    }

    return Column(
      children: [
        // Month navigation
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            IconButton(
              onPressed: _previousMonth,
              icon: const Icon(Icons.chevron_left),
            ),
            Text(
              DateFormat.yMMM().format(_currentMonth),
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            IconButton(
              onPressed: _nextMonth,
              icon: const Icon(Icons.chevron_right),
            ),
          ],
        ),
        const SizedBox(height: 16),
        
        // Calendar grid
        if (_isLoading)
          const Center(child: CircularProgressIndicator())
        else
          GridView.count(
            crossAxisCount: 7,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            childAspectRatio: 1.3,
            children: [...dayOfWeekHeaders, ...dayCells],
          ),
      ],
    );
  }

  Color _getDayColor(bool isCompleted, bool isToday, bool isClickable, bool isMonday, bool isWeekCompleted, bool isClickedDay) {
    if (isCompleted) {
      return const Color(0xFF6A5AE0);
    }
    if (isToday) {
      return const Color(0xFF6A5AE0).withValues(alpha: 0.1);
    }
    if (widget.frequency.toLowerCase() == 'weekly' && isWeekCompleted && !isCompleted) {
      // If week is completed but this day is not the completed one, show as locked
      return Colors.grey.shade200;
    }
    if (widget.frequency.toLowerCase() == 'weekly' && isClickedDay && !isCompleted) {
      // Highlight the clicked day for weekly habits (but not if it's completed)
      return Colors.grey.shade100;
    }
    if (!isClickable) {
      return Colors.grey.shade50;
    }
    return Colors.transparent;
  }

  Color _getTextColor(bool isCompleted, bool isClickable) {
    if (isCompleted) {
      return Colors.white;
    }
    if (!isClickable) {
      return Colors.grey.shade400;
    }
    return Colors.black87;
  }
} 
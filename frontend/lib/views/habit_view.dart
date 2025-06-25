import 'package:flutter/material.dart';
import '../core/config/responsive_config.dart';
import '../models/habit.dart';
import '../services/habit_service.dart';
import '../widgets/habit_card.dart';
import '../core/components/app_search_bar.dart';

class HabitView extends StatefulWidget {
  final String token;

  const HabitView({super.key, required this.token});

  @override
  State<HabitView> createState() => _HabitViewState();
}

class _HabitViewState extends State<HabitView> {
  late Future<List<Habit>> _habitsFuture;
  String _filter = 'All';
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _habitsFuture = HabitService(widget.token).fetchHabits();
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text;
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showAddHabitDialog() async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AddHabitDialog(token: widget.token),
    );
    if (result == true) {
      setState(() {
        _habitsFuture = HabitService(widget.token).fetchHabits();
      });
    }
  }

  Widget _buildHeader() {
    return Row(
      children: [
        const Text('Habits',
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
        const Spacer(),
        Expanded(
          child: AppSearchBar(controller: _searchController),
        ),
        const SizedBox(width: 8),
        IconButton(
          icon: const Icon(Icons.add),
          onPressed: _showAddHabitDialog,
          tooltip: 'New Habit',
          style: IconButton.styleFrom(
            backgroundColor: const Color(0xFF6A5AE0),
            foregroundColor: Colors.white,
          ),
        ),
      ],
    );
  }

  Widget _buildTabs() {
    return Row(
      children: [
        _buildTab('All'),
        const SizedBox(width: 16),
        _buildTab('Daily'),
        const SizedBox(width: 16),
        _buildTab('Weekly'),
      ],
    );
  }

  Widget _buildTab(String title) {
    final isSelected = _filter == title;
    return GestureDetector(
      onTap: () {
        setState(() {
          _filter = title;
        });
      },
      child: Text(
        title,
        style: TextStyle(
          fontSize: 16,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          color: isSelected ? const Color(0xFF6A5AE0) : Colors.grey.shade600,
        ),
      ),
    );
  }

  bool _isCompletedToday(Habit habit) {
    // For the main habit view, this checks if the habit is marked as completed/archived
    return !habit.active;
  }

  Future<void> _onToggleHabit(Habit habit, bool isCompleted) async {
    try {
      if (isCompleted) {
        // Mark the habit as completed (inactive)
        await HabitService(widget.token).completeHabit(habit.id);
      } else {
        // Mark the habit as active again
        await HabitService(widget.token).activateHabit(habit.id);
      }
      setState(() {
        _habitsFuture = HabitService(widget.token).fetchHabits();
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error ${isCompleted ? 'completing' : 'activating'} habit: $e')),
        );
      }
    }
  }

  Widget _buildHabitList(List<Habit> habits) {
    // Filter habits by search query (name only, case-insensitive)
    final filteredHabits = _searchQuery.isEmpty
        ? habits
        : habits.where((h) => h.title.toLowerCase().contains(_searchQuery.toLowerCase())).toList();

    final dailyHabits = filteredHabits.where((h) => h.frequency.toLowerCase() == 'daily').toList();
    final weeklyHabits = filteredHabits.where((h) => h.frequency.toLowerCase() == 'weekly').toList();

    final int dailyCompletedCount =
        dailyHabits.where((h) => _isCompletedToday(h)).length;
    final double dailyProgress =
        dailyHabits.isEmpty ? 0.0 : dailyCompletedCount / dailyHabits.length;

    final int weeklyCompletedCount =
        weeklyHabits.where((h) => _isCompletedToday(h)).length;
    final double weeklyProgress = weeklyHabits.isEmpty
        ? 0.0
        : weeklyCompletedCount / weeklyHabits.length;

    List<Habit> dailyHabitsToShow;
    List<Habit> weeklyHabitsToShow;

    switch (_filter) {
      case 'Daily':
        dailyHabitsToShow = dailyHabits;
        weeklyHabitsToShow = <Habit>[];
        break;
      case 'Weekly':
        dailyHabitsToShow = <Habit>[];
        weeklyHabitsToShow = weeklyHabits;
        break;
      case 'All':
      default:
        dailyHabitsToShow = dailyHabits;
        weeklyHabitsToShow = weeklyHabits;
        break;
    }

    return LayoutBuilder(builder: (context, constraints) {
      if (ResponsiveConfig.isMobile(context)) {
        return SingleChildScrollView(
          child: Column(
            children: [
              if (dailyHabitsToShow.isNotEmpty || _filter != 'Weekly')
                _buildHabitSection('Daily Habits', dailyHabitsToShow, dailyProgress, _showAddHabitDialog),
              if (dailyHabitsToShow.isNotEmpty && weeklyHabitsToShow.isNotEmpty)
                const SizedBox(height: 24),
              if (weeklyHabitsToShow.isNotEmpty || _filter != 'Daily')
                _buildHabitSection('Weekly Habits', weeklyHabitsToShow, weeklyProgress, _showAddHabitDialog),
            ],
          ),
        );
      } else {
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _buildHabitSection('Daily Habits', dailyHabitsToShow, dailyProgress, _showAddHabitDialog),
            ),
            const SizedBox(width: 24),
            Expanded(
              child: _buildHabitSection('Weekly Habits', weeklyHabitsToShow, weeklyProgress, _showAddHabitDialog),
            ),
          ],
        );
      }
    });
  }

  Widget _buildHabitSection(String title, List<Habit> habits, double progress, VoidCallback onAddHabit) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Text(title,
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const Spacer(),
            Text('${(progress * 100).toInt()}%',
                style: const TextStyle(color: Colors.grey, fontSize: 14)),
          ],
        ),
        const SizedBox(height: 8),
        LinearProgressIndicator(
          value: progress,
          backgroundColor: Colors.grey[300],
          valueColor:
              const AlwaysStoppedAnimation<Color>(Color(0xFF6A5AE0)),
          minHeight: 6,
          borderRadius: BorderRadius.circular(3),
        ),
        const SizedBox(height: 16),
        Flexible(
          child: habits.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'No ${title.toLowerCase()} yet',
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        onPressed: onAddHabit,
                        icon: const Icon(Icons.add, size: 18),
                        label: const Text('Add Habit'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF6A5AE0),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              : ListView.separated(
                  shrinkWrap: true,
                  physics: const AlwaysScrollableScrollPhysics(),
                  itemCount: habits.length,
                  itemBuilder: (context, index) {
                    final habit = habits[index];
                    final isCompleted = _isCompletedToday(habit);
                    return HabitCard(
                      habit: habit,
                      isCompleted: isCompleted,
                      onToggle: (value) {
                        _onToggleHabit(habit, value ?? false);
                      },
                    );
                  },
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 8),
                ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            const SizedBox(height: 24),
            _buildTabs(),
            const SizedBox(height: 24),
            Expanded(
              child: FutureBuilder<List<Habit>>(
                future: _habitsFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  } else if (snapshot.hasError) {
                    return Center(child: Text('Error: ${snapshot.error}'));
                  } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return const Center(child: Text('No habits found.'));
                  }
                  return _buildHabitList(snapshot.data!);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AddHabitDialog extends StatefulWidget {
  final String token;
  const AddHabitDialog({super.key, required this.token});

  @override
  State<AddHabitDialog> createState() => _AddHabitDialogState();
}

class _AddHabitDialogState extends State<AddHabitDialog> {
  final _formKey = GlobalKey<FormState>();
  String _title = '';
  String _description = '';
  String _frequency = 'Daily';
  bool _isLoading = false;
  String? _error;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add New Habit'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                decoration: const InputDecoration(labelText: 'Name'),
                validator: (value) => value == null || value.isEmpty ? 'Please enter a name' : null,
                onSaved: (value) => _title = value ?? '',
              ),
              TextFormField(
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
          child: _isLoading ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)) : const Text('Add'),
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
      await HabitService(widget.token).createHabit({
        'title': _title,
        'description': _description,
        'frequency': _frequency.toLowerCase(),
      });
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      setState(() {
        _isLoading = false;
        _error = 'Failed to add habit';
      });
    }
  }
}

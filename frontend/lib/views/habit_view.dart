import 'package:flutter/material.dart';
import '../core/config/responsive_config.dart';
import '../core/components/standard_plus_button.dart';
import '../core/theme/app_colors.dart';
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
        StandardPlusIcon(
          onPressed: _showAddHabitDialog,
          tooltip: 'Create New Habit',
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
          color: isSelected ? AppColors.primary : Colors.grey.shade600,
        ),
      ),
    );
  }

  List<Habit> _filterHabits(List<Habit> habits) {
    var filtered = habits;

    // Apply search filter
    if (_searchQuery.isNotEmpty) {
      filtered = filtered
          .where((habit) =>
              habit.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
              habit.description.toLowerCase().contains(_searchQuery.toLowerCase()))
          .toList();
    }

    // Apply category filter
    if (_filter != 'All') {
      filtered = filtered
          .where((habit) => habit.frequency.toLowerCase() == _filter.toLowerCase())
          .toList();
    }

    return filtered;
  }

  Widget _buildEmptyState() {
    return Center(
      child: Container(
        padding: EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.track_changes,
                size: 64,
                color: AppColors.primary,
              ),
            ),
            SizedBox(height: 24),
            Text(
              'No Habits Yet',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            SizedBox(height: 12),
            Text(
              'Start building positive habits to improve your daily routine',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                color: AppColors.textSecondary,
                height: 1.5,
              ),
            ),
            SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: _showAddHabitDialog,
              icon: Icon(Icons.add, color: Colors.white),
              label: Text(
                'Create Your First Habit',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                padding: EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: Text('Habits'),
        backgroundColor: Colors.white,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        actions: [
          Container(
            margin: EdgeInsets.only(right: 16),
            child: StandardPlusIcon(
              onPressed: _showAddHabitDialog,
              tooltip: 'Create New Habit',
            ),
          ),
        ],
      ),
      body: ResponsiveConfig.isMobile(context)
          ? _buildMobileLayout()
          : _buildDesktopLayout(),
    );
  }

  Widget _buildMobileLayout() {
    return Column(
      children: [
        Container(
          color: Colors.white,
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              AppSearchBar(controller: _searchController),
              const SizedBox(height: 16),
              _buildTabs(),
            ],
          ),
        ),
        Expanded(
          child: FutureBuilder<List<Habit>>(
            future: _habitsFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return Center(child: Text('Error: ${snapshot.error}'));
              }
              final habits = _filterHabits(snapshot.data ?? []);
              if (habits.isEmpty) {
                return _buildEmptyState();
              }
              return ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: habits.length,
                itemBuilder: (context, index) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: HabitCard(
                      habit: habits[index],
                      isCompleted: false, // TODO: Implement completion check
                      onToggle: (bool? value) {
                        // TODO: Implement habit completion toggle
                        setState(() {
                          _habitsFuture = HabitService(widget.token).fetchHabits();
                        });
                      },
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildDesktopLayout() {
    return Padding(
      padding: const EdgeInsets.all(24),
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
                }
                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }
                final habits = _filterHabits(snapshot.data ?? []);
                if (habits.isEmpty) {
                  return _buildEmptyState();
                }
                return GridView.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: 1.2,
                  ),
                  itemCount: habits.length,
                  itemBuilder: (context, index) {
                    return HabitCard(
                      habit: habits[index],
                      isCompleted: false, // TODO: Implement completion check
                      onToggle: (bool? value) {
                        // TODO: Implement habit completion toggle
                        setState(() {
                          _habitsFuture = HabitService(widget.token).fetchHabits();
                        });
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// Placeholder for AddHabitDialog - their implementation
class AddHabitDialog extends StatefulWidget {
  final String token;
  
  const AddHabitDialog({super.key, required this.token});
  
  @override
  State<AddHabitDialog> createState() => _AddHabitDialogState();
}

class _AddHabitDialogState extends State<AddHabitDialog> {
  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Create Habit'),
      content: Text('Habit creation dialog coming soon!'),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () => Navigator.of(context).pop(true),
          style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
          child: Text('Create', style: TextStyle(color: Colors.white)),
        ),
      ],
    );
  }
}

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../models/habit.dart';
import '../core/theme/app_colors.dart';
import '../core/config/api_config.dart';

class HabitTrackingWidget extends StatefulWidget {
  final String token;
  final VoidCallback? onHabitUpdated;

  const HabitTrackingWidget({
    super.key,
    required this.token,
    this.onHabitUpdated,
  });

  @override
  State<HabitTrackingWidget> createState() => _HabitTrackingWidgetState();
}

class _HabitTrackingWidgetState extends State<HabitTrackingWidget>
    with TickerProviderStateMixin {
  List<Habit> _habits = [];
  bool _isLoading = true;
  String? _error;
  
  late AnimationController _streakAnimationController;
  late AnimationController _completionAnimationController;
  late Animation<double> _streakScaleAnimation;
  late Animation<double> _completionScaleAnimation;

  @override
  void initState() {
    super.initState();
    _setupAnimations();
    _loadHabits();
  }

  void _setupAnimations() {
    _streakAnimationController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    
    _completionAnimationController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );
    
    _streakScaleAnimation = Tween<double>(
      begin: 1.0,
      end: 1.2,
    ).animate(CurvedAnimation(
      parent: _streakAnimationController,
      curve: Curves.elasticOut,
    ));
    
    _completionScaleAnimation = Tween<double>(
      begin: 1.0,
      end: 1.1,
    ).animate(CurvedAnimation(
      parent: _completionAnimationController,
      curve: Curves.bounceOut,
    ));
  }

  @override
  void dispose() {
    _streakAnimationController.dispose();
    _completionAnimationController.dispose();
    super.dispose();
  }

  Future<void> _loadHabits() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}/api/habits'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer ${widget.token}',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        setState(() {
          _habits = data.map((json) => Habit.fromJson(json)).toList();
          _isLoading = false;
        });
      } else {
        setState(() {
          _error = 'Failed to load habits: ${response.statusCode}';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _error = 'Failed to load habits: $e';
        _isLoading = false;
      });
    }
  }

  Future<void> _markHabitComplete(Habit habit) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}/api/habits/${habit.id}/complete'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer ${widget.token}',
        },
        body: jsonEncode({
          'date': DateTime.now().toIso8601String(),
        }),
      );

      if (response.statusCode == 200) {
        // Trigger completion animation
        _completionAnimationController.forward().then((_) {
          _completionAnimationController.reverse();
        });
        
        // Show streak animation if applicable
        _streakAnimationController.forward().then((_) {
          _streakAnimationController.reverse();
        });
        
        // Show success message
        _showSuccessMessage('Great job! Habit completed! 🎉');
        
        // Reload habits to get updated streak data
        _loadHabits();
        widget.onHabitUpdated?.call();
      } else {
        _showErrorMessage('Failed to mark habit as complete');
      }
    } catch (e) {
      _showErrorMessage('Error completing habit: $e');
    }
  }

  void _showSuccessMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.celebration, color: Colors.white),
            const SizedBox(width: 8),
            Text(message),
          ],
        ),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  void _showErrorMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error, color: Colors.white),
            const SizedBox(width: 8),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  Widget _buildStreakIndicator(int currentStreak, int longestStreak) {
    return AnimatedBuilder(
      animation: _streakScaleAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _streakScaleAnimation.value,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: currentStreak > 0 
                    ? [Colors.orange.shade400, Colors.deepOrange.shade600]
                    : [Colors.grey.shade300, Colors.grey.shade400],
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.local_fire_department,
                  color: currentStreak > 0 ? Colors.white : Colors.grey.shade600,
                  size: 16,
                ),
                const SizedBox(width: 4),
                Text(
                  '$currentStreak',
                  style: TextStyle(
                    color: currentStreak > 0 ? Colors.white : Colors.grey.shade600,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildProgressRing(double progress) {
    return SizedBox(
      width: 50,
      height: 50,
      child: Stack(
        children: [
          // Background circle
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.grey.shade200,
            ),
          ),
          // Progress circle
          CircularProgressIndicator(
            value: progress,
            strokeWidth: 4,
            backgroundColor: Colors.transparent,
            valueColor: AlwaysStoppedAnimation<Color>(
              progress >= 1.0 ? Colors.green : AppColors.primary,
            ),
          ),
          // Center icon
          Center(
            child: Icon(
              progress >= 1.0 ? Icons.check : Icons.trending_up,
              color: progress >= 1.0 ? Colors.green : AppColors.primary,
              size: 24,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHabitTile(Habit habit) {
    final isCompletedToday = _isCompletedToday(habit);
    final currentStreak = _getCurrentStreak(habit);
    final longestStreak = _getLongestStreak(habit);
    final progress = _getHabitProgress(habit);
    
    return AnimatedBuilder(
      animation: _completionAnimationController,
      builder: (context, child) {
        return Transform.scale(
          scale: _completionAnimationController.value == 0 
              ? 1.0 
              : _completionScaleAnimation.value,
          child: Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isCompletedToday 
                  ? Colors.green.shade50 
                  : Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isCompletedToday 
                    ? Colors.green.shade200 
                    : Colors.grey.shade200,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              children: [
                // Progress ring
                _buildProgressRing(isCompletedToday ? 1.0 : progress),
                
                const SizedBox(width: 16),
                
                // Habit info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              habit.name,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: isCompletedToday 
                                    ? Colors.green.shade800
                                    : Colors.grey.shade800,
                                decoration: isCompletedToday 
                                    ? TextDecoration.lineThrough 
                                    : null,
                              ),
                            ),
                          ),
                          _buildStreakIndicator(currentStreak, longestStreak),
                        ],
                      ),
                      
                      const SizedBox(height: 4),
                      
                      Text(
                        habit.description ?? 'No description',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey.shade600,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      
                      const SizedBox(height: 8),
                      
                      // Additional info row
                      Row(
                        children: [
                          if (longestStreak > 0) ...[
                            Icon(
                              Icons.emoji_events,
                              color: Colors.amber.shade600,
                              size: 16,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'Best: $longestStreak days',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.amber.shade700,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                          const Spacer(),
                          if (isCompletedToday)
                            Icon(
                              Icons.check_circle,
                              color: Colors.green.shade600,
                              size: 20,
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(width: 12),
                
                // Complete button
                if (!isCompletedToday)
                  ElevatedButton(
                    onPressed: () => _markHabitComplete(habit),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      shape: const CircleBorder(),
                      padding: const EdgeInsets.all(12),
                      elevation: 2,
                    ),
                    child: const Icon(Icons.check, size: 20),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  bool _isCompletedToday(Habit habit) {
    // This would typically check habit completions for today
    // For now, returning false as a placeholder
    return false;
  }

  int _getCurrentStreak(Habit habit) {
    // This would calculate the current streak from completions
    // For now, returning a placeholder value
    return habit.id?.toInt() ?? 0 % 10;
  }

  int _getLongestStreak(Habit habit) {
    // This would calculate the longest streak from historical data
    // For now, returning a placeholder value
    return (habit.id?.toInt() ?? 0 % 15) + 5;
  }

  double _getHabitProgress(Habit habit) {
    // This would calculate daily/weekly progress
    // For now, returning a placeholder value
    return (habit.id?.toInt() ?? 0 % 100) / 100.0;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.track_changes,
                  color: AppColors.primary,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Habit Tracking',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey.shade800,
                    ),
                  ),
                  Text(
                    'Build consistency, one day at a time',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ],
          ),
          
          const SizedBox(height: 24),
          
          if (_isLoading) ...[
            const Center(
              child: Padding(
                padding: EdgeInsets.all(48),
                child: CircularProgressIndicator(),
              ),
            ),
          ] else if (_error != null) ...[
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.red.shade200),
              ),
              child: Row(
                children: [
                  Icon(Icons.error, color: Colors.red.shade600),
                  const SizedBox(width: 8),
                  Expanded(child: Text(_error!)),
                  TextButton(
                    onPressed: _loadHabits,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          ] else if (_habits.isEmpty) ...[
            Center(
              child: Column(
                children: [
                  Icon(
                    Icons.track_changes,
                    size: 64,
                    color: Colors.grey.shade400,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No Habits Yet',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey.shade600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Create your first habit to start building consistency',
                    style: TextStyle(
                      color: Colors.grey.shade500,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ] else ...[
            // Habits list
            Expanded(
              child: ListView.builder(
                itemCount: _habits.length,
                itemBuilder: (context, index) {
                  return _buildHabitTile(_habits[index]);
                },
              ),
            ),
          ],
        ],
      ),
    );
  }
} 
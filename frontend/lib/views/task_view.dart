import 'package:flutter/material.dart';
import '../models/task.dart';
import '../services/task_service.dart';
import '../widgets/unified_task_creation_dialog.dart';
import '../widgets/task_row_display.dart';
import '../core/components/standard_plus_button.dart';
import '../core/theme/app_colors.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../widgets/modern_project_task_dialog.dart';
import '../widgets/inline_task_editor.dart';
import '../widgets/task_edit_modal.dart';
import '../models/project.dart';

class TaskView extends StatefulWidget {
  const TaskView({super.key});

  @override
  State<TaskView> createState() => _TaskViewState();
}

class _TaskViewState extends State<TaskView> {
  List<Task> _tasks = [];
  List<Task> _filteredTasks = [];
  bool _isLoading = true;
  String? _token;
  TaskService? _taskService;
  int? _editingTaskId;
  int? _hoveredIndex;
  int _currentPage = 0;
  static const int _tasksPerPage = 20;
  bool _filterVisible = false;

  // Filter-States
  final List<String> _allStatuses = ['TODO', 'IN_PROGRESS', 'REVIEW', 'DONE'];
  List<String> _selectedStatuses = [];
  final List<String> _allPriorities = [
    'DRINGEND_WICHTIG',
    'DRINGEND_NICHT_WICHTIG',
    'NICHT_DRINGEND_WICHTIG',
    'NICHT_DRINGEND_NICHT_WICHTIG',
  ];
  List<String> _selectedPriorities = [];
  DateTime? _dueDateStart;
  DateTime? _dueDateEnd;
  String _searchText = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _initializeAndLoadTasks();
  }

  Future<void> _initializeAndLoadTasks() async {
    await _getToken();
    if (_token != null) {
      await _loadTasks();
    }
  }

  Future<void> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('auth_token');
    if (_token == null) {
      // Handle no token case - redirect to login
      if (mounted) {
        Navigator.pushReplacementNamed(context, '/login');
      }
    }
  }

  Future<void> _loadTasks() async {
    if (_token == null) return;
    
    setState(() => _isLoading = true);
    try {
      _taskService = TaskService(_token!);
      final tasks = await _taskService!.fetchTasks();
      setState(() {
        _tasks = tasks;
        _applyFilter(); // Apply initial filter
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                Icon(Icons.error, color: Colors.white),
                SizedBox(width: 8),
                Text('Failed to load tasks: $e'),
              ],
            ),
            backgroundColor: Colors.red.shade400,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        );
      }
    }
  }

  void _applyFilter() {
    setState(() {
      _filteredTasks = _tasks.where((t) {
        final statusMatch = _selectedStatuses.isEmpty || _selectedStatuses.contains(t.status);
        final priorityMatch = _selectedPriorities.isEmpty || _selectedPriorities.contains(t.priorityString);
        final dueStartMatch = _dueDateStart == null || (t.dueDate != null && t.dueDate!.isAfter(_dueDateStart!.subtract(const Duration(days: 1))));
        final dueEndMatch = _dueDateEnd == null || (t.dueDate != null && t.dueDate!.isBefore(_dueDateEnd!.add(const Duration(days: 1))));
        final searchMatch = _searchText.isEmpty || t.title.toLowerCase().contains(_searchText.toLowerCase());
        return statusMatch && priorityMatch && dueStartMatch && dueEndMatch && searchMatch;
      }).toList();
    });
  }

  void _resetFilter() {
    setState(() {
      _selectedStatuses.clear();
      _selectedPriorities.clear();
      _dueDateStart = null;
      _dueDateEnd = null;
      _searchText = '';
      _searchController.clear();
      _applyFilter();
    });
  }

  Future<void> _openTaskDialog() async {
    final created = await showModernProjectTaskDialog(
      context: context,
      project: Project(
        id: null, 
        title: 'Personal Tasks', 
        description: '',
        status: 'Aktiv',
        startDate: DateTime.now(),
        endDate: DateTime.now().add(Duration(days: 30)),
      ), // Personal task
      token: _token!,
    );

    if (created != null) {
      _loadTasks();
    }
  }

  Future<void> _openEditTaskDialog(Task task) async {
    final result = await showTaskEditModal(
      context: context,
      task: task,
      token: _token!,
    );

    if (result != null) {
      _loadTasks();
    }
  }

  void _startEditing(int taskId) {
    setState(() {
      _editingTaskId = taskId;
    });
  }

  void _stopEditing() {
    setState(() {
      _editingTaskId = null;
    });
  }

  void _onTaskSaved() {
    _stopEditing();
    _loadTasks();
  }

  void _onTaskError(String errorMessage) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(errorMessage),
        backgroundColor: Colors.red,
      ),
    );
  }

  Future<void> _deleteTask(Task task) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete Task'),
        content: Text('Are you sure you want to delete "${task.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await _taskService!.deleteTask(task.id!);
        _loadTasks();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Task deleted successfully'),
            backgroundColor: Colors.green,
          ),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to delete task: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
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
                Icons.task_alt,
                size: 64,
                color: AppColors.primary,
              ),
            ),
            SizedBox(height: 24),
            Text(
              'No Tasks Yet',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            SizedBox(height: 12),
            Text(
              'Create your first task to get started with your productivity journey',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                color: AppColors.textSecondary,
                height: 1.5,
              ),
            ),
            SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: _openTaskDialog,
              icon: Icon(Icons.add_task, color: Colors.white),
              label: Text(
                'Create Your First Task',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                padding: EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 2,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTaskStats() {
    final todoTasks = _tasks.where((task) => task.status == 'TODO').length;
    final inProgressTasks = _tasks.where((task) => task.status == 'IN_PROGRESS').length;
    final doneTasks = _tasks.where((task) => task.status == 'DONE').length;
    final personalTasks = _tasks.where((task) => task.project?.id == null).length;
    final projectTasks = _tasks.where((task) => task.project?.id != null).length;

    return Container(
      margin: EdgeInsets.all(16),
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.white, Colors.grey.shade50],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.analytics,
                  color: AppColors.primary,
                  size: 20,
                ),
              ),
              SizedBox(width: 12),
              Text(
                'Task Overview',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  'To Do',
                  todoTasks.toString(),
                  Colors.orange.shade400,
                  Icons.pending_actions,
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  'In Progress',
                  inProgressTasks.toString(),
                  Colors.blue.shade400,
                  Icons.trending_up,
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  'Completed',
                  doneTasks.toString(),
                  Colors.green.shade400,
                  Icons.check_circle,
                ),
              ),
            ],
          ),
          SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  'Personal',
                  personalTasks.toString(),
                  Colors.purple.shade400,
                  Icons.person,
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  'Project',
                  projectTasks.toString(),
                  Colors.indigo.shade400,
                  Icons.folder,
                ),
              ),
              SizedBox(width: 12),
              Expanded(child: SizedBox()), // Empty space for alignment
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, String value, Color color, IconData icon) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final int totalPages = (_filteredTasks.length / _tasksPerPage).ceil();
    final List<Task> pagedTasks = _filteredTasks.skip(_currentPage * _tasksPerPage).take(_tasksPerPage).toList();
    return Material(
      child: Scaffold(
        backgroundColor: UIConstants.backgroundDefault,
        body: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Tasks',
                    style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                  ),
                  Row(
                    children: [
                      IconButton(
                        icon: Icon(Icons.filter_list),
                        tooltip: _filterVisible ? 'Hide filter' : 'Show filter',
                        onPressed: () {
                          setState(() {
                            _filterVisible = !_filterVisible;
                          });
                        },
                      ),
                      ElevatedButton.icon(
                        onPressed: _openTaskDialog,
                        icon: const Icon(Icons.add),
                        label: const Text('New Task'),
                      ),
                    ],
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: TextField(
                  controller: _searchController,
                  decoration: const InputDecoration(
                    labelText: 'Search task',
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (value) {
                    setState(() {
                      _searchText = value;
                      _applyFilter();
                    });
                  },
                ),
              ),
              AnimatedCrossFade(
                duration: const Duration(milliseconds: 200),
                crossFadeState: _filterVisible ? CrossFadeState.showFirst : CrossFadeState.showSecond,
                firstChild: Card(
                  margin: const EdgeInsets.only(bottom: 16),
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: 16,
                          children: _allStatuses.map((status) => Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Checkbox(
                                value: _selectedStatuses.contains(status),
                                onChanged: (checked) {
                                  setState(() {
                                    if (checked == true) {
                                      _selectedStatuses.add(status);
                                    } else {
                                      _selectedStatuses.remove(status);
                                    }
                                    _applyFilter();
                                  });
                                },
                              ),
                              Text(status),
                            ],
                          )).toList(),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 16,
                          children: _allPriorities.map((priority) => Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Checkbox(
                                value: _selectedPriorities.contains(priority),
                                onChanged: (checked) {
                                  setState(() {
                                    if (checked == true) {
                                      _selectedPriorities.add(priority);
                                    } else {
                                      _selectedPriorities.remove(priority);
                                    }
                                    _applyFilter();
                                  });
                                },
                              ),
                              Text(_priorityLabel(priority)),
                            ],
                          )).toList(),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () async {
                                  final picked = await showDatePicker(
                                    context: context,
                                    initialDate: _dueDateStart ?? DateTime.now(),
                                    firstDate: DateTime(2000),
                                    lastDate: DateTime(2100),
                                  );
                                  if (picked != null) {
                                    setState(() {
                                      _dueDateStart = picked;
                                      _applyFilter();
                                    });
                                  }
                                },
                                child: Text(_dueDateStart == null ? 'From date' : 'From: ${_dueDateStart!.toLocal().toString().split(' ')[0]}'),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () async {
                                  final picked = await showDatePicker(
                                    context: context,
                                    initialDate: _dueDateEnd ?? DateTime.now(),
                                    firstDate: DateTime(2000),
                                    lastDate: DateTime(2100),
                                  );
                                  if (picked != null) {
                                    setState(() {
                                      _dueDateEnd = picked;
                                      _applyFilter();
                                    });
                                  }
                                },
                                child: Text(_dueDateEnd == null ? 'To date' : 'To: ${_dueDateEnd!.toLocal().toString().split(' ')[0]}'),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            ElevatedButton(
                              onPressed: _resetFilter,
                              child: const Text('Reset filter'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                secondChild: const SizedBox.shrink(),
              ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: pagedTasks.length,
                  itemBuilder: (context, index) {
                    final task = pagedTasks[index];
                    final isHovered = _hoveredIndex == index;
                    final isEditing = _editingTaskId == task.id;

                    if (isEditing) {
                      return InlineTaskEditor(
                        task: task,
                        token: widget.token,
                        onSave: _onTaskSaved,
                        onCancel: _stopEditing,
                        onError: _onTaskError,
                      );
                    }

                    return MouseRegion(
                      onEnter: (_) => setState(() => _hoveredIndex = index),
                      onExit: (_) => setState(() => _hoveredIndex = null),
                      child: TaskRowDisplay(
                        task: task,
                        isHovered: isHovered,
                        onTap: () => _startEditing(task.id!),
                      ),
                    );
                  },
                ),
              ),
              if (totalPages > 1)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.chevron_left),
                        onPressed: _currentPage > 0
                            ? () => setState(() => _currentPage--)
                            : null,
                      ),
                      Text('Seite ${_currentPage + 1} von $totalPages'),
                      IconButton(
                        icon: const Icon(Icons.chevron_right),
                        onPressed: _currentPage < totalPages - 1
                            ? () => setState(() => _currentPage++)
                            : null,
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  String _priorityLabel(String value) {
    switch (value) {
      case 'DRINGEND_WICHTIG':
        return 'Urgent & Important';
      case 'DRINGEND_NICHT_WICHTIG':
        return 'Urgent & Not important';
      case 'NICHT_DRINGEND_WICHTIG':
        return 'Not urgent & Important';
      case 'NICHT_DRINGEND_NICHT_WICHTIG':
        return 'Not urgent & Not important';
      default:
        return value;
    }
  }
}

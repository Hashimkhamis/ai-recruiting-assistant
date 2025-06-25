import 'package:flutter/material.dart';
import '../../models/task.dart';
import '../../services/task_service.dart';
import '../../widgets/add_task_dialog_global.dart';
import '../../widgets/inline_task_editor.dart';
import '../../widgets/task_row_display.dart';
import '../core/components/ui_constants.dart';

class TaskView extends StatefulWidget {
  final String token;

  const TaskView({super.key, required this.token});

  @override
  State<TaskView> createState() => _TaskViewState();
}

class _TaskViewState extends State<TaskView> {
  late final TaskService _taskService;
  List<Task> _tasks = [];
  List<Task> _filteredTasks = [];
  bool _isLoading = true;
  int? _hoveredIndex;
  int? _editingTaskId;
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
    _taskService = TaskService(widget.token);
    _loadTasks();
  }

  Future<void> _loadTasks() async {
    setState(() => _isLoading = true);
    try {
      final tasks = await _taskService.fetchTasks();
      setState(() {
        _tasks = tasks;
        _filteredTasks = List.from(_tasks);
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Fehler beim Laden der Aufgaben: $e')),
      );
    }
  }

  void _applyFilter() {
    setState(() {
      _filteredTasks = _tasks.where((t) {
        final statusMatch = _selectedStatuses.isEmpty || _selectedStatuses.contains(t.status);
        final priorityMatch = _selectedPriorities.isEmpty || _selectedPriorities.contains(t.priority);
        final dueStartMatch = _dueDateStart == null || t.dueDate.isAfter(_dueDateStart!.subtract(const Duration(days: 1)));
        final dueEndMatch = _dueDateEnd == null || t.dueDate.isBefore(_dueDateEnd!.add(const Duration(days: 1)));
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
      _filteredTasks = List.from(_tasks);
    });
  }

  Future<void> _openAddTaskDialog() async {
    final created = await showDialog<Task>(
      context: context,
      builder: (_) => AddTaskDialogGlobal(token: widget.token),
    );

    if (created != null) {
      await _loadTasks();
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
                        onPressed: _openAddTaskDialog,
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

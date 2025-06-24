// lib/views/calendar_view.dart

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:syncfusion_flutter_calendar/calendar.dart';
import '../core/theme/app_colors.dart';

import '../models/task.dart';
import '../models/project.dart';
import '../services/task_service.dart';
import '../services/project_service.dart';

enum MyView { day, week, month, year }

class CalendarScreen extends StatefulWidget {
  final String token;

  /// Optional: wenn leer oder null → nicht filtern
  final Set<int>? selectedProjectIds;
  final Set<String>? selectedStatuses;
  final Set<String>? selectedPriorities;

  /// Optional: Google-Integration ein-/ausblenden
  final bool showGoogle;

  const CalendarScreen({
    Key? key,
    required this.token,
    this.selectedProjectIds,
    this.selectedStatuses,
    this.selectedPriorities,
    this.showGoogle = false,
  }) : super(key: key);

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  final CalendarController _controller = CalendarController();
  List<Appointment> _appointments = [];
  List<Project> _projects = [];
  MyView _current = MyView.month;
  DateTime _focused = DateTime.now();
  List<DateTime> _visibleDates = [];

  @override
  void initState() {
    super.initState();
    _controller.view = CalendarView.month;
    _loadData();
  }

  Future<void> _loadData() async {
    _projects = await ProjectService(widget.token).fetchProjects();
    await _loadEvents();
  }

  Future<void> _loadEvents() async {
    final tasks = await TaskService(widget.token).fetchTasks();
    final List<Appointment> source = [];

    for (final t in tasks) {
      final pid = t.project?.id;

      // Filter nur anwenden, wenn jeweils nicht null UND nicht leer
      if (widget.selectedProjectIds?.isNotEmpty == true &&
          !widget.selectedProjectIds!.contains(pid)) continue;
      if (widget.selectedStatuses?.isNotEmpty == true &&
          !widget.selectedStatuses!.contains(t.status)) continue;
      if (widget.selectedPriorities?.isNotEmpty == true &&
          !widget.selectedPriorities!.contains(t.priorityString)) continue;

      final d = t.dueDate ?? DateTime.now();
      final projectColor = t.project != null 
          ? _projects.firstWhere((p) => p.id == pid, orElse: () => Project(
              title: 'Default', 
              description: '', 
              startDate: DateTime.now(), 
              endDate: DateTime.now(),
              color: AppColors.primary
            )).color
          : AppColors.primary;
          
      source.add(Appointment(
        startTime: DateTime(d.year, d.month, d.day, 9, 0),
        endTime: DateTime(d.year, d.month, d.day, 10, 0),
        subject: t.title,
        color: projectColor,
      ));
    }

    // TODO: Google-Events ergänzen, wenn widget.showGoogle == true

    setState(() => _appointments = source);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white, // Gesamten Hintergrund weiß
      appBar: _buildAppBar(),
      body: _current == MyView.year ? _yearView() : _calendarView(),
    );
  }

  AppBar _buildAppBar() => AppBar(
    backgroundColor: Colors.white,
    elevation: 0,
    titleSpacing: 0,
    title: Row(
      children: [
        const SizedBox(width: 16),
        if (_current == MyView.day)
          _pickerLabel(DateFormat('d MMMM y').format(_focused), _pickDay),
        if (_current == MyView.week)
          _pickerLabel(
            '${_weekRange(_focused)} • KW ${_isoWeek(_focused)}',
            _pickIsoWeek,
          ),
        if (_current == MyView.month)
          _pickerLabel(DateFormat('MMMM y').format(_focused), _pickMonth),
        if (_current == MyView.year)
          _pickerLabel('${_focused.year}', _pickYear),
        const SizedBox(width: 12),
        _viewToggle(),
        const Spacer(),
        IconButton(
          icon: Icon(
            widget.showGoogle ? Icons.cloud_done : Icons.cloud_off,
            color: AppColors.primary,
          ),
          tooltip: widget.showGoogle
              ? 'Google-Termine ausblenden'
              : 'Google-Termine einblenden',
          onPressed: () => _loadEvents(),
        ),
        const SizedBox(width: 8),
      ],
    ),
  );

  Widget _pickerLabel(String text, VoidCallback onTap) => InkWell(
    onTap: onTap,
    child: Row(children: [
      Text(text, style: TextStyle(color: AppColors.textPrimary)),
      Icon(Icons.arrow_drop_down, size: 18, color: AppColors.textSecondary),
    ]),
  );

  ToggleButtons _viewToggle() {
    final selected = MyView.values.map((v) => v == _current).toList();
    return ToggleButtons(
      isSelected: selected,
      borderRadius: BorderRadius.circular(8),
      constraints: const BoxConstraints(minWidth: 40, minHeight: 36),
      selectedColor: Colors.white,
      fillColor: AppColors.primary,
      color: AppColors.textSecondary,
      onPressed: (i) => setState(() {
        _current = MyView.values[i];
        if (_current != MyView.year) {
          _controller.view = [
            CalendarView.day,
            CalendarView.week,
            CalendarView.month,
          ][i];
        }
      }),
      children: const [
        Icon(Icons.calendar_view_day, size: 18),
        Icon(Icons.calendar_view_week, size: 18),
        Icon(Icons.calendar_view_month, size: 18),
        Icon(Icons.calendar_today, size: 18),
      ],
    );
  }

  SfCalendar _calendarView() => SfCalendar(
    backgroundColor: Colors.white,
    controller: _controller,
    dataSource: MeetingDataSource(_appointments),
    headerHeight: 0, // untere Monatszeile ausblenden
    showWeekNumber: _controller.view == CalendarView.week,
    allowDragAndDrop: false,
    allowAppointmentResize: false,
    appointmentBuilder: _controller.view == CalendarView.month
        ? _monthAppointmentBuilder
        : null,
    monthViewSettings: const MonthViewSettings(
      showAgenda: false,
      numberOfWeeksInView: 6,
      appointmentDisplayMode: MonthAppointmentDisplayMode.appointment,
      appointmentDisplayCount: 3,
    ),
    timeSlotViewSettings:
    const TimeSlotViewSettings(startHour: 7, endHour: 20),
    onTap: _onTap,
    onViewChanged: (details) {
      WidgetsBinding.instance
          .addPostFrameCallback((_) {
        if (!mounted) return;
        _visibleDates = details.visibleDates;
        setState(() => _focused =
        _visibleDates[_visibleDates.length ~/ 2]);
        _loadEvents();
      });
    },
    todayHighlightColor: AppColors.primary,
    selectionDecoration: BoxDecoration(
      color: Colors.transparent,
      border: Border.all(color: AppColors.primary, width: 2),
      borderRadius: const BorderRadius.all(Radius.circular(4)),
      shape: BoxShape.rectangle,
    ),
  );

  Widget _monthAppointmentBuilder(
      BuildContext context, CalendarAppointmentDetails details) {
    final appointment = details.appointments.first;
    return Container(
      width: details.bounds.width,
      height: details.bounds.height,
      decoration: BoxDecoration(
        color: appointment.color,
        borderRadius: BorderRadius.circular(3),
      ),
      child: Text(
        appointment.subject,
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
        ),
      ),
    );
  }

  void _onTap(CalendarTapDetails details) {
    if (details.targetElement == CalendarElement.appointment) {
      final appointment = details.appointments?.first;
      if (appointment != null) {
        _showAppointmentDetails(appointment);
      }
    }
  }

  void _showAppointmentDetails(Appointment appointment) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(appointment.subject),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Start: ${DateFormat('dd.MM.yyyy HH:mm').format(appointment.startTime)}'),
            Text('Ende: ${DateFormat('dd.MM.yyyy HH:mm').format(appointment.endTime)}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Schließen'),
          ),
        ],
      ),
    );
  }

  Widget _yearView() {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        childAspectRatio: 1.2,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
      ),
      itemCount: 12,
      itemBuilder: (context, index) {
        final month = DateTime(_focused.year, index + 1);
        return Card(
          child: InkWell(
            onTap: () {
              setState(() {
                _focused = month;
                _current = MyView.month;
                _controller.view = CalendarView.month;
                _controller.displayDate = month;
              });
            },
            child: Column(
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(4),
                      topRight: Radius.circular(4),
                    ),
                  ),
                  child: Text(
                    DateFormat('MMMM').format(month),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                Expanded(
                  child: SfCalendar(
                    view: CalendarView.month,
                    displayDate: month,
                    headerHeight: 0,
                    viewHeaderHeight: 0,
                    monthViewSettings: const MonthViewSettings(
                      showAgenda: false,
                      dayFormat: 'd',
                    ),
                    dataSource: MeetingDataSource(_appointments.where((a) =>
                    a.startTime.year == month.year &&
                        a.startTime.month == month.month).toList()),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _pickDay() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _focused,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: AppColors.primary,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: AppColors.textPrimary,
            ),
          ),
          child: child!,
        );
      },
    );
    if (date != null) {
      setState(() {
        _focused = date;
        _controller.displayDate = date;
      });
    }
  }

  void _pickMonth() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _focused,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      initialDatePickerMode: DatePickerMode.year,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: AppColors.primary,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: AppColors.textPrimary,
            ),
          ),
          child: child!,
        );
      },
    );
    if (date != null) {
      setState(() {
        _focused = DateTime(date.year, date.month);
        _controller.displayDate = _focused;
      });
    }
  }

  void _pickYear() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _focused,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      initialDatePickerMode: DatePickerMode.year,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: AppColors.primary,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: AppColors.textPrimary,
            ),
          ),
          child: child!,
        );
      },
    );
    if (date != null) {
      setState(() {
        _focused = DateTime(date.year);
      });
    }
  }

  void _pickIsoWeek() async {
    // Simplified week picker - in practice you might want a more sophisticated picker
    final date = await showDatePicker(
      context: context,
      initialDate: _focused,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: AppColors.primary,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: AppColors.textPrimary,
            ),
          ),
          child: child!,
        );
      },
    );
    if (date != null) {
      setState(() {
        _focused = date;
        _controller.displayDate = date;
      });
    }
  }

  String _weekRange(DateTime date) {
    final startOfWeek = date.subtract(Duration(days: date.weekday - 1));
    final endOfWeek = startOfWeek.add(const Duration(days: 6));
    return '${DateFormat('d MMM').format(startOfWeek)} - ${DateFormat('d MMM').format(endOfWeek)}';
  }

  int _isoWeek(DateTime date) {
    final dayOfYear = int.parse(DateFormat('D').format(date));
    return ((dayOfYear - date.weekday + 10) / 7).floor();
  }
}

class MeetingDataSource extends CalendarDataSource {
  MeetingDataSource(List<Appointment> source) {
    appointments = source;
  }
}

// Legacy CalendarView class for backward compatibility
class CalendarView extends StatefulWidget {
  final String token;
  
  const CalendarView({super.key, required this.token});

  @override
  State<CalendarView> createState() => _CalendarViewState();
}

class _CalendarViewState extends State<CalendarView> {
  DateTime? _selectedDate;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: Text('Calendar'),
        backgroundColor: Colors.white,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
      ),
      body: CalendarScreen(token: widget.token),
    );
  }
}
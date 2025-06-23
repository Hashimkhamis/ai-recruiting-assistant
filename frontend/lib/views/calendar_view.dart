// lib/views/calendar_view.dart

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:syncfusion_flutter_calendar/calendar.dart';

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
      final pid = t.project.id;

      // Filter nur anwenden, wenn jeweils nicht null UND nicht leer
      if (widget.selectedProjectIds?.isNotEmpty == true &&
          !widget.selectedProjectIds!.contains(pid)) continue;
      if (widget.selectedStatuses?.isNotEmpty == true &&
          !widget.selectedStatuses!.contains(t.status)) continue;
      if (widget.selectedPriorities?.isNotEmpty == true &&
          !widget.selectedPriorities!.contains(t.priority)) continue;

      final d = t.dueDate;
      source.add(Appointment(
        startTime: DateTime(d.year, d.month, d.day, 9, 0),
        endTime: DateTime(d.year, d.month, d.day, 10, 0),
        subject: t.title,
        color: _projects.firstWhere((p) => p.id == pid).color,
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
            color: Colors.black87,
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
      Text(text, style: const TextStyle(color: Colors.black87)),
      const Icon(Icons.arrow_drop_down, size: 18, color: Colors.black54),
    ]),
  );

  ToggleButtons _viewToggle() {
    final selected = MyView.values.map((v) => v == _current).toList();
    return ToggleButtons(
      isSelected: selected,
      borderRadius: BorderRadius.circular(8),
      constraints: const BoxConstraints(minWidth: 40, minHeight: 36),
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
  );

  Widget _monthAppointmentBuilder(
      BuildContext _, CalendarAppointmentDetails details) {
    final a = details.appointments.first as Appointment;
    return Padding(
      padding: const EdgeInsets.only(right: 2, bottom: 1),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: a.color.withOpacity(0.85),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Text(
          a.subject,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 10,
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  GridView _yearView() => GridView.builder(
    padding: const EdgeInsets.all(24),
    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount: 3,
      mainAxisSpacing: 24,
      crossAxisSpacing: 24,
      childAspectRatio: 1.2,
    ),
    itemCount: 12,
    itemBuilder: (_, i) => GestureDetector(
      onTap: () {
        setState(() {
          _focused = DateTime(_focused.year, i + 1, 1);
          _current = MyView.month;
          _controller
            ..displayDate = _focused
            ..view = CalendarView.month;
        });
      },
      child: Center(
          child: Text(
            DateFormat.MMMM().format(DateTime(0, i + 1)),
            style: const TextStyle(color: Colors.black87),
          )),
    ),
  );

  Future<T?> _wheelPicker<T>({
    required int itemCount,
    required int initial,
    required Widget Function(int) label,
    required T Function(int) value,
  }) {
    int current = initial;
    final ctrl = FixedExtentScrollController(initialItem: initial);
    WidgetsBinding.instance
        .addPostFrameCallback((_) => ctrl.jumpToItem(initial));
    return showModalBottomSheet<T>(
      context: context,
      builder: (_) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () => Navigator.pop(context, value(current)),
              child: const Text('Done'),
            ),
          ),
          SizedBox(
            height: 200,
            child: CupertinoPicker.builder(
              scrollController: ctrl,
              itemExtent: 36,
              magnification: 1.05,
              useMagnifier: true,
              selectionOverlay:
              const CupertinoPickerDefaultSelectionOverlay(
                background: Colors.transparent,
              ),
              onSelectedItemChanged: (i) => current = i,
              childCount: itemCount,
              itemBuilder: (_, i) => Center(child: label(i)),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _pickDay() async {
    final days = DateUtils.getDaysInMonth(_focused.year, _focused.month);
    final sel = await _wheelPicker<int>(
      itemCount: days,
      initial: _focused.day - 1,
      label: (i) => Text('${i + 1}'),
      value: (i) => i + 1,
    );
    if (sel != null) {
      setState(() {
        _focused = DateTime(_focused.year, _focused.month, sel);
        _controller.displayDate = _focused;
      });
    }
  }

  Future<void> _pickMonth() async {
    final sel = await _wheelPicker<int>(
      itemCount: 12,
      initial: _focused.month - 1,
      label: (i) => Text(DateFormat.MMMM().format(DateTime(0, i + 1))),
      value: (i) => i + 1,
    );
    if (sel != null) {
      setState(() {
        _focused = DateTime(_focused.year, sel, 1);
        _controller.displayDate = _focused;
      });
    }
  }

  Future<void> _pickYear() async {
    const first = 2025, span = 50;
    final sel = await _wheelPicker<int>(
      itemCount: span,
      initial: _focused.year - first,
      label: (i) => Text('${first + i}'),
      value: (i) => first + i,
    );
    if (sel != null) {
      setState(() {
        _focused = DateTime(sel, _focused.month, _focused.day);
        _controller.displayDate = _focused;
      });
    }
  }

  Future<void> _pickIsoWeek() async {
    final total = _isoWeek(DateTime(_focused.year, 12, 28));
    final sel = await _wheelPicker<int>(
      itemCount: total,
      initial: _isoWeek(_focused) - 1,
      label: (i) {
        final monday = _firstIsoMonday(_focused.year)
            .add(Duration(days: i * 7));
        return Text('KW ${i + 1} • ${_weekRange(monday)}');
      },
      value: (i) => i,
    );
    if (sel != null) {
      final monday = _firstIsoMonday(_focused.year)
          .add(Duration(days: sel * 7));
      setState(() {
        _focused = monday;
        _controller.displayDate = monday;
      });
    }
  }

  String _weekRange(DateTime d) {
    final mo = d.subtract(Duration(days: d.weekday - 1));
    final su = mo.add(const Duration(days: 6));
    return '${DateFormat('d MMM').format(mo)} – '
        '${DateFormat('d MMM y').format(su)}';
  }

  int _isoWeek(DateTime d) {
    final thu = d.add(Duration(days: 4 - (d.weekday % 7)));
    final firstThu = DateTime(thu.year, 1, 4)
        .subtract(Duration(days: DateTime(thu.year, 1, 4).weekday % 7));
    return (thu.difference(firstThu).inDays ~/ 7) + 1;
  }

  DateTime _firstIsoMonday(int year) =>
      DateTime(year, 1, 4)
          .subtract(Duration(days: DateTime(year, 1, 4).weekday - 1));

  void _onTap(CalendarTapDetails details) {
    if (details.targetElement != CalendarElement.appointment ||
        (details.appointments?.isEmpty ?? true)) return;
    final a = details.appointments!.first as Appointment;
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(a.subject,
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(DateFormat('EEE, d MMM yyyy • HH:mm')
                .format(a.startTime)),
          ],
        ),
      ),
    );
  }
}

class MeetingDataSource extends CalendarDataSource {
  MeetingDataSource(List<Appointment> source) {
    appointments = source;
  }
}
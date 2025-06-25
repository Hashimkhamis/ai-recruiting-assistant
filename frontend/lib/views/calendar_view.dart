// lib/views/calendar_view.dart

import 'dart:async';
import 'dart:ui';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

// Syncfusion Calendar
import 'package:syncfusion_flutter_calendar/calendar.dart';

// Google Sign-In & Calendar API
import 'package:google_sign_in/google_sign_in.dart';
import 'package:googleapis/calendar/v3.dart' as calendar_api;
import 'package:http/http.dart' as http;

import '../models/task.dart';
import '../models/project.dart';
import '../services/task_service.dart';
import '../services/project_service.dart';

/// HTTP-Client, der Google OAuth-Header weiterreicht.
class GoogleHttpClient extends http.BaseClient {
  final Map<String, String> _headers;
  final http.Client _inner = http.Client();
  GoogleHttpClient(this._headers);
  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    request.headers.addAll(_headers);
    return _inner.send(request);
  }
}

enum MyView { day, week, month, year }

class CalendarScreen extends StatefulWidget {
  final String token;
  final Set<int>? selectedProjectIds;
  final Set<String>? selectedStatuses;
  final Set<String>? selectedPriorities;
  final bool showGoogle;
  final List<Project>? projects;
  final Function(bool)? onShowGoogleChanged;

  const CalendarScreen({
    Key? key,
    required this.token,
    this.selectedProjectIds,
    this.selectedStatuses,
    this.selectedPriorities,
    this.showGoogle = false,
    this.projects,
    this.onShowGoogleChanged,
  }) : super(key: key);

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  final CalendarController _controller = CalendarController();

  List<Appointment> _appointments = [];
  List<Task> _tasks = [];
  List<Project> _projects = [];
  MyView _current = MyView.month;
  DateTime _focused = DateTime.now();
  List<DateTime> _visibleDates = [];

  // Google Sign-In
  GoogleSignIn? _googleSignIn;
  GoogleSignInAccount? _currentAccount;

  @override
  void initState() {
    super.initState();
    _controller.view = CalendarView.month;

    // sichtbare Tage initial auf aktuellen Monat
    final first = DateTime(_focused.year, _focused.month, 1);
    final last = DateTime(_focused.year, _focused.month + 1, 0);
    _visibleDates =
        List.generate(last.day, (i) => first.add(Duration(days: i)));

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeGoogle();
      _loadAll();
    });
  }


  @override
  void didUpdateWidget(covariant CalendarScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Wenn einer der Filter sich ändert, lade die Termine neu
    if (widget.selectedProjectIds != oldWidget.selectedProjectIds ||
        widget.selectedStatuses   != oldWidget.selectedStatuses   ||
        widget.selectedPriorities != oldWidget.selectedPriorities ||
        widget.showGoogle         != oldWidget.showGoogle) {
      _loadAppointments();
    }
  }

  Future<void> _loadAll() async {
    // Projekte laden
    if (widget.projects != null) {
      _projects = widget.projects!;
    } else {
      _projects = await ProjectService(widget.token).fetchProjects();
    }
    await _loadAppointments();
  }

  Future<void> _loadAppointments() async {
    // fetch all tasks
    final allTasks = await TaskService(widget.token).fetchTasks();

    // apply filters here so both the calendar and the monthCellBuilder see the same subset
    final filtered = allTasks.where((t) {
      if (widget.selectedProjectIds?.isNotEmpty == true &&
          !widget.selectedProjectIds!.contains(t.project.id)) return false;
      if (widget.selectedStatuses?.isNotEmpty == true &&
          !widget.selectedStatuses!.contains(t.status)) return false;
      // if (widget.selectedPriorities?.isNotEmpty == true &&
      //     !widget.selectedPriorities!.contains(t.priority)) continue;
      return true;
    }).toList();

    // rebuild appointments off that filtered list
    final source = <Appointment>[];
    for (final t in filtered) {
      final d = t.dueDate;
      final proj = _projects.firstWhere((p) => p.id == t.project.id, orElse: () {
        return Project(
          id: t.project.id,
          title: 'Unknown',
          description: '',
          status: 'Aktiv',
          startDate: DateTime.now(),
          endDate: DateTime.now(),
          color: Colors.grey,
        );
      });
      source.add(Appointment(
        id: t.id,
        startTime: DateTime(d.year, d.month, d.day, 9, 0),
        endTime:   DateTime(d.year, d.month, d.day, 10, 0),
        subject:   t.title,
        color:     proj.color,
        notes:
        'Projekt: ${proj.title}\nStatus: ${t.status}\nPriorität: ${t.priority}',
      ));
    }

    setState(() {
      _tasks = filtered;       // monthCellBuilder now only sees filtered tasks
      _appointments = source;
    });
  }

  void _initializeGoogle() {
    _googleSignIn = GoogleSignIn(
      scopes: [calendar_api.CalendarApi.calendarReadonlyScope],
      // clientId für Web falls nötig:
      // clientId: 'YOUR_CLIENT_ID.apps.googleusercontent.com',
    );
    _googleSignIn!
        .onCurrentUserChanged
        .listen((acc) => setState(() => _currentAccount = acc));
    _googleSignIn!.signInSilently();
  }

  Widget _buildViewToggle() {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _viewButton('Month', MyView.month),
          _viewButton('Week', MyView.week),
          _viewButton('Day', MyView.day),
        ],
      ),
    );
  }

  Widget _viewButton(String label, MyView view) {
    final sel = _current == view;
    return InkWell(
      onTap: () => setState(() {
        _current = view;
        _controller.view = {
          MyView.day: CalendarView.day,
          MyView.week: CalendarView.week,
          MyView.month: CalendarView.month,
          MyView.year: CalendarView.month,
        }[view]!;
      }),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: sel ? Colors.grey.shade100 : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: sel ? FontWeight.w600 : FontWeight.normal,
            color: sel ? Colors.black87 : Colors.grey.shade700,
          ),
        ),
      ),
    );
  }

  /// Eigene Wochentags-Labels (voll ausgeschrieben)
  Widget _buildCustomDayLabels() {
    final days = [
      'Sunday',
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday'
    ];
    return Container(
      height: 40,
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
      ),
      child: Row(
        children: days
            .map((day) => Expanded(
          child: Center(
            child: Text(
              day,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade700,
              ),
            ),
          ),
        ))
            .toList(),
      ),
    );
  }

  SfCalendar _buildCalendar() => SfCalendar(
    backgroundColor: Colors.white,
    controller: _controller,
    dataSource: MeetingDataSource(_appointments),
    headerHeight: 0, // eigenes Header-Layout
    viewHeaderHeight: 0,
    showNavigationArrow: false,
    showDatePickerButton: false,
    showWeekNumber: false,
    allowDragAndDrop: false,
    allowAppointmentResize: false,
    cellBorderColor: Colors.grey.shade200,
    todayHighlightColor: Colors.blue,
    selectionDecoration: BoxDecoration(
      color: Colors.transparent,
      border: Border.all(color: Colors.blue, width: 2),
      borderRadius: BorderRadius.circular(4),
    ),
    monthViewSettings: MonthViewSettings(
      showTrailingAndLeadingDates: true,
      numberOfWeeksInView: 5,
      showAgenda: false,
      appointmentDisplayMode: MonthAppointmentDisplayMode.none,
      monthCellStyle: MonthCellStyle(
        textStyle: TextStyle(fontSize: 14, color: Colors.black87),
        trailingDatesTextStyle: TextStyle(fontSize: 14, color: Colors.grey),
        leadingDatesTextStyle: TextStyle(fontSize: 14, color: Colors.grey),
      ),
    ),
    monthCellBuilder: _monthCellBuilder,
    appointmentBuilder: _appointmentBuilder,
    timeSlotViewSettings: const TimeSlotViewSettings(
      startHour: 6,
      endHour: 22,
      timeIntervalHeight: 60,
      timeFormat: 'h a',
      timeRulerSize: 50,
    ),
    onViewChanged: (details) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _visibleDates = details.visibleDates;
        _focused = _visibleDates[_visibleDates.length ~/ 2];
        setState(() {});
      });
    },
    onTap: _onCalendarTap,
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F7),
      body: Column(
        children: [
          // ─── Custom AppBar ─────────────────────────────────────
          Container(
            height: 56,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 1,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.chevron_left),
                  onPressed: () {
                    // Always show week containing first day of previous month
                    final prevMonthFirst = DateTime(_focused.year, _focused.month - 1, 1);
                    _controller.displayDate = prevMonthFirst;
                    setState(() {
                      _focused = prevMonthFirst;
                    });
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.chevron_right),
                  onPressed: () {
                    // Always show week containing first day of next month
                    final nextMonthFirst = DateTime(_focused.year, _focused.month + 1, 1);
                    _controller.displayDate = nextMonthFirst;
                    setState(() {
                      _focused = nextMonthFirst;
                    });
                  },
                ),
                const SizedBox(width: 16),
                Text(
                  DateFormat('MMMM, yyyy').format(_focused),
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                _buildViewToggle(),
                const SizedBox(width: 16),
                // Cloud-Button statt "Today"
                IconButton(
                  icon: Icon(
                    widget.showGoogle ? Icons.cloud_done : Icons.cloud_off,
                    color: Colors.black87,
                  ),
                  tooltip: widget.showGoogle
                      ? 'Google-Termine ausblenden'
                      : 'Google-Termine einblenden',
                  onPressed: widget.onShowGoogleChanged != null
                      ? () => widget.onShowGoogleChanged!(!widget.showGoogle)
                      : null,
                ),
                const SizedBox(width: 16),
              ],
            ),
          ),

          // ─── Calendar Container ────────────────────────────────
          Expanded(
            child: Container(
              margin: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Column(
                  children: [
                    _buildCustomDayLabels(),
                    Expanded(child: _buildCalendar()),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  //─────────────────────── monthCellBuilder ─────────────────────────
  Widget _monthCellBuilder(BuildContext ctx, MonthCellDetails details) {
    final date = details.date;
    final dayTasks = _tasks.where((t) {
      final d = t.dueDate;
      return d.year == date.year && d.month == date.month && d.day == date.day;
    }).toList();

    final isOutside = date.month != _focused.month;
    final isToday = date.year == DateTime.now().year &&
        date.month == DateTime.now().month &&
        date.day == DateTime.now().day;

    return LayoutBuilder(builder: (context, constraints) {
      final cellHeight = constraints.maxHeight;
      final maxShow = ((cellHeight - 30) / 25).floor().clamp(0, dayTasks.length);

      return Container(
        decoration: BoxDecoration(
          color: isOutside ? Colors.grey.shade50 : Colors.white,
          border: Border.all(color: Colors.grey.shade200, width: 0.5),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Datum
            Padding(
              padding: const EdgeInsets.all(6),
              child: Text(
                date.day.toString(),
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: isToday ? FontWeight.bold : FontWeight.normal,
                  color: isOutside ? Colors.grey : Colors.black87,
                ),
              ),
            ),
            // Tasks
            if (dayTasks.isNotEmpty)
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      ...dayTasks.take(maxShow).map((t) {
                        return _buildTaskItem(t);
                      }),
                      if (dayTasks.length > maxShow)
                        Padding(
                          padding: const EdgeInsets.only(left: 4, top: 2),
                          child: InkWell(
                            onTap: () => _showAllTasksForDay(date, dayTasks),
                            child: Text(
                              '+${dayTasks.length - maxShow} more',
                              style: TextStyle(
                                fontSize: 10,
                                color: Colors.blue.shade600,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      );
    });
  }

  Widget _buildTaskItem(Task t) {
    final proj = _projects.firstWhere((p) => p.id == t.project.id,
        orElse: () => Project(
            id: t.project.id,
            title: 'Unknown',
            description: '',
            status: 'Aktiv',
            startDate: DateTime.now(),
            endDate: DateTime.now(),
            color: Colors.grey));
    return GestureDetector(
      onTap: () => _showTaskDialog(t),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.purple.shade600,
          borderRadius: BorderRadius.circular(4),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                t.title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const Icon(
              Icons.chevron_right,
              size: 12,
              color: Colors.white70,
            ),
          ],
        ),
      ),
    );
  }

  void _showAllTasksForDay(DateTime date, List<Task> tasks) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Container(
          width: 400,
          constraints:
          BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.7),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(20)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.calendar_today, color: Colors.grey.shade700),
                    const SizedBox(width: 12),
                    Text(
                      DateFormat('EEEE, MMMM d, y').format(date),
                      style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  padding: const EdgeInsets.all(16),
                  itemCount: tasks.length,
                  itemBuilder: (c, i) {
                    final task = tasks[i];
                    final project = _projects.firstWhere(
                            (p) => p.id == task.project.id,
                        orElse: () => Project(
                            id: task.project.id,
                            title: 'Unknown',
                            description: '',
                            status: 'Aktiv',
                            startDate: DateTime.now(),
                            endDate: DateTime.now(),
                            color: Colors.grey));
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: Container(
                          width: 4,
                          height: 40,
                          color: project.color,
                        ),
                        title: Text(task.title),
                        subtitle: Text(project.title),
                        trailing: Icon(Icons.chevron_right,
                            color: Colors.grey.shade400),
                        onTap: () {
                          Navigator.pop(context);
                          _showTaskDialog(task);
                        },
                      ),
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Close'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _appointmentBuilder(
      BuildContext context, CalendarAppointmentDetails details) {
    final a = details.appointments.first as Appointment;
    return GestureDetector(
      onTap: () {
        // finde alle Tasks mit passender ID
        final matches = _tasks.where((t) => t.id == a.id).toList();
        if (matches.isNotEmpty) {
          _showTaskDialog(matches.first);
        }
      },
      child: Container(
        decoration: BoxDecoration(
          color: a.color.withOpacity(0.9),
          borderRadius: BorderRadius.circular(4),
        ),
        padding: const EdgeInsets.all(4),
        child: Text(
          a.subject,
          style: const TextStyle(
              fontSize: 12, color: Colors.white, fontWeight: FontWeight.w600),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }

  void _editTask(Task task) {
    // TODO: navigate to your task editing screen
  }

  void _showTaskDialog(Task task) {
    final project = task.project ??
        Project(
          id: -1,
          title: 'Unknown Project',
          description: '',
          status: 'Aktiv',
          startDate: DateTime.now(),
          endDate: DateTime.now(),
          color: Colors.grey,
        );
    final priorityColor = {
      'DRINGEND': Colors.red,
      'WICHTIG': Colors.orange,
      'NICHT_DRINGEND': Colors.blue,
      'UNWICHTIG': Colors.grey,
    }[task.priority] ?? Colors.grey;
    final statusColor = {
      'TODO': Colors.orange,
      'IN_PROGRESS': Colors.blue,
      'REVIEW': Colors.purple,
      'DONE': Colors.green,
    }[task.status] ?? Colors.grey;
    showDialog(
      context: context,
      barrierColor: Colors.black.withOpacity(0.3),
      builder: (c) => BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
        child: Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          child: Container(
            width: MediaQuery.of(context).size.width * 0.6,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 20,
                    offset: const Offset(0, 10)),
              ],
            ),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              // Header
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                      colors: [
                        project.color.withOpacity(0.8),
                        project.color
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight),
                  borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(20)),
                ),
                child: Row(children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12)),
                    child:
                    const Icon(Icons.task_alt, color: Colors.white),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(task.title,
                              style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white)),
                          const SizedBox(height: 4),
                          Text(project.title,
                              style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.white.withOpacity(0.9))),
                        ],
                      ))
                ]),
              ),
              // Content
              Container(
                padding: const EdgeInsets.all(24),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Left: Description & Due Date
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (task.description.isNotEmpty) ...[
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(Icons.description_outlined, size: 20, color: Colors.grey.shade600),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text('Description', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.grey.shade600)),
                                      const SizedBox(height: 4),
                                      Text(task.description, style: const TextStyle(fontSize: 14)),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),
                          ],
                          Row(
                            children: [
                              Icon(Icons.calendar_today_outlined, size: 20, color: Colors.grey.shade600),
                              const SizedBox(width: 12),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Due Date', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.grey.shade600)),
                                  const SizedBox(height: 2),
                                  Text(DateFormat('EEEE, MMMM d, y').format(task.dueDate), style: const TextStyle(fontSize: 14)),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 32),
                    // Right: Status & Priority
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.assignment_turned_in_outlined, size: 20, color: Colors.grey.shade600),
                              const SizedBox(width: 12),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Status', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.grey.shade600)),
                                  const SizedBox(height: 2),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(color: statusColor.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
                                    child: Text(task.status.replaceAll('_', ' '), style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: statusColor)),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          Row(
                            children: [
                              Icon(Icons.flag_outlined, size: 20, color: Colors.grey.shade600),
                              const SizedBox(width: 12),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Priority', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.grey.shade600)),
                                  const SizedBox(height: 2),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(color: priorityColor.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
                                    child: Text(task.priority.replaceAll('_', ' '), style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: priorityColor)),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              // Footer
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                    color: Colors.grey.shade50,
                    borderRadius: const BorderRadius.vertical(
                        bottom: Radius.circular(20))),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () {
                        Navigator.pop(context);
                        // TODO: implement task editing flow
                        _editTask(task);
                      },
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      ),
                      child: const Text(
                        'Edit',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                    const SizedBox(width: 8),
                    TextButton(
                        onPressed: () => Navigator.pop(context),
                        style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 24, vertical: 12)),
                        child: const Text('Close',
                            style:
                            TextStyle(fontWeight: FontWeight.w600))),
                  ],
                ),
              )
            ]),
          ),
        ),
      ),
    );
  }

  void _onCalendarTap(CalendarTapDetails details) {
    if (details.targetElement == CalendarElement.appointment &&
        details.appointments != null &&
        details.appointments!.isNotEmpty) {
      final a = details.appointments!.first as Appointment;
      final task = _tasks.firstWhere((t) => t.id == a.id,
          orElse: () => Task.fromJson({}));
      _showTaskDialog(task);
    }
  }
}

/// DataSource für SfCalendar
class MeetingDataSource extends CalendarDataSource {
  MeetingDataSource(List<Appointment> source) {
    appointments = source;
  }
}
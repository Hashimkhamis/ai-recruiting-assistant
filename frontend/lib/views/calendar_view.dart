// lib/views/calendar_view.dart

import 'dart:async';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

// Syncfusion Calendar
import 'package:syncfusion_flutter_calendar/calendar.dart';
import '../core/theme/app_colors.dart';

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

class CalendarViewPage extends StatefulWidget {
  final String token;
  final Set<int>? selectedProjectIds;
  final Set<String>? selectedStatuses;
  final Set<String>? selectedPriorities;
  final bool showGoogle;
  final List<Project>? projects;
  final Function(bool)? onShowGoogleChanged;

  const CalendarViewPage({
    super.key,
    required this.token,
    this.selectedProjectIds,
    this.selectedStatuses,
    this.selectedPriorities,
    this.showGoogle = false,
    this.projects,
    this.onShowGoogleChanged,
  });

  @override
  State<CalendarViewPage> createState() => _CalendarViewPageState();
}

class _CalendarViewPageState extends State<CalendarViewPage> {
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
    _tasks = await TaskService(widget.token).fetchTasks();
    final source = <Appointment>[];

    // Tasks → Termine
    for (final t in _tasks) {
      final pid = t.project?.id; // Handle nullable project
      
      // Enhanced filtering with null safety
      if (widget.selectedProjectIds?.isNotEmpty == true &&
          pid != null &&
          !widget.selectedProjectIds!.contains(pid)) {
        continue;
      }
      if (widget.selectedStatuses?.isNotEmpty == true &&
          !widget.selectedStatuses!.contains(t.status)) {
        continue;
      }
      if (widget.selectedPriorities?.isNotEmpty == true &&
          !widget.selectedPriorities!.contains(t.priorityString)) {
        continue;
      }

      final d = t.dueDate ?? DateTime.now();
      
      // Enhanced project handling with null safety
      final proj = t.project != null 
          ? _projects.firstWhere((p) => p.id == pid, orElse: () {
              return Project(
                id: pid,
                title: 'Unknown Project',
                description: '',
                startDate: DateTime.now(),
                endDate: DateTime.now(),
                color: AppColors.primary,
              );
            })
          : Project(
              title: 'Personal Task', 
              description: '', 
              startDate: DateTime.now(), 
              endDate: DateTime.now(),
              color: AppColors.primary
            );

      source.add(Appointment(
        id: t.id,
        startTime: DateTime(d.year, d.month, d.day, 9, 0),
        endTime: DateTime(d.year, d.month, d.day, 10, 0),
        subject: t.title,
        color: proj.color,
        notes: 'Projekt: ${proj.title}\nStatus: ${t.status}\nPriorität: ${t.priorityString ?? 'Keine'}',
      ));
    }

    // TODO: Google-Events hinzufügen, wenn widget.showGoogle == true

    setState(() => _appointments = source);
  }

  void _initializeGoogle() {
    _googleSignIn = GoogleSignIn(
      scopes: [calendar_api.CalendarApi.calendarReadonlyScope],
      // clientId für Web falls nötig:
      // clientId: 'YOUR_CLIENT_ID.apps.googleusercontent.com',
    );
    _googleSignIn!.onCurrentUserChanged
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

  SfCalendar _buildCalendar() => SfCalendar(
    backgroundColor: Colors.white,
    controller: _controller,
    dataSource: MeetingDataSource(_appointments),
    headerHeight: 50,
    headerStyle: const CalendarHeaderStyle(
      backgroundColor: Colors.transparent,
      textAlign: TextAlign.center,
      textStyle: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: Colors.black87,
      ),
    ),
    viewHeaderStyle: ViewHeaderStyle(
      backgroundColor: Colors.grey.shade50,
      dayTextStyle: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        color: Colors.grey.shade700,
      ),
    ),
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
    // Volle Wochentagsnamen automatisch übernimmt Syncfusion hier leider nicht.
    monthViewSettings: const MonthViewSettings(
      showTrailingAndLeadingDates: false, // keine anderen Monate
      showAgenda: false,
      appointmentDisplayMode: MonthAppointmentDisplayMode.none,
      monthCellStyle: MonthCellStyle(
        textStyle: TextStyle(fontSize: 14, color: Colors.black87),
        trailingDatesTextStyle:
        TextStyle(fontSize: 14, color: Colors.transparent),
        leadingDatesTextStyle:
        TextStyle(fontSize: 14, color: Colors.transparent),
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
                  onPressed: () => _controller.backward!(),
                ),
                IconButton(
                  icon: const Icon(Icons.chevron_right),
                  onPressed: () => _controller.forward!(),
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
                    widget.showGoogle
                        ? Icons.cloud_done
                        : Icons.cloud_off,
                    color: Colors.black87,
                  ),
                  tooltip: widget.showGoogle
                      ? 'Google-Termine ausblenden'
                      : 'Google-Termine einblenden',
                  onPressed: widget.onShowGoogleChanged != null
                      ? () => widget.onShowGoogleChanged!(
                      !widget.showGoogle)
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
                child: _buildCalendar(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  //─────────────────────── monthCellBuilder ─────────────────────────
  Widget _monthCellBuilder(
      BuildContext ctx, MonthCellDetails details) {
    final date = details.date;
    final dayTasks = _tasks.where((t) {
      final d = t.dueDate;
      return d.year == date.year &&
          d.month == date.month &&
          d.day == date.day;
    }).toList();

    final isOutside = date.month != _focused.month;
    final isToday = date.year == DateTime.now().year &&
        date.month == DateTime.now().month &&
        date.day == DateTime.now().day;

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
                fontWeight:
                isToday ? FontWeight.bold : FontWeight.normal,
                color: isOutside ? Colors.grey : Colors.black87,
              ),
            ),
          ),
          // Bis zu 2 Tasks, lila mit Pfeil
          ...dayTasks.take(2).map((t) {
            return GestureDetector(
              onTap: () => _showTaskDialog(t),
              child: Container(
                margin: const EdgeInsets.symmetric(
                    horizontal: 4, vertical: 2),
                padding: const EdgeInsets.symmetric(
                    horizontal: 6, vertical: 4),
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
          }),
          if (dayTasks.length > 2)
            Padding(
              padding: const EdgeInsets.only(left: 4, top: 2),
              child: Text(
                '+${dayTasks.length - 2} more',
                style: TextStyle(
                    fontSize: 10, color: Colors.grey.shade600),
              ),
            ),
        ],
      ),
    );
  }

  //─────────────────────── appointmentBuilder ────────────────────────
  Widget _appointmentBuilder(
      BuildContext context, CalendarAppointmentDetails details) {
    final a = details.appointments.first as Appointment;
    return GestureDetector(
      onTap: () => _showTaskDialog(_tasks.firstWhere(
              (t) => t.id == a.id,
          orElse: () => Task.fromJson({}))),
      child: Container(
        decoration: BoxDecoration(
          color: a.color.withOpacity(0.9),
          borderRadius: BorderRadius.circular(4),
        ),
        padding: const EdgeInsets.all(4),
        child: Text(
          a.subject,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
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

  //─────────────────────── Task-Details Dialog ──────────────────────
  void _showTaskDialog(Task t) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(t.title,
            style:
            const TextStyle(fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _detailRow(Icons.description, t.description),
            const SizedBox(height: 8),
            _detailRow(Icons.calendar_today,
                DateFormat.yMMMMd().format(t.dueDate)),
            const SizedBox(height: 8),
            _detailRow(Icons.work, t.project.title),
            const SizedBox(height: 8),
            _detailRow(Icons.check_circle, t.status),
            const SizedBox(height: 8),
            _detailRow(Icons.flag, t.priority),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _detailRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Colors.grey.shade600),
        const SizedBox(width: 8),
        Expanded(child: Text(text)),
      ],
    );
  }
}

/// DataSource für SfCalendar
class MeetingDataSource extends CalendarDataSource {
  MeetingDataSource(List<Appointment> source) {
    appointments = source;
  }
}


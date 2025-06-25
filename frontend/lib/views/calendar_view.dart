// lib/views/calendar_view.dart

import 'dart:async';
import 'dart:ui';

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


  @override
  void didUpdateWidget(covariant CalendarViewPage oldWidget) {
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

    // Tasks → Termine
    final source = <Appointment>[];
    final filteredTasks = <Task>[];

    for (final t in allTasks) {
      final pid = t.project?.id; // Handle nullable project
      
      // Enhanced filtering with null safety
      if (widget.selectedProjectIds?.isNotEmpty == true &&
          (pid == null || !widget.selectedProjectIds!.contains(pid))) {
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
                status: 'Aktiv',
                startDate: DateTime.now(),
                endDate: DateTime.now(),
                color: AppColors.primary,
              );
            })
          : Project(
              id: -1,
              title: 'Personal Task', 
              description: '',
              status: 'Aktiv',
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
        notes: 'Projekt: ${proj.title}\nStatus: ${t.status}\nPriorität: ${t.priorityString}',
      ));
      filteredTasks.add(t);
    }

    if (widget.showGoogle && _currentAccount != null) {
      final authHeaders = await _currentAccount!.authHeaders;
      final client = GoogleHttpClient(authHeaders);
      final api = calendar_api.CalendarApi(client);
      final events = await api.events.list('primary');
      
      for (final e in events.items ?? []) {
        final start = e.start?.dateTime ?? e.start?.date;
        final end = e.end?.dateTime ?? e.end?.date;
        if (start != null && end != null) {
          source.add(Appointment(
            startTime: start,
            endTime: end,
            subject: e.summary ?? 'Ohne Titel',
            color: Colors.redAccent,
            notes: e.description,
            isAllDay: e.start?.date != null,
          ));
        }
      }
    }

    setState(() {
      _tasks = filteredTasks;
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
        switch (_current) {
          case MyView.day: _controller.view = CalendarView.day; break;
          case MyView.week: _controller.view = CalendarView.week; break;
          case MyView.month: _controller.view = CalendarView.month; break;
          case MyView.year: _controller.view = CalendarView.schedule; break;
        }
      }),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: sel ? AppColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: sel ? Colors.white : Colors.black87,
            fontWeight: sel ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  void onVisibleDatesChanged(VisibleDatesChangedDetails details) {
    _visibleDates = details.visibleDates;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kalender'),
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        actions: [
          _buildViewToggle(),
          const SizedBox(width: 16),
          if (_currentAccount == null)
            ElevatedButton.icon(
              onPressed: () => _googleSignIn?.signIn(),
              icon: const Icon(Icons.login),
              label: const Text('Login mit Google'),
            )
          else
            ElevatedButton.icon(
              onPressed: () => _googleSignIn?.signOut(),
              icon: const Icon(Icons.logout),
              label: const Text('Logout'),
            ),
          const SizedBox(width: 16),
        ],
      ),
      body: SfCalendar(
        controller: _controller,
        dataSource: _AppointmentDataSource(_appointments),
        view: _current == MyView.day ? CalendarView.day :
              _current == MyView.week ? CalendarView.week :
              CalendarView.month,
        onVisibleDatesChanged: onVisibleDatesChanged,
        monthCellBuilder: _monthCellBuilder,
        appointmentBuilder: _appointmentBuilder,
        // ... (weitere Kalender-Einstellungen)
      ),
    );
  }

  Widget _monthCellBuilder(BuildContext context, MonthCellDetails details) {
    // Extrahiere Aufgaben für diesen Tag.
    final daily = _tasks
        .where((t) =>
            t.dueDate != null &&
            t.dueDate!.year == details.date.year &&
            t.dueDate!.month == details.date.month &&
            t.dueDate!.day == details.date.day)
        .toList();

    return Container(
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: Colors.grey.shade200),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(4.0),
            child: Text(
              '${details.date.day}',
              style: TextStyle(
                  fontWeight: details.date.month == _focused.month
                      ? FontWeight.bold
                      : FontWeight.normal,
                  color: details.date.month == _focused.month
                      ? Colors.black87
                      : Colors.grey),
            ),
          ),
          if (daily.isNotEmpty)
            Expanded(
              child: ListView.builder(
                itemCount: daily.length,
                itemBuilder: (context, index) {
                  final task = daily[index];
                  final proj = _projects.firstWhere(
                      (p) => p.id == task.project?.id,
                      orElse: () => Project(
                          id: -1,
                          title: 'Unknown',
                          description: '',
                          status: 'Aktiv',
                          startDate: DateTime.now(),
                          endDate: DateTime.now(),
                          color: Colors.grey));
                  return Container(
                    margin:
                        const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: proj.color.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      task.title,
                      style: const TextStyle(fontSize: 10),
                      overflow: TextOverflow.ellipsis,
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  Widget _appointmentBuilder(
    BuildContext context,
    CalendarAppointmentDetails details,
  ) {
    final appointment = details.appointments.first as Appointment;
    final isGoogle = appointment.notes?.contains('google.com') ?? false;

    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 5.0, sigmaY: 5.0),
        child: Container(
          decoration: BoxDecoration(
            color: appointment.color.withOpacity(0.7),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: appointment.color,
              width: 1,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  appointment.subject,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                if (appointment.notes != null && appointment.notes!.isNotEmpty)
                  Text(
                    appointment.notes!,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.8),
                      fontSize: 12,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                if (isGoogle)
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Icon(
                        Icons.g_translate,
                        color: Colors.white,
                        size: 16,
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AppointmentDataSource extends CalendarDataSource {
  _AppointmentDataSource(List<Appointment> source) {
    appointments = source;
  }
}


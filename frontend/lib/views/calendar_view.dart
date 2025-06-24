import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_datepicker/datepicker.dart';
import '../core/theme/app_colors.dart';

class CalendarScreen extends StatefulWidget {
  final String token;
  const CalendarScreen({super.key, required this.token});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime? _selectedDate;
  late final CalendarService _calendarService; // Beispiel Service

  @override
  void initState() {
    super.initState();
    _calendarService = CalendarService(widget.token);
    // Beispiel: Events laden beim Start
    _loadEvents();
  }

  Future<void> _loadEvents() async {
    try {
      final events = await _calendarService.fetchEvents();
      // mach was mit events, z.B. State setzen
    } catch (e) {
      // Fehlerbehandlung
      print('Fehler beim Laden der Events: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kalender'),
        actions: [
          TextButton(
            onPressed: () {
              print("Add Event clicked");
            },
            child: const Text('+ Add Event'),
          ),
        ],
      ),
      body: Row(
        children: [
          Container(
            width: 250,
            color: Colors.grey[200],
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                SfDateRangePicker(
                  selectionMode: DateRangePickerSelectionMode.single,
                  onSelectionChanged: (args) {
                    setState(() {
                      _selectedDate = args.value;
                    });
                  },
                  selectionColor: AppColors.primary,
                  todayHighlightColor: AppColors.primary,
                  headerStyle: DateRangePickerHeaderStyle(
                    textStyle: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  monthViewSettings: DateRangePickerMonthViewSettings(
                    viewHeaderStyle: DateRangePickerViewHeaderStyle(
                      textStyle: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    dayFormat: 'EEE',
                  ),
                  monthCellStyle: DateRangePickerMonthCellStyle(
                    textStyle: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 14,
                    ),
                    todayTextStyle: TextStyle(
                      color: AppColors.primary,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const Divider(),
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text("My Calendars", style: TextStyle(fontWeight: FontWeight.bold)),
                ),
                CheckboxListTile(value: true, title: const Text("Work Plan"), onChanged: (_) {}),
                CheckboxListTile(value: true, title: const Text("Project"), onChanged: (_) {}),
                CheckboxListTile(value: false, title: const Text("Holiday"), onChanged: (_) {}),
              ],
            ),
          ),
          Expanded(
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.calendar_today, size: 48, color: Colors.grey),
                  const SizedBox(height: 16),
                  Text(
                    _selectedDate != null
                        ? "Ausgewähltes Datum:\n${_selectedDate!.toLocal().toString().split(' ')[0]}"
                        : "Bitte ein Datum auswählen",
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 18),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Dummy Service, musst du implementieren
class CalendarService {
  final String token;
  CalendarService(this.token);

  Future<List<dynamic>> fetchEvents() async {
    // Beispiel: API-Aufruf mit Token im Header
    // Hier nur Dummy-Return
    await Future.delayed(const Duration(seconds: 1));
    return [];
  }
}

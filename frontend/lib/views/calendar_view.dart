import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_datepicker/datepicker.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime? _selectedDate;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kalender'),
        actions: [
          TextButton(
            onPressed: () {
              // Beispiel: Event hinzufügen
              print("Add Event clicked");
            },
            child: const Text('+ Add Event'),
          ),
        ],
      ),
      body: Row(
        children: [
          // Seitenleiste
          Container(
            width: 250,
            color: Colors.grey[200],
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                SfDateRangePicker(
                  selectionMode: DateRangePickerSelectionMode.single,
                  onSelectionChanged: (DateRangePickerSelectionChangedArgs args) {
                    setState(() {
                      _selectedDate = args.value;
                    });
                  },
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

          // Hauptbereich (Platzhalter für zukünftige Kalenderansicht)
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
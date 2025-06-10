import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class CalendarView extends StatefulWidget {
  @override
  _CalendarViewState createState() => _CalendarViewState();
}

class CalendarModeButtons extends StatelessWidget {
  final String selectedMode;
  final void Function(String) onModeChanged;

  CalendarModeButtons({
    required this.selectedMode,
    required this.onModeChanged,
  });

  final List<String> modes = ['Month', 'Week', 'Day'];

  @override
  Widget build(BuildContext context) {
    return Column(  // vertikale Anordnung der Buttons
      mainAxisSize: MainAxisSize.min,
      children: modes.map((mode) {
        final isSelected = selectedMode == mode;
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: OutlinedButton(
            onPressed: () => onModeChanged(mode),
            style: OutlinedButton.styleFrom(
              backgroundColor: isSelected ? Colors.blue[100] : null,
              minimumSize: Size(80, 40),
            ),
            child: Text(mode),
          ),
        );
      }).toList(),
    );
  }
}

class _CalendarViewState extends State<CalendarView> {
  DateTime _selectedDate = DateTime.now();
  String _calendarMode = 'Month';

  // Monat und Jahr separat speichern
  int _selectedYear = DateTime.now().year;
  int _selectedMonth = DateTime.now().month;

  void _changeCalendarMode(String mode) {
    setState(() {
      _calendarMode = mode;
    });
  }

  void _changeYear(int year) {
    setState(() {
      _selectedYear = year;
      _updateSelectedDate();
    });
  }

  void _changeMonth(int month) {
    setState(() {
      _selectedMonth = month;
      _updateSelectedDate();
    });
  }

  void _updateSelectedDate() {
    int day = _selectedDate.day;
    int lastDayOfMonth = DateTime(_selectedYear, _selectedMonth + 1, 0).day;
    if (day > lastDayOfMonth) day = lastDayOfMonth;
    _selectedDate = DateTime(_selectedYear, _selectedMonth, day);
  }

  // Monat-Kachel-Grid mit flexibler Größe
  Widget _buildMonthGrid() {
    final firstDayOfMonth = DateTime(_selectedYear, _selectedMonth, 1);
    final daysInMonth = DateTime(_selectedYear, _selectedMonth + 1, 0).day;
    final startWeekday = firstDayOfMonth.weekday;
    final weekdayNames = ['Mo', 'Di', 'Mi', 'Do', 'Fr', 'Sa', 'So'];
    final totalCells = 42; // 6 Wochen * 7 Tage

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: weekdayNames
              .map((name) => Expanded(
            child: Container(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Center(
                  child: Text(
                    name,
                    style: TextStyle(fontWeight: FontWeight.bold),
                  )),
            ),
          ))
              .toList(),
        ),
        SizedBox(height: 8),
        Expanded(
          child: LayoutBuilder(builder: (context, constraints) {
            final cellWidth = (constraints.maxWidth - 6 * 4) / 7;
            final cellHeight = cellWidth;

            return GridView.builder(
              physics: NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                childAspectRatio: 1,
                crossAxisSpacing: 4,
                mainAxisSpacing: 4,
              ),
              itemCount: totalCells,
              itemBuilder: (context, index) {
                final dayNumber = index - (startWeekday - 2);
                if (dayNumber < 1 || dayNumber > daysInMonth) {
                  return Container();
                }
                final date = DateTime(_selectedYear, _selectedMonth, dayNumber);
                final isSelected = date.year == _selectedDate.year &&
                    date.month == _selectedDate.month &&
                    date.day == _selectedDate.day;

                return GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedDate = date;
                    });
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: isSelected ? Colors.blueAccent : Colors.transparent,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: Center(
                      child: Text(
                        dayNumber.toString(),
                        style: TextStyle(
                            color: isSelected ? Colors.white : Colors.black,
                            fontWeight:
                            isSelected ? FontWeight.bold : FontWeight.normal),
                      ),
                    ),
                  ),
                );
              },
            );
          }),
        ),
      ],
    );
  }


  Widget _buildCalendarContent() {
    switch (_calendarMode) {
      case 'Day':
        return Center(
          child: Text(
            'Details für ${DateFormat('EEEE, MMMM d, y').format(_selectedDate)}',
            style: TextStyle(fontSize: 18),
          ),
        );

      case 'Week':
        final startOfWeek =
        _selectedDate.subtract(Duration(days: _selectedDate.weekday - 1));
        final days = List.generate(7, (index) => startOfWeek.add(Duration(days: index)));

        return ListView(
          children: days.map((day) {
            return ListTile(
              title: Text(DateFormat('EEEE, dd.MM.yyyy').format(day)),
              selected: day.day == _selectedDate.day &&
                  day.month == _selectedDate.month &&
                  day.year == _selectedDate.year,
              onTap: () {
                setState(() {
                  _selectedDate = day;
                  _selectedYear = day.year;
                  _selectedMonth = day.month;
                });
              },
            );
          }).toList(),
        );

      case 'Month':
      default:
        return _buildMonthGrid();
    }
  }

  // Monatsauswahl Dropdown
  Widget _buildMonthSelector() {
    return DropdownButton<int>(
      value: _selectedMonth,
      items: List.generate(12, (index) {
        final monthNumber = index + 1;
        final monthName = DateFormat.MMMM().format(DateTime(0, monthNumber));
        return DropdownMenuItem(
          value: monthNumber,
          child: Text(monthName),
        );
      }),
      onChanged: (val) {
        if (val != null) _changeMonth(val);
      },
    );
  }

  // Jahresauswahl Dropdown
  Widget _buildYearSelector() {
    final currentYear = DateTime.now().year;
    final years = List.generate(11, (index) => 2020 + index);
    return DropdownButton<int>(
      value: _selectedYear,
      items: years
          .map((year) => DropdownMenuItem(
        value: year,
        child: Text(year.toString()),
      ))
          .toList(),
      onChanged: (val) {
        if (val != null) _changeYear(val);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Calendar View'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            // Hauptbereich mit Monat + Jahr Auswahl, Kalender und Datum
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Monat + Jahr Auswahl
                  Row(
                    children: [
                      //Text('Monat: ', style: TextStyle(fontSize: 16)),
                      _buildMonthSelector(),
                      SizedBox(width: 20),
                      //Text('Jahr: ', style: TextStyle(fontSize: 16)),
                      _buildYearSelector(),
                    ],
                  ),
                  SizedBox(height: 16),
                  // Kalender-Content (Monat/Woche/Tag)
                  Expanded(child: _buildCalendarContent()),
                  SizedBox(height: 16),
                  // Ausgewähltes Datum anzeigen
                  Text(
                    'Ausgewähltes Datum: ${DateFormat('EEEE, dd.MM.yyyy').format(_selectedDate)}',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ),

            // Sidebar mit Modus-Buttons
            Container(
              width: 100,
              child: CalendarModeButtons(
                selectedMode: _calendarMode,
                onModeChanged: _changeCalendarMode,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

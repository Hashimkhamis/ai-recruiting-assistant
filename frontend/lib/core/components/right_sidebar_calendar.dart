import 'package:flutter/material.dart';
import '../../models/project.dart';
import 'ui_constants.dart';

typedef IntSetCallback = void Function(Set<int>);
typedef StringSetCallback = void Function(Set<String>);
typedef BoolCallback = void Function(bool);

class RightSidebarCalendar extends StatelessWidget {
  final List<Project>    projects;
  final Set<int>         selectedProjectIds;
  final IntSetCallback   onProjectFilterChanged;
  final Set<String>      allStatuses;
  final Set<String>      selectedStatuses;
  final StringSetCallback onStatusFilterChanged;
  final Set<String>      allPriorities;
  final Set<String>      selectedPriorities;
  final StringSetCallback onPriorityFilterChanged;
  final bool             showGoogle;
  final BoolCallback     onShowGoogleChanged;

  const RightSidebarCalendar({
    super.key,
    required this.projects,
    required this.selectedProjectIds,
    required this.onProjectFilterChanged,
    required this.allStatuses,
    required this.selectedStatuses,
    required this.onStatusFilterChanged,
    required this.allPriorities,
    required this.selectedPriorities,
    required this.onPriorityFilterChanged,
    required this.showGoogle,
    required this.onShowGoogleChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Einstellungen', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        const SizedBox(height: 16),

        // --- Projekt-Filter ---
        const Text('Projekte anzeigen', style: TextStyle(fontWeight: FontWeight.bold)),
        ...projects.map((p) {
          final id = p.id!;
          return CheckboxListTile(
            value: selectedProjectIds.contains(id),
            title: Text(p.title),
            secondary: Container(width: 12, height: 12, decoration: BoxDecoration(color: p.color, shape: BoxShape.circle)),
            dense: true,
            controlAffinity: ListTileControlAffinity.leading,
            onChanged: (v) {
              final newSet = Set<int>.from(selectedProjectIds);
              if (v == true) newSet.add(id); else newSet.remove(id);
              onProjectFilterChanged(newSet);
            },
          );
        }).toList(),
        const Divider(),

        // --- Status-Filter ---
        const Text('Status filtern', style: TextStyle(fontWeight: FontWeight.bold)),
        ...allStatuses.map((s) {
          return CheckboxListTile(
            value: selectedStatuses.contains(s),
            title: Text(s),
            dense: true,
            controlAffinity: ListTileControlAffinity.leading,
            onChanged: (v) {
              final newSet = Set<String>.from(selectedStatuses);
              if (v == true) newSet.add(s); else newSet.remove(s);
              onStatusFilterChanged(newSet);
            },
          );
        }).toList(),
        const Divider(),

        // --- Prioritäts-Filter ---
        const Text('Priorität filtern', style: TextStyle(fontWeight: FontWeight.bold)),
        ...allPriorities.map((p) {
          return CheckboxListTile(
            value: selectedPriorities.contains(p),
            title: Text(p),
            dense: true,
            controlAffinity: ListTileControlAffinity.leading,
            onChanged: (v) {
              final newSet = Set<String>.from(selectedPriorities);
              if (v == true) newSet.add(p); else newSet.remove(p);
              onPriorityFilterChanged(newSet);
            },
          );
        }).toList(),
        const Divider(),

        // --- Google-Kalender ---
        SwitchListTile(
          value: showGoogle,
          title: const Text('Google-Termine anzeigen'),
          dense: true,
          onChanged: onShowGoogleChanged,
        ),
      ]),
    );
  }
}
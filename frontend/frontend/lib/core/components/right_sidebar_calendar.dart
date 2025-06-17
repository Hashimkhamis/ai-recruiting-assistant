import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_datepicker/datepicker.dart';
import 'ui_constants.dart';

class RightCalendarSidebar extends StatelessWidget {
  const RightCalendarSidebar({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 280,
      height: double.infinity,
      color: UIConstants.backgroundSidebar,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Kalender', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 12),
          SfDateRangePicker(
            onSelectionChanged: (val) {
              // Handle selection (optional)
            },
          ),
          const SizedBox(height: 24),
          const Divider(),
          const SizedBox(height: 12),
          const Text("Kategorien", style: TextStyle(fontWeight: FontWeight.bold)),
          CheckboxListTile(
            value: true,
            title: const Text("Work Plan"),
            onChanged: (_) {},
            dense: true,
            controlAffinity: ListTileControlAffinity.leading,
          ),
          CheckboxListTile(
            value: true,
            title: const Text("Project"),
            onChanged: (_) {},
            dense: true,
            controlAffinity: ListTileControlAffinity.leading,
          ),
          CheckboxListTile(
            value: false,
            title: const Text("Holiday"),
            onChanged: (_) {},
            dense: true,
            controlAffinity: ListTileControlAffinity.leading,
          ),
        ],
      ),
    );
  }
}
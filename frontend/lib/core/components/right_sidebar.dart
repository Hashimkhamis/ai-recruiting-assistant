import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_datepicker/datepicker.dart';
import 'ui_constants.dart';
import '../theme/app_colors.dart';

class RightSidebar extends StatelessWidget {
  final bool isCalendarView;
  final void Function(DateRangePickerSelectionChangedArgs)? onDateSelected;

  const RightSidebar({
    super.key,
    this.isCalendarView = false,
    this.onDateSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 300,
      height: double.infinity,
      color: UIConstants.backgroundSidebar,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: isCalendarView ? _buildCalendarSidebar() : _buildStandardSidebar(),
      ),
    );
  }

  Widget _buildCalendarSidebar() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SfDateRangePicker(
          onSelectionChanged: onDateSelected,
          view: DateRangePickerView.month,
          showNavigationArrow: true,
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
        const Text("My Calendars", style: TextStyle(fontWeight: FontWeight.bold)),
        CheckboxListTile(value: true, title: const Text("Work Plan"), onChanged: (_) {}),
        CheckboxListTile(value: true, title: const Text("Project"), onChanged: (_) {}),
        CheckboxListTile(value: false, title: const Text("Holiday"), onChanged: (_) {}),
      ],
    );
  }

  Widget _buildStandardSidebar() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Profile
        Row(
          children: [
            const CircleAvatar(radius: 20, backgroundImage: AssetImage('assets/avatar.png')),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text('Ananda Faris', style: TextStyle(fontWeight: FontWeight.bold)),
                Text('Premium Account', style: TextStyle(fontSize: 12, color: Colors.grey)),
              ],
            ),
          ],
        ),
        const SizedBox(height: 24),

        // Projects
        const Text('Projects', style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        ...['Flazz', 'Hour', 'Circles', 'Rewatch', 'Layers'].map(
              (project) => ListTile(
            dense: true,
            leading: const CircleAvatar(radius: 10, backgroundImage: AssetImage('assets/avatar.png')),
            title: Text(project, style: const TextStyle(fontSize: 14)),
            trailing: Text(
              '${(4 + project.length) % 10 + 5} members',
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ),
        ),
        const SizedBox(height: 24),

        // Friends
        const Text('Friends', style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        ...[
          'Jenny Wilson',
          'Robert Fox',
          'Cody Fisher',
          'Wade Warren',
          'Dianne Russell'
        ].map(
              (name) => ListTile(
            dense: true,
            leading: const CircleAvatar(radius: 12, backgroundImage: AssetImage('assets/avatar.png')),
            title: Text(name, style: const TextStyle(fontSize: 14)),
            subtitle: const Text('UX Researcher', style: TextStyle(fontSize: 12)),
          ),
        ),
        const SizedBox(height: 24),

        // Activities
        const Text('Activities', style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        ...[
          'Just finished a task App Wireframe',
          'Just finished a task Secondary Conduct Research'
        ].map(
              (activity) => ListTile(
            dense: true,
            leading: const CircleAvatar(radius: 12, backgroundImage: AssetImage('assets/avatar.png')),
            title: Text(activity, style: const TextStyle(fontSize: 13)),
            subtitle: const Text('3 minutes ago', style: TextStyle(fontSize: 11, color: Colors.grey)),
          ),
        ),
      ],
    );
  }
}
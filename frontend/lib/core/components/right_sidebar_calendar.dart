import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_datepicker/datepicker.dart';
import 'ui_constants.dart';
import '../theme/app_colors.dart';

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
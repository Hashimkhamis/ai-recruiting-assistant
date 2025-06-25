import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_datepicker/datepicker.dart';
import '../../models/project.dart';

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
    return Container(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Mini Calendar
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SfDateRangePicker(
                headerHeight: 40,
                headerStyle: const DateRangePickerHeaderStyle(
                  backgroundColor: Colors.transparent,
                  textAlign: TextAlign.center,
                  textStyle: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
                monthViewSettings: DateRangePickerMonthViewSettings(
                  dayFormat: 'EEE',
                  viewHeaderStyle: DateRangePickerViewHeaderStyle(
                    backgroundColor: Colors.grey.shade50,
                    textStyle: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: Colors.grey.shade700,
                    ),
                  ),
                ),
                selectionMode: DateRangePickerSelectionMode.single,
                selectionColor: Colors.blue,
                todayHighlightColor: Colors.blue,
                view: DateRangePickerView.month,
                showNavigationArrow: true,
              ),
            ),
          ),

          const SizedBox(height: 24),

          // My Calendars Section
          _SectionHeader(
            title: 'My Calendars',
            onAddPressed: () {},
          ),
          const SizedBox(height: 12),

          // Project Calendars
          ...projects.map((project) {
            final id = project.id!;
            final isSelected = selectedProjectIds.contains(id);

            return _CalendarItem(
              title: project.title,
              color: project.color,
              isSelected: isSelected,
              onToggle: () {
                final newSet = Set<int>.from(selectedProjectIds);
                if (isSelected) {
                  newSet.remove(id);
                } else {
                  newSet.add(id);
                }
                onProjectFilterChanged(newSet);
              },
            );
          }).toList(),

          // Google Calendar Toggle
          if (showGoogle)
            _CalendarItem(
              title: 'Google Calendar',
              color: const Color(0xFF4285F4),
              isSelected: showGoogle,
              onToggle: () => onShowGoogleChanged(!showGoogle),
              icon: Icons.cloud,
            ),

          const SizedBox(height: 24),

          // Categories Section
          _SectionHeader(title: 'Categories'),
          const SizedBox(height: 12),

          // Status Categories
          _CategorySection(
            items: allStatuses.map((status) => _CategoryItem(
              label: _formatStatusLabel(status),
              color: _getStatusColor(status),
              isSelected: selectedStatuses.contains(status),
              onToggle: () {
                final newSet = Set<String>.from(selectedStatuses);
                if (selectedStatuses.contains(status)) {
                  newSet.remove(status);
                } else {
                  newSet.add(status);
                }
                onStatusFilterChanged(newSet);
              },
            )).toList(),
          ),

          const SizedBox(height: 16),

          // Priority Categories
          _CategorySection(
            items: allPriorities.map((priority) => _CategoryItem(
              label: _formatPriorityLabel(priority),
              color: _getPriorityColor(priority),
              isSelected: selectedPriorities.contains(priority),
              onToggle: () {
                final newSet = Set<String>.from(selectedPriorities);
                if (selectedPriorities.contains(priority)) {
                  newSet.remove(priority);
                } else {
                  newSet.add(priority);
                }
                onPriorityFilterChanged(newSet);
              },
            )).toList(),
          ),
        ],
      ),
    );
  }

  String _formatStatusLabel(String status) {
    switch (status) {
      case 'TODO':
        return 'To Do';
      case 'IN_PROGRESS':
        return 'In Progress';
      case 'DONE':
        return 'Done';
      case 'REVIEW':
        return 'Review';
      default:
        return status;
    }
  }

  String _formatPriorityLabel(String priority) {
    switch (priority) {
      case 'DRINGEND':
        return 'Dringend';
      case 'WICHTIG':
        return 'Wichtig';
      case 'NICHT_DRINGEND':
        return 'Nicht dringend';
      case 'UNWICHTIG':
        return 'Unwichtig';
      default:
        return priority;
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'TODO':
        return Colors.orange;
      case 'IN_PROGRESS':
        return Colors.blue;
      case 'DONE':
        return Colors.green;
      case 'REVIEW':
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }

  Color _getPriorityColor(String priority) {
    switch (priority) {
      case 'DRINGEND':
        return Colors.red;
      case 'WICHTIG':
        return Colors.orange;
      case 'NICHT_DRINGEND':
        return Colors.blue;
      case 'UNWICHTIG':
        return Colors.grey;
      default:
        return Colors.grey;
    }
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final VoidCallback? onAddPressed;

  const _SectionHeader({
    required this.title,
    this.onAddPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        if (onAddPressed != null)
          IconButton(
            icon: const Icon(Icons.add, size: 20),
            onPressed: onAddPressed,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            color: Colors.grey.shade600,
          ),
      ],
    );
  }
}

class _CalendarItem extends StatelessWidget {
  final String title;
  final Color color;
  final bool isSelected;
  final VoidCallback onToggle;
  final IconData? icon;

  const _CalendarItem({
    required this.title,
    required this.color,
    required this.isSelected,
    required this.onToggle,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onToggle,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        child: Row(
          children: [
            Checkbox(
              value: isSelected,
              onChanged: (_) => onToggle(),
              activeColor: color,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(4),
              ),
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            const SizedBox(width: 8),
            if (icon != null) ...[
              Icon(icon, size: 16, color: color),
              const SizedBox(width: 8),
            ] else ...[
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 12),
            ],
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 14,
                  color: isSelected ? Colors.black87 : Colors.grey.shade600,
                  fontWeight: isSelected ? FontWeight.w500 : FontWeight.normal,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategorySection extends StatelessWidget {
  final List<_CategoryItem> items;

  const _CategorySection({required this.items});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: items.map((item) => _CategoryChip(
        label: item.label,
        color: item.color,
        isSelected: item.isSelected,
        onToggle: item.onToggle,
      )).toList(),
    );
  }
}

class _CategoryItem {
  final String label;
  final Color color;
  final bool isSelected;
  final VoidCallback onToggle;

  _CategoryItem({
    required this.label,
    required this.color,
    required this.isSelected,
    required this.onToggle,
  });
}

class _CategoryChip extends StatelessWidget {
  final String label;
  final Color color;
  final bool isSelected;
  final VoidCallback onToggle;

  const _CategoryChip({
    required this.label,
    required this.color,
    required this.isSelected,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onToggle,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? color.withOpacity(0.2) : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? color : Colors.grey.shade300,
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: isSelected ? color : Colors.grey.shade700,
                fontWeight: isSelected ? FontWeight.w500 : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
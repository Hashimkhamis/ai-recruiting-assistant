import 'package:flutter/material.dart';

class Last7DaysTracker extends StatelessWidget {
  final List<DateTime> completionDates;

  const Last7DaysTracker({
    super.key,
    required this.completionDates,
  });

  @override
  Widget build(BuildContext context) {
    final completedDays =
        completionDates.map((d) => DateUtils.dateOnly(d)).toSet();

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: List.generate(7, (index) {
        // Iterating from 6 days ago (left) to today (right)
        final day = DateTime.now().subtract(Duration(days: 6 - index));
        final isCompleted = completedDays.contains(DateUtils.dateOnly(day));

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2.5),
          child: Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isCompleted ? Colors.grey.shade600 : Colors.grey.shade300,
            ),
          ),
        );
      }),
    );
  }
} 
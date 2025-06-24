import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class StandardPlusButton extends StatelessWidget {
  final VoidCallback onPressed;
  final String tooltip;
  final double size;
  final bool isLoading;

  const StandardPlusButton({
    super.key,
    required this.onPressed,
    required this.tooltip,
    this.size = 56.0,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.primary, AppColors.primary.withOpacity(0.8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
            spreadRadius: 0,
          ),
          BoxShadow(
            color: AppColors.primary.withOpacity(0.1),
            blurRadius: 6,
            offset: const Offset(0, 2),
            spreadRadius: 0,
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: isLoading ? null : onPressed,
          borderRadius: BorderRadius.circular(16),
          child: SizedBox(
            width: size,
            height: size,
            child: isLoading
                ? Center(
                    child: SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    ),
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.add, color: Colors.white, size: 18),
                      const SizedBox(width: 4),
                      Text(
                        'Neu',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

// Smaller variant for inline use
class StandardPlusButtonSmall extends StatelessWidget {
  final VoidCallback onPressed;
  final String tooltip;
  final bool isLoading;

  const StandardPlusButtonSmall({
    super.key,
    required this.onPressed,
    required this.tooltip,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return StandardPlusButton(
      onPressed: onPressed,
      tooltip: tooltip,
      size: 40.0,
      isLoading: isLoading,
    );
  }
}

// Simple purple plus icon without background - for header usage
class StandardPlusIcon extends StatelessWidget {
  final VoidCallback onPressed;
  final String tooltip;
  final double size;

  const StandardPlusIcon({
    super.key,
    required this.onPressed,
    required this.tooltip,
    this.size = 24.0,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      tooltip: tooltip,
      icon: Icon(
        Icons.add,
        color: AppColors.primary,
        size: size,
      ),
      splashRadius: size,
      constraints: BoxConstraints(),
      padding: EdgeInsets.all(8),
    );
  }
}

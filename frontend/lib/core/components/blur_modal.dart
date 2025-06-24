import 'dart:ui';
import 'package:flutter/material.dart';

class BlurModal extends StatelessWidget {
  final Widget child;
  final String? title;
  final bool dismissible;
  final EdgeInsets? padding;
  final double? width;
  final double? height;
  final IconData? headerIcon;

  const BlurModal({
    super.key,
    required this.child,
    this.title,
    this.dismissible = true,
    this.padding,
    this.width,
    this.height,
    this.headerIcon,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Stack(
        children: [
          // Enhanced blurred background
          Positioned.fill(
            child: GestureDetector(
              onTap: dismissible ? () => Navigator.of(context).pop() : null,
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.4),
                    gradient: RadialGradient(
                      center: Alignment.center,
                      radius: 1.0,
                      colors: [
                        Colors.black.withOpacity(0.3),
                        Colors.black.withOpacity(0.5),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          
          // Modal content
          Center(
            child: Container(
              width: width ?? MediaQuery.of(context).size.width * 0.85,
              height: height,
              constraints: BoxConstraints(
                maxWidth: 800,
                maxHeight: MediaQuery.of(context).size.height * 0.9,
              ),
              margin: EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(28),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.3),
                    blurRadius: 40,
                    spreadRadius: 0,
                    offset: Offset(0, 20),
                  ),
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 20,
                    spreadRadius: 0,
                    offset: Offset(0, 10),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Header
                    if (title != null)
                      Container(
                        padding: EdgeInsets.all(28),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.deepPurple.shade600,
                              Colors.purple.shade500,
                              Colors.indigo.shade600,
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                        ),
                        child: Row(
                          children: [
                            if (headerIcon != null) ...[
                              Container(
                                padding: EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: Colors.white.withOpacity(0.3),
                                    width: 1,
                                  ),
                                ),
                                child: Icon(
                                  headerIcon!,
                                  color: Colors.white,
                                  size: 22,
                                ),
                              ),
                              SizedBox(width: 16),
                            ],
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    title!,
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 22,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: -0.5,
                                    ),
                                  ),
                                  SizedBox(height: 4),
                                  Text(
                                    'Manage your tasks and projects efficiently',
                                    style: TextStyle(
                                      color: Colors.white.withOpacity(0.85),
                                      fontSize: 14,
                                      fontWeight: FontWeight.w400,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (dismissible)
                              Container(
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: Colors.white.withOpacity(0.2),
                                    width: 1,
                                  ),
                                ),
                                child: IconButton(
                                  onPressed: () => Navigator.of(context).pop(),
                                  icon: Icon(
                                    Icons.close_rounded,
                                    color: Colors.white,
                                    size: 20,
                                  ),
                                  splashRadius: 20,
                                ),
                              ),
                          ],
                        ),
                      ),
                    
                    // Content
                    Flexible(
                      child: Container(
                        width: double.infinity,
                        padding: padding ?? EdgeInsets.all(28),
                        child: child,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Helper function to show blur modal with enhanced animations
Future<T?> showBlurModal<T>({
  required BuildContext context,
  required Widget child,
  String? title,
  bool dismissible = true,
  EdgeInsets? padding,
  double? width,
  double? height,
  IconData? headerIcon,
}) {
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: dismissible,
    barrierLabel: 'Blur Modal',
    barrierColor: Colors.transparent,
    transitionDuration: Duration(milliseconds: 400),
    useRootNavigator: false, // This ensures proper stacking of dialogs
    pageBuilder: (context, animation, secondaryAnimation) {
      return BlurModal(
        title: title,
        dismissible: dismissible,
        padding: padding,
        width: width,
        height: height,
        headerIcon: headerIcon,
        child: child,
      );
    },
    transitionBuilder: (context, animation, secondaryAnimation, child) {
      // Enhanced animation with multiple effects
      final fadeAnimation = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutQuart,
      );
      
      final scaleAnimation = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutBack,
      ).drive(Tween(begin: 0.8, end: 1.0));
      
      final slideAnimation = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutQuart,
      ).drive(Tween(
        begin: Offset(0, 0.1),
        end: Offset.zero,
      ));

      return FadeTransition(
        opacity: fadeAnimation,
        child: SlideTransition(
          position: slideAnimation,
          child: ScaleTransition(
            scale: scaleAnimation,
            child: child,
          ),
        ),
      );
    },
  );
} 
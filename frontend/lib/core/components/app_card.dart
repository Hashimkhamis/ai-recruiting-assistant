import 'package:flutter/material.dart';
import 'ui_constants.dart';

class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;

  const AppCard({
    super.key,
    required this.child,
    this.padding,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final card = Container(
      padding: padding ?? EdgeInsets.all(UIConstants.defaultPadding),
      decoration: BoxDecoration(
        color: UIConstants.backgroundCard,
        borderRadius: BorderRadius.circular(UIConstants.borderRadius),
        boxShadow: UIConstants.boxShadow,
      ),
      child: child,
    );

    return onTap != null ? GestureDetector(onTap: onTap, child: card) : card;
  }
}
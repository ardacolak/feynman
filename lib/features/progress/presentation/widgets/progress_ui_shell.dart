import 'package:flutter/material.dart';

const Color progressPageBackgroundColor = Color(0xFFFFFCF7);
const Color progressSurfaceCardColor = Colors.white;
const Color progressSurfaceCardBorderColor = Color(0xFFF0F2E8);
const Color progressSurfaceCardShadowColor = Color(0x0F000000);
const Color progressTextPrimaryColor = Color(0xFF1F2937);
const Color progressTextSecondaryColor = Color(0xFF6B7280);
const double progressSurfaceCardRadius = 20;

class ProgressSurfaceCard extends StatelessWidget {
  const ProgressSurfaceCard({
    super.key,
    required this.child,
    required this.padding,
    this.backgroundColor = progressSurfaceCardColor,
    this.borderColor = progressSurfaceCardBorderColor,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color backgroundColor;
  final Color borderColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(progressSurfaceCardRadius),
        border: Border.all(color: borderColor),
        boxShadow: const [
          BoxShadow(
            color: progressSurfaceCardShadowColor,
            blurRadius: 24,
            offset: Offset(0, 8),
          ),
        ],
      ),
      padding: padding,
      child: child,
    );
  }
}

class ProgressSparkle extends StatelessWidget {
  const ProgressSparkle({
    super.key,
    required this.size,
    required this.color,
  });

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Icon(
      Icons.auto_awesome_rounded,
      size: size,
      color: color,
    );
  }
}

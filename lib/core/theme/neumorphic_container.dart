import 'package:flutter/material.dart';
import 'app_colors.dart';

class NeumorphicContainer extends StatelessWidget {
  final Widget? child;
  final double? width;
  final double? height;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final Color? color;
  final double borderRadius;
  final BoxShape shape;
  final bool isPressed;
  final VoidCallback?
  onTap; // Keep onTap as it was not explicitly removed from the original code, only from the provided snippet's Container usage.

  const NeumorphicContainer({
    super.key,
    this.width,
    this.height,
    required this.child, // Keep required as it was in the original code
    this.padding,
    this.margin,
    this.color,
    this.borderRadius = 12, // Changed from 20.0 to 12
    this.shape = BoxShape.rectangle, // Added shape parameter
    this.isPressed = false,
    this.onTap, // Keep onTap
  });

  @override
  Widget build(BuildContext context) {
    final baseColor = color ?? AppColors.cardSurface;

    return GestureDetector(
      // Keep GestureDetector as it was in the original code
      onTap: onTap,
      child: AnimatedContainer(
        // Keep AnimatedContainer as it was in the original code
        duration: const Duration(milliseconds: 150),
        width: width,
        height: height,
        padding: padding,
        margin: margin,
        decoration: BoxDecoration(
          color: baseColor,
          shape: shape, // Added shape
          borderRadius: shape == BoxShape.circle
              ? null
              : BorderRadius.circular(
                  borderRadius,
                ), // Modified borderRadius usage
          gradient: isPressed
              ? LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppColors.shadowDark.withValues(alpha: 0.5),
                    AppColors.shadowLight.withValues(alpha: 0.5),
                  ],
                  stops: const [0.1, 0.9],
                )
              : null, // Modified gradient
          boxShadow: isPressed
              ? []
              : [
                  BoxShadow(
                    color: AppColors.shadowLight,
                    offset: const Offset(-4, -4),
                    blurRadius: 10,
                    spreadRadius: 1,
                  ),
                  BoxShadow(
                    color: AppColors.shadowDark,
                    offset: const Offset(4, 4),
                    blurRadius: 10,
                    spreadRadius: 1,
                  ),
                ], // Modified boxShadow
        ),
        child: child,
      ),
    );
  }
}

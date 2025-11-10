import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class StyledContainer extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final bool useGradient;
  final double? width;
  final double? height;
  final VoidCallback? onTap;

  const StyledContainer({
    Key? key,
    required this.child,
    this.padding,
    this.useGradient = false,
    this.width,
    this.height,
    this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final container = Container(
      width: width,
      height: height,
      padding: padding ?? const EdgeInsets.all(16),
      decoration: useGradient 
          ? AppTheme.gradientDecoration
          : AppTheme.cardDecoration,
      child: child,
    );

    if (onTap != null) {
      return Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: container,
        ),
      );
    }

    return container;
  }
}
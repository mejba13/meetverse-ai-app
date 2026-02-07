import 'dart:ui';
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

class AppCard extends StatefulWidget {
  final Widget child;
  final EdgeInsets? padding;
  final VoidCallback? onTap;
  final bool glassmorphism;
  final Color? borderColor;

  const AppCard({
    super.key,
    required this.child,
    this.padding,
    this.onTap,
    this.glassmorphism = false,
    this.borderColor,
  });

  @override
  State<AppCard> createState() => _AppCardState();
}

class _AppCardState extends State<AppCard> {
  double _scale = 1.0;

  void _onTapDown(TapDownDetails _) {
    if (widget.onTap != null) setState(() => _scale = 0.97);
  }

  void _onTapUp(TapUpDetails _) {
    if (widget.onTap != null) setState(() => _scale = 1.0);
  }

  void _onTapCancel() {
    if (widget.onTap != null) setState(() => _scale = 1.0);
  }

  @override
  Widget build(BuildContext context) {
    final card = Container(
      padding: widget.padding ?? AppSpacing.cardPadding,
      decoration: BoxDecoration(
        color: widget.glassmorphism ? AppColors.glass : AppColors.carbon,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: widget.borderColor ?? (widget.glassmorphism ? AppColors.glassBorder : AppColors.border)),
      ),
      child: widget.glassmorphism
          ? ClipRRect(
              borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                child: widget.child,
              ),
            )
          : widget.child,
    );

    if (widget.onTap != null) {
      return GestureDetector(
        onTap: widget.onTap,
        onTapDown: _onTapDown,
        onTapUp: _onTapUp,
        onTapCancel: _onTapCancel,
        child: AnimatedScale(
          scale: _scale,
          duration: const Duration(milliseconds: 100),
          curve: Curves.easeOut,
          child: card,
        ),
      );
    }
    return card;
  }
}

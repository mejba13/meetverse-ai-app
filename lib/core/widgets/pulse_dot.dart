import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../theme/app_colors.dart';

class PulseDot extends StatelessWidget {
  final double size;
  final Color color;

  const PulseDot({
    super.key,
    this.size = 8,
    this.color = AppColors.success,
  });

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.of(context).disableAnimations;

    final dot = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.4),
            blurRadius: size,
            spreadRadius: size * 0.25,
          ),
        ],
      ),
    );

    if (reduceMotion) return dot;

    return dot
        .animate(onPlay: (c) => c.repeat(reverse: true))
        .scaleXY(
          begin: 1.0,
          end: 1.3,
          duration: const Duration(milliseconds: 1000),
          curve: Curves.easeInOut,
        )
        .fadeIn(begin: 0.7, duration: const Duration(milliseconds: 1000));
  }
}

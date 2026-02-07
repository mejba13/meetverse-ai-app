import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../theme/app_colors.dart';

class AnimatedLogo extends StatelessWidget {
  final double size;

  const AnimatedLogo({super.key, this.size = 80});

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.of(context).disableAnimations;

    final logo = CustomPaint(
      size: Size(size, size),
      painter: _LogoPainter(),
    );

    if (reduceMotion) return SizedBox(width: size, height: size, child: logo);

    return SizedBox(
      width: size,
      height: size,
      child: logo
          .animate(onPlay: (c) => c.repeat(reverse: true))
          .rotate(
            begin: -0.01,
            end: 0.01,
            duration: const Duration(milliseconds: 3000),
            curve: Curves.easeInOut,
          ),
    );
  }
}

class _LogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width * 0.3;
    final offset = size.width * 0.12;

    // Lime circle (left)
    final limePaint = Paint()
      ..color = AppColors.lime.withValues(alpha: 0.85)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center - Offset(offset, 0), radius, limePaint);

    // Purple circle (right)
    final purplePaint = Paint()
      ..color = AppColors.purple.withValues(alpha: 0.85)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center + Offset(offset, 0), radius, purplePaint);

    // Overlap blend — draw with screen-like blending
    final overlapPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.3)
      ..style = PaintingStyle.fill
      ..blendMode = BlendMode.screen;

    // Approximate overlap area with a smaller circle at center
    final overlapRadius = radius * 0.55;
    canvas.drawCircle(center, overlapRadius, overlapPaint);

    // Center dot
    final dotPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, size.width * 0.06, dotPaint);

    // Subtle ring around logo
    final ringPaint = Paint()
      ..color = AppColors.lime.withValues(alpha: 0.15)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawCircle(center, size.width * 0.46, ringPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';

class LiveCaptionsOverlay extends StatelessWidget {
  final String speaker;
  final String text;
  final bool isVisible;

  const LiveCaptionsOverlay({
    super.key,
    required this.speaker,
    required this.text,
    this.isVisible = true,
  });

  @override
  Widget build(BuildContext context) {
    if (!isVisible || text.isEmpty) return const SizedBox.shrink();
    final reduceMotion = MediaQuery.of(context).disableAnimations;

    Widget overlay = Positioned(
      bottom: 100,
      left: 16,
      right: 16,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.ink.withValues(alpha: 0.85),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.lime.withValues(alpha: 0.3)),
          boxShadow: [
            BoxShadow(
              color: AppColors.lime.withValues(alpha: 0.1),
              blurRadius: 16,
              spreadRadius: 2,
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildSpeakerName(reduceMotion),
            const SizedBox(height: 4),
            Text(text, style: AppTypography.mono.copyWith(fontSize: 14)),
          ],
        ),
      ),
    );

    if (!reduceMotion) {
      overlay = overlay.animate().fadeIn(duration: 300.ms).slideY(begin: 0.1, end: 0, duration: 300.ms);
    }

    return overlay;
  }

  Widget _buildSpeakerName(bool reduceMotion) {
    final name = Text(speaker, style: AppTypography.labelSmall.copyWith(color: AppColors.lime));
    if (reduceMotion) return name;
    return name.animate().shimmer(duration: 1500.ms, color: AppColors.lime.withValues(alpha: 0.3));
  }
}

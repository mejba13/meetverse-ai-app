import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_card.dart';

class StatsCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const StatsCard({super.key, required this.label, required this.value, required this.icon});

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    final numericValue = int.tryParse(value);

    return AppCard(
      glassmorphism: true,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildIcon(reduceMotion),
          const SizedBox(height: 12),
          numericValue != null
              ? TweenAnimationBuilder<int>(
                  tween: IntTween(begin: 0, end: numericValue),
                  duration: const Duration(milliseconds: 800),
                  curve: Curves.easeOut,
                  builder: (context, val, _) => Text(
                    '$val',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(color: AppColors.textPrimary),
                  ),
                )
              : Text(value, style: Theme.of(context).textTheme.headlineMedium?.copyWith(color: AppColors.textPrimary)),
          const SizedBox(height: 2),
          reduceMotion
              ? Text(label, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.textSecondary))
              : Text(label, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.textSecondary))
                  .animate()
                  .fadeIn(duration: 300.ms, delay: 200.ms),
        ],
      ),
    );
  }

  Widget _buildIcon(bool reduceMotion) {
    final iconWidget = Icon(icon, color: AppColors.lime, size: 24);
    if (reduceMotion) return iconWidget;
    return iconWidget
        .animate()
        .fadeIn(duration: 300.ms)
        .then()
        .shimmer(duration: 1500.ms, color: AppColors.lime.withValues(alpha: 0.3));
  }
}

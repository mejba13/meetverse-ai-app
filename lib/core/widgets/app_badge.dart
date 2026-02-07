import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

enum BadgeVariant { lime, purple, success, warning, error, neutral }

class AppBadge extends StatelessWidget {
  final String label;
  final BadgeVariant variant;
  final IconData? icon;

  const AppBadge({super.key, required this.label, this.variant = BadgeVariant.neutral, this.icon});

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = switch (variant) {
      BadgeVariant.lime => (AppColors.lime.withValues(alpha: 0.15), AppColors.lime),
      BadgeVariant.purple => (AppColors.purple.withValues(alpha: 0.15), AppColors.purple),
      BadgeVariant.success => (AppColors.success.withValues(alpha: 0.15), AppColors.success),
      BadgeVariant.warning => (AppColors.warning.withValues(alpha: 0.15), AppColors.warning),
      BadgeVariant.error => (AppColors.error.withValues(alpha: 0.15), AppColors.error),
      BadgeVariant.neutral => (AppColors.graphite, AppColors.textSecondary),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(6)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: fg),
            const SizedBox(width: 4),
          ],
          Text(label, style: AppTypography.labelSmall.copyWith(color: fg, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

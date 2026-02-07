import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import 'app_button.dart';

class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  const EmptyState({super.key, required this.icon, required this.title, this.subtitle, this.actionLabel, this.onAction});

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.of(context).disableAnimations;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _animateIf(
              !reduceMotion,
              child: Container(
                width: 80,
                height: 80,
                decoration: const BoxDecoration(color: AppColors.carbon, shape: BoxShape.circle),
                child: Icon(icon, size: 40, color: AppColors.textTertiary),
              ),
              builder: (child) => child
                  .animate()
                  .scaleXY(begin: 0.5, end: 1.0, duration: 400.ms, curve: Curves.easeOutBack)
                  .fadeIn(duration: 300.ms)
                  .then()
                  .animate(onPlay: (c) => c.repeat(reverse: true))
                  .scaleXY(begin: 1.0, end: 1.04, duration: 2000.ms, curve: Curves.easeInOut),
            ),
            AppSpacing.sectionGap,
            _animateIf(
              !reduceMotion,
              child: Text(title, style: Theme.of(context).textTheme.headlineSmall, textAlign: TextAlign.center),
              builder: (child) => child.animate().fadeIn(duration: 300.ms, delay: 200.ms).slideY(begin: 0.1, end: 0, duration: 300.ms, delay: 200.ms),
            ),
            if (subtitle != null) ...[
              AppSpacing.smallGap,
              _animateIf(
                !reduceMotion,
                child: Text(subtitle!, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary), textAlign: TextAlign.center),
                builder: (child) => child.animate().fadeIn(duration: 300.ms, delay: 350.ms),
              ),
            ],
            if (actionLabel != null && onAction != null) ...[
              AppSpacing.sectionGap,
              _animateIf(
                !reduceMotion,
                child: AppButton(label: actionLabel!, onPressed: onAction, width: 200),
                builder: (child) => child.animate().fadeIn(duration: 300.ms, delay: 500.ms).slideY(begin: 0.1, end: 0, duration: 300.ms, delay: 500.ms),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _animateIf(bool shouldAnimate, {required Widget child, required Widget Function(Widget) builder}) {
    return shouldAnimate ? builder(child) : child;
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import 'app_button.dart';

class ErrorState extends StatelessWidget {
  final String message;
  final VoidCallback? onRetry;

  const ErrorState({super.key, required this.message, this.onRetry});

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
                decoration: BoxDecoration(color: AppColors.error.withValues(alpha: 0.1), shape: BoxShape.circle),
                child: const Icon(Icons.error_outline, size: 40, color: AppColors.error),
              ),
              builder: (child) => child
                  .animate()
                  .scaleXY(begin: 0.5, end: 1.0, duration: 400.ms, curve: Curves.easeOutBack)
                  .fadeIn(duration: 300.ms)
                  .then()
                  .shakeX(hz: 3, amount: 4, duration: 400.ms),
            ),
            AppSpacing.sectionGap,
            _animateIf(
              !reduceMotion,
              child: Text('Something went wrong', style: Theme.of(context).textTheme.headlineSmall, textAlign: TextAlign.center),
              builder: (child) => child.animate().fadeIn(duration: 300.ms, delay: 200.ms).slideY(begin: 0.1, end: 0, duration: 300.ms, delay: 200.ms),
            ),
            AppSpacing.smallGap,
            _animateIf(
              !reduceMotion,
              child: Text(message, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary), textAlign: TextAlign.center),
              builder: (child) => child.animate().fadeIn(duration: 300.ms, delay: 350.ms),
            ),
            if (onRetry != null) ...[
              AppSpacing.sectionGap,
              _animateIf(
                !reduceMotion,
                child: AppButton(label: 'Try Again', onPressed: onRetry, variant: AppButtonVariant.secondary, width: 200),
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

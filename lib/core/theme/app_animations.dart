import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

abstract final class AppAnimations {
  // Duration presets
  static const fast = Duration(milliseconds: 200);
  static const normal = Duration(milliseconds: 300);
  static const slow = Duration(milliseconds: 500);

  // Stagger delay per list item
  static const staggerDelay = Duration(milliseconds: 50);

  // Shared entrance effects
  static List<Effect> fadeSlideUp({Duration? delay}) => [
        FadeEffect(duration: normal, delay: delay ?? Duration.zero, curve: Curves.easeOut),
        SlideEffect(
          duration: normal,
          delay: delay ?? Duration.zero,
          begin: const Offset(0, 0.05),
          end: Offset.zero,
          curve: Curves.easeOut,
        ),
      ];

  static List<Effect> fadeSlideRight({Duration? delay}) => [
        FadeEffect(duration: normal, delay: delay ?? Duration.zero, curve: Curves.easeOut),
        SlideEffect(
          duration: normal,
          delay: delay ?? Duration.zero,
          begin: const Offset(0.05, 0),
          end: Offset.zero,
          curve: Curves.easeOut,
        ),
      ];

  static List<Effect> fadeSlideLeft({Duration? delay}) => [
        FadeEffect(duration: normal, delay: delay ?? Duration.zero, curve: Curves.easeOut),
        SlideEffect(
          duration: normal,
          delay: delay ?? Duration.zero,
          begin: const Offset(-0.05, 0),
          end: Offset.zero,
          curve: Curves.easeOut,
        ),
      ];

  static List<Effect> scaleIn({Duration? delay}) => [
        FadeEffect(duration: normal, delay: delay ?? Duration.zero, curve: Curves.easeOut),
        ScaleEffect(
          duration: normal,
          delay: delay ?? Duration.zero,
          begin: const Offset(0.85, 0.85),
          end: const Offset(1, 1),
          curve: Curves.easeOutBack,
        ),
      ];

  /// Stagger delay for list item at [index]
  static Duration stagger(int index) => staggerDelay * index;
}

/// Extension for easy staggered animations on any widget
extension AnimateStagger on Widget {
  Widget staggeredFadeSlide(int index) {
    return animate().fadeIn(
      duration: AppAnimations.normal,
      delay: AppAnimations.stagger(index),
      curve: Curves.easeOut,
    ).slideY(
      begin: 0.05,
      end: 0,
      duration: AppAnimations.normal,
      delay: AppAnimations.stagger(index),
      curve: Curves.easeOut,
    );
  }

  Widget staggeredFadeSlideX(int index) {
    return animate().fadeIn(
      duration: AppAnimations.normal,
      delay: AppAnimations.stagger(index),
      curve: Curves.easeOut,
    ).slideX(
      begin: 0.05,
      end: 0,
      duration: AppAnimations.normal,
      delay: AppAnimations.stagger(index),
      curve: Curves.easeOut,
    );
  }
}

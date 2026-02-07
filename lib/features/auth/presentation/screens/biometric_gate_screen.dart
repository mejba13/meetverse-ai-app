import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth/local_auth.dart';
import '../../../../core/theme/app_colors.dart';
import '../providers/biometric_provider.dart';

class BiometricGateScreen extends ConsumerStatefulWidget {
  const BiometricGateScreen({super.key});

  @override
  ConsumerState<BiometricGateScreen> createState() => _BiometricGateScreenState();
}

class _BiometricGateScreenState extends ConsumerState<BiometricGateScreen> {
  bool _isAuthenticating = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _authenticate());
  }

  Future<void> _authenticate() async {
    if (_isAuthenticating) return;
    setState(() {
      _isAuthenticating = true;
      _error = null;
    });

    try {
      final localAuth = ref.read(localAuthProvider);
      final didAuth = await localAuth.authenticate(
        localizedReason: 'Authenticate to access MeetVerse AI',
        options: const AuthenticationOptions(
          stickyAuth: true,
          biometricOnly: false,
        ),
      );

      if (didAuth && mounted) {
        ref.read(biometricPassedProvider.notifier).state = true;
      } else if (mounted) {
        setState(() => _error = 'Authentication failed. Try again.');
      }
    } catch (e) {
      if (mounted) {
        setState(() => _error = 'Biometric authentication unavailable.');
      }
    } finally {
      if (mounted) setState(() => _isAuthenticating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.of(context).disableAnimations;

    return Scaffold(
      backgroundColor: AppColors.ink,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Fingerprint container with breathing pulse
              _buildFingerprint(reduceMotion),
              const SizedBox(height: 24),
              _maybeAnimate(
                reduceMotion,
                child: Text(
                  'MeetVerse AI',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                delay: 300.ms,
              ),
              const SizedBox(height: 8),
              _maybeAnimate(
                reduceMotion,
                child: Text(
                  'Verify your identity to continue',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                ),
                delay: 400.ms,
              ),
              if (_error != null) ...[
                const SizedBox(height: 16),
                Text(
                  _error!,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.error,
                      ),
                  textAlign: TextAlign.center,
                ),
              ],
              const SizedBox(height: 32),
              if (!_isAuthenticating)
                _maybeAnimate(
                  reduceMotion,
                  child: FilledButton.icon(
                    onPressed: _authenticate,
                    icon: const Icon(Icons.fingerprint),
                    label: const Text('Authenticate'),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.lime,
                      foregroundColor: AppColors.ink,
                      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                    ),
                  ),
                  delay: 500.ms,
                )
              else
                const CircularProgressIndicator(color: AppColors.lime),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFingerprint(bool reduceMotion) {
    final container = Container(
      width: 80,
      height: 80,
      decoration: BoxDecoration(
        color: AppColors.lime.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.lime.withValues(alpha: 0.15),
            blurRadius: 24,
            spreadRadius: 4,
          ),
        ],
      ),
      child: const Icon(Icons.fingerprint, size: 48, color: AppColors.lime),
    );

    if (reduceMotion) return container;

    return container
        .animate(onPlay: (c) => c.repeat(reverse: true))
        .scaleXY(begin: 1.0, end: 1.08, duration: 2000.ms, curve: Curves.easeInOut);
  }

  Widget _maybeAnimate(bool reduceMotion, {required Widget child, Duration? delay}) {
    if (reduceMotion) return child;
    return child.animate().fadeIn(duration: 300.ms, delay: delay ?? Duration.zero).slideY(begin: 0.05, end: 0, duration: 300.ms, delay: delay ?? Duration.zero);
  }
}

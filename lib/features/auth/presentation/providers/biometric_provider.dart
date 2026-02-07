import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth/local_auth.dart';
import '../../../../core/providers/core_providers.dart';

final localAuthProvider = Provider<LocalAuthentication>((ref) {
  return LocalAuthentication();
});

/// Whether biometric is enabled in user settings and device supports it.
final biometricEnabledProvider = FutureProvider<bool>((ref) async {
  final storage = ref.watch(secureStorageProvider);
  final enabled = await storage.getBiometricEnabled();
  if (!enabled) return false;

  final localAuth = ref.watch(localAuthProvider);
  final canCheck = await localAuth.canCheckBiometrics;
  final isDeviceSupported = await localAuth.isDeviceSupported();
  return canCheck || isDeviceSupported;
});

/// Tracks whether user has passed biometric auth this session.
final biometricPassedProvider = StateProvider<bool>((ref) => false);

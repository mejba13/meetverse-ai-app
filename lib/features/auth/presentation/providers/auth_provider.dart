import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../notifications/presentation/providers/push_notification_service.dart';
import '../../data/datasources/auth_remote_datasource.dart';
import '../../data/models/user_model.dart';
import '../../data/repositories/auth_repository_impl.dart';

final authRemoteDatasourceProvider = Provider<AuthRemoteDatasource>((ref) {
  return AuthRemoteDatasource(ref.watch(dioClientProvider));
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(
    remoteDatasource: ref.watch(authRemoteDatasourceProvider),
    storage: ref.watch(secureStorageProvider),
  );
});

final authStateProvider = AsyncNotifierProvider<AuthNotifier, UserModel?>(AuthNotifier.new);

class AuthNotifier extends AsyncNotifier<UserModel?> {
  @override
  FutureOr<UserModel?> build() async {
    try {
      final repo = ref.watch(authRepositoryProvider);
      final isLoggedIn = await repo.isLoggedIn();
      if (!isLoggedIn) return null;
      return await repo.getMe();
    } catch (_) {
      return null;
    }
  }

  Future<void> login({required String email, required String password}) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final user = await ref.read(authRepositoryProvider).login(email: email, password: password);
      // Register FCM token after successful login
      try {
        await ref.read(pushNotificationServiceProvider).registerFcmToken();
      } catch (_) {}
      return user;
    });
  }

  Future<void> register({required String name, required String email, required String password}) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final user = await ref.read(authRepositoryProvider).register(name: name, email: email, password: password);
      try {
        await ref.read(pushNotificationServiceProvider).registerFcmToken();
      } catch (_) {}
      return user;
    });
  }

  Future<void> googleSignIn({required String idToken}) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final user = await ref.read(authRepositoryProvider).googleSignIn(idToken: idToken);
      try {
        await ref.read(pushNotificationServiceProvider).registerFcmToken();
      } catch (_) {}
      return user;
    });
  }

  Future<void> logout() async {
    // Unregister FCM token before logout
    try {
      await ref.read(pushNotificationServiceProvider).unregisterToken();
    } catch (_) {}
    await ref.read(authRepositoryProvider).logout();
    state = const AsyncData(null);
  }

  Future<void> refreshUser() async {
    try {
      final user = await ref.read(authRepositoryProvider).getMe();
      state = AsyncData(user);
    } catch (_) {}
  }
}

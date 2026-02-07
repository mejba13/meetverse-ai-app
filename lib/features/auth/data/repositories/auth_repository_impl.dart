import '../../../../core/storage/secure_storage.dart';
import '../datasources/auth_remote_datasource.dart';
import '../models/user_model.dart';

class AuthRepository {
  final AuthRemoteDatasource _remoteDatasource;
  final SecureStorage _storage;

  AuthRepository({required AuthRemoteDatasource remoteDatasource, required SecureStorage storage})
      : _remoteDatasource = remoteDatasource, _storage = storage;

  Future<UserModel> login({required String email, required String password}) async {
    final response = await _remoteDatasource.login(email: email, password: password);
    await _storage.setTokens(accessToken: response.tokens.accessToken, refreshToken: response.tokens.refreshToken);
    await _storage.setUserId(response.user.id);
    return response.user;
  }

  Future<UserModel> register({required String name, required String email, required String password}) async {
    final response = await _remoteDatasource.register(name: name, email: email, password: password);
    await _storage.setTokens(accessToken: response.tokens.accessToken, refreshToken: response.tokens.refreshToken);
    await _storage.setUserId(response.user.id);
    return response.user;
  }

  Future<UserModel> googleSignIn({required String idToken}) async {
    final response = await _remoteDatasource.googleAuth(idToken: idToken);
    await _storage.setTokens(accessToken: response.tokens.accessToken, refreshToken: response.tokens.refreshToken);
    await _storage.setUserId(response.user.id);
    return response.user;
  }

  Future<void> logout() async {
    try { await _remoteDatasource.logout(); } catch (_) {}
    await _storage.clearAll();
  }

  Future<UserModel> getMe() => _remoteDatasource.getMe();

  Future<bool> isLoggedIn() => _storage.hasTokens();

  Future<void> forgotPassword({required String email}) =>
      _remoteDatasource.forgotPassword(email: email);
}

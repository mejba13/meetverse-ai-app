import '../../../../core/network/dio_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../models/user_model.dart';

class AuthRemoteDatasource {
  final DioClient _client;

  AuthRemoteDatasource(this._client);

  Future<AuthResponse> login({required String email, required String password}) async {
    return _client.post(
      ApiEndpoints.login,
      data: {'email': email, 'password': password},
      parser: (data) => AuthResponse.fromJson(_extractMap(data)),
    );
  }

  Future<AuthResponse> register({required String name, required String email, required String password}) async {
    return _client.post(
      ApiEndpoints.register,
      data: {'name': name, 'email': email, 'password': password},
      parser: (data) => AuthResponse.fromJson(_extractMap(data)),
    );
  }

  Future<AuthResponse> googleAuth({required String idToken}) async {
    return _client.post(
      ApiEndpoints.googleAuth,
      data: {'idToken': idToken},
      parser: (data) => AuthResponse.fromJson(_extractMap(data)),
    );
  }

  Future<void> logout() async {
    await _client.post(ApiEndpoints.logout, parser: (_) {});
  }

  Future<UserModel> getMe() async {
    return _client.get(
      ApiEndpoints.me,
      parser: (data) => UserModel.fromJson(_extractMap(data)),
    );
  }

  Future<void> forgotPassword({required String email}) async {
    await _client.post(ApiEndpoints.forgotPassword, data: {'email': email}, parser: (_) {});
  }

  /// Safely extract the 'data' field as Map, handling null and nested structures.
  static Map<String, dynamic> _extractMap(dynamic data) {
    if (data is Map<String, dynamic> && data.containsKey('data') && data['data'] is Map) {
      return Map<String, dynamic>.from(data['data'] as Map);
    }
    if (data is Map<String, dynamic>) return data;
    return <String, dynamic>{};
  }
}

import 'package:dio/dio.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../auth/data/models/user_model.dart';

class ProfileRemoteDatasource {
  final DioClient _client;
  ProfileRemoteDatasource(this._client);

  Future<UserModel> getProfile() async {
    return _client.get(
      ApiEndpoints.me,
      parser: (data) {
        final d = data is Map<String, dynamic> && data['data'] is Map
            ? Map<String, dynamic>.from(data['data'] as Map)
            : data is Map<String, dynamic> ? data : <String, dynamic>{};
        return UserModel.fromJson(d);
      },
    );
  }

  Future<UserModel> updateProfile({String? name, String? email}) async {
    return _client.patch(
      ApiEndpoints.updateProfile,
      data: {'name': ?name, 'email': ?email},
      parser: (data) {
        final d = data is Map<String, dynamic> && data['data'] is Map
            ? Map<String, dynamic>.from(data['data'] as Map)
            : data is Map<String, dynamic> ? data : <String, dynamic>{};
        return UserModel.fromJson(d);
      },
    );
  }

  Future<String> uploadAvatar(String filePath) async {
    final formData = FormData.fromMap({
      'avatar': await MultipartFile.fromFile(filePath),
    });
    final response = await _client.uploadFile(ApiEndpoints.uploadAvatar, formData: formData);
    return response.data['data']['avatarUrl'] as String;
  }

  Future<void> updatePreferences(Map<String, dynamic> prefs) async {
    await _client.patch(ApiEndpoints.updatePreferences, data: prefs, parser: (_) {});
  }

  Future<void> deleteAccount() async {
    await _client.delete(ApiEndpoints.deleteAccount, parser: (_) {});
  }
}

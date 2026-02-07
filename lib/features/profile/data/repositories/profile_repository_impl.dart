import '../datasources/profile_remote_datasource.dart';
import '../../../auth/data/models/user_model.dart';

class ProfileRepository {
  final ProfileRemoteDatasource _remote;
  ProfileRepository(this._remote);

  Future<UserModel> getProfile() => _remote.getProfile();
  Future<UserModel> updateProfile({String? name, String? email}) => _remote.updateProfile(name: name, email: email);
  Future<String> uploadAvatar(String filePath) => _remote.uploadAvatar(filePath);
  Future<void> updatePreferences(Map<String, dynamic> prefs) => _remote.updatePreferences(prefs);
  Future<void> deleteAccount() => _remote.deleteAccount();
}

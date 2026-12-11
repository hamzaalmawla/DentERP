import '../../../core/api/api_client.dart';
import '../../../shared/models/auth.dart';
import '../../../shared/models/enums.dart';

/// The profile endpoints: `GET me/` and `POST me/devices/`. Every failure is thrown as an
/// `ApiError`.
class ProfileRepository {
  ProfileRepository(this._api);

  final ApiClient _api;

  /// The logged-in user's name, roles and account details.
  Future<Profile> load() async =>
      Profile.fromJson((await _api.get('me/'))! as Map<String, dynamic>);

  /// Registers this phone's push token for the logged-in user. The server keeps the
  /// request's `Accept-Language` with it, so pushes come in the app's language.
  Future<void> registerDevice(DevicePlatform platform, String token) async {
    await _api.post(
      'me/devices/',
      data: DeviceRequest(platform: platform, token: token).toJson(),
    );
  }
}

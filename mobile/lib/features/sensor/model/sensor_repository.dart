import '../../../core/api/api_client.dart';
import '../../../core/api/api_error.dart';
import '../../../shared/models/clinics.dart';
import '../../../shared/models/media.dart';
import '../../../shared/models/sensor_images.dart';

/// The X-ray sensor images that wait on the server (ST-16, SV-16). The server decides at every
/// request who sees which (BR-16); nothing of them is written to the phone. Every method throws
/// an `ApiError`.
abstract class SensorRepository {
  /// The images of the clinic I am seated in now, or of the clinics I supervise, newest first.
  Future<List<SensorImage>> images();

  /// Takes image [imageId] as an X-ray of patient [patientId]. The answer is an uploaded file:
  /// its id goes with the diagnosis or the step. Taking it again gives the same file.
  Future<Media> attach(int imageId, {required int patientId});

  /// Takes the wrong image [imageId] off the list of the whole clinic.
  Future<void> remove(int imageId);

  /// The names of the clinics, by id.
  Future<Map<int, String>> clinicNames();
}

/// [SensorRepository] on the API.
class ApiSensorRepository implements SensorRepository {
  const ApiSensorRepository(this._api);

  final ApiClient _api;

  @override
  Future<List<SensorImage>> images() async =>
      _list(await _api.get('sensor-images/'), SensorImage.fromJson);

  @override
  Future<Media> attach(int imageId, {required int patientId}) async =>
      Media.fromJson(
        await _api.post(
              'sensor-images/$imageId/attach/',
              data: TakeSensorImageRequest(patientId: patientId).toJson(),
            )
            as Map<String, dynamic>,
      );

  @override
  Future<void> remove(int imageId) async {
    try {
      await _api.delete('sensor-images/$imageId/');
    } on ApiError catch (error) {
      // Somebody else removed it, or its time is over: it is off the list.
      if (error.statusCode != 404) rethrow;
    }
  }

  @override
  Future<Map<int, String>> clinicNames() async => {
    for (final clinic in _list(
      await _api.get('clinics/'),
      ClinicWithChairs.fromJson,
    ))
      clinic.id: clinic.name,
  };

  static List<T> _list<T>(
    Object? body,
    T Function(Map<String, dynamic> json) read,
  ) => [
    for (final row in body! as List<Object?>)
      read(row! as Map<String, dynamic>),
  ];
}

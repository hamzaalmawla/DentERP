import 'package:flutter_riverpod/misc.dart';
import 'package:spu_dental/features/sensor/model/sensor_repository.dart';
import 'package:spu_dental/features/sensor/viewmodel/sensor_providers.dart';
import 'package:spu_dental/shared/models/enums.dart';
import 'package:spu_dental/shared/models/media.dart';
import 'package:spu_dental/shared/models/sensor_images.dart';

/// One row of GET /sensor-images/. [signature] is what differs between two answers.
Map<String, Object?> sensorImageJson(
  int id, {
  int clinicId = 5,
  String label = '',
  String time = '08:00',
  String signature = 'a',
}) => {
  'id': id,
  'clinic_id': clinicId,
  'label': label,
  'exported_at': '2026-12-27T$time:00Z',
  'received_at': '2026-12-27T$time:02Z',
  'url': 'https://files.test/$id.png?s=$signature',
  'thumbnail_url': 'https://files.test/$id-small.jpg?s=$signature',
  'expires_at': '2026-12-27T23:00:00Z',
};

SensorImage sensorImage(
  int id, {
  int clinicId = 5,
  String label = '',
  String time = '08:00',
  String signature = 'a',
}) => SensorImage.fromJson(
  sensorImageJson(
    id,
    clinicId: clinicId,
    label: label,
    time: time,
    signature: signature,
  ),
);

/// The server, without one.
class FakeSensorRepository implements SensorRepository {
  FakeSensorRepository(this.listed);

  /// What the server lists for me now.
  List<SensorImage> listed;
  Object? listError;
  Object? attachError;
  Object? removeError;

  /// Holds the answer to [images] or [attach] until it completes.
  Future<void>? listGate;
  Future<void>? attachGate;

  int asked = 0;
  int namesAsked = 0;
  final attached = <(int, int)>[];
  final removed = <int>[];

  /// The media id the server gives to image [imageId] of a patient: always the same.
  static int mediaIdOf(int imageId) => 900 + imageId;

  @override
  Future<List<SensorImage>> images() async {
    asked++;
    final answer = List.of(listed);
    await listGate;
    if (listError case final error?) throw error;
    return answer;
  }

  @override
  Future<Media> attach(int imageId, {required int patientId}) async {
    attached.add((imageId, patientId));
    await attachGate;
    if (attachError case final error?) throw error;
    return Media(
      id: mediaIdOf(imageId),
      kind: MediaKind.xray,
      patientId: patientId,
      uploadedById: 7,
      owner: null,
      takenAt: null,
      hasThumbnail: true,
    );
  }

  @override
  Future<void> remove(int imageId) async {
    removed.add(imageId);
    if (removeError case final error?) throw error;
    listed = [
      for (final image in listed)
        if (image.id != imageId) image,
    ];
  }

  @override
  Future<Map<int, String>> clinicNames() async {
    namesAsked++;
    return {5: 'عيادة اللبية', 6: 'عيادة التشخيص'};
  }
}

/// A seated student's clinic with two images, the newest first.
FakeSensorRepository seated() => FakeSensorRepository([
  sensorImage(2, label: 'Patient New', time: '09:00'),
  sensorImage(1, label: 'Patient Old'),
]);

List<Override> sensorOverrides(
  SensorRepository repository, {
  DateTime Function()? clock,
}) => [
  sensorRepositoryProvider.overrideWithValue(repository),
  if (clock != null) sensorClockProvider.overrideWithValue(clock),
];

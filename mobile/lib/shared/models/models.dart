/// The API models of docs/openapi.yaml, one file per area. Repositories import this file.
///
/// Field names follow the JSON (snake_case on the wire), nullability follows `required` and
/// `nullable` in the schema, and every enum reads unknown values as `unknown`.
/// test/shared/models/drift_check_test.dart fails when these models and the schema drift apart.
library;

export 'api_error.dart';
export 'auth.dart';
export 'clinics.dart';
export 'diagnoses.dart';
export 'enums.dart';
export 'json_config.dart';
export 'lookups.dart';
export 'maintenance.dart';
export 'media.dart';
export 'notifications.dart';
export 'pagination.dart';
export 'patients.dart';
export 'referrals.dart';
export 'scheduling.dart';
export 'sensor_bridges.dart';
export 'workcards.dart';

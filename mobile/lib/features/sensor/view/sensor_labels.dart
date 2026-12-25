import 'package:nanopix_bridge_client/nanopix_bridge_client.dart';

import '../../../l10n/app_localizations.dart';
import '../../../shared/models/sensor_bridges.dart';

/// Why the clinic's PC could not be used, for the user.
String sensorErrorLabel(AppLocalizations l10n, BridgeErrorCode code) =>
    switch (code) {
      BridgeErrorCode.unreachable => l10n.sensorUnreachable,
      BridgeErrorCode.wrongPairingCode => l10n.sensorWrongCode,
      BridgeErrorCode.tooManyAttempts => l10n.sensorTooManyAttempts,
      BridgeErrorCode.wrongClinic => l10n.sensorWrongClinic,
      BridgeErrorCode.notPaired => l10n.sensorNotPaired,
      BridgeErrorCode.imageGone => l10n.sensorImageGone,
      BridgeErrorCode.entryChanged => l10n.sensorEntryChanged,
      BridgeErrorCode.entryGone => l10n.sensorEntryGone,
      BridgeErrorCode.badResponse => l10n.sensorBadResponse,
    };

String sensorClinicName(AppLocalizations l10n, SensorBridge bridge) =>
    l10n.localeName == 'ar' ? bridge.clinicNameAr : bridge.clinicNameEn;

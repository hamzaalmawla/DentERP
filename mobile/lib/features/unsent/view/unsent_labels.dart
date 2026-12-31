import '../../../core/local_work/local_work.dart';
import '../../../core/uploads/upload_state_label.dart';
import '../../../l10n/app_localizations.dart';

/// The texts of one [KeptWork].
extension UnsentLabels on AppLocalizations {
  String unsentName(KeptWork work) => switch (work.kind) {
    KeptKind.photo => unsentPhoto,
    KeptKind.xray => unsentXray,
    KeptKind.answers => switch (work.patientName) {
      final name? when name.isNotEmpty => unsentAnswersOf(name),
      _ => unsentAnswers,
    },
  };

  /// What an image is for; null for answers, whose name says it, and for an unknown record.
  String? unsentPlace(KeptWork work) => work.kind == KeptKind.answers
      ? null
      : switch (work.place) {
          KeptPlace.caseStep => unsentPlaceStep,
          KeptPlace.diagnosis => unsentPlaceDiagnosis,
          KeptPlace.round => unsentPlaceRound,
          KeptPlace.repair => switch (work.ticketId) {
            final id? => unsentPlaceRepairOf(id),
            null => unsentPlaceRepair,
          },
          KeptPlace.faultReport => unsentPlaceFaultReport,
          KeptPlace.other => null,
        };

  String unsentState(KeptWork work) => switch (work.state) {
    final state? => uploadStateLabel(this, state),
    null => unsentAnswersNotSent,
  };

  /// Where the user can finish it.
  String unsentHowToFinish(KeptWork work) => !work.canFinish
      ? unsentCannotFinish
      : switch (work.place) {
          KeptPlace.caseStep => unsentFinishStep,
          KeptPlace.diagnosis => unsentFinishDiagnosis,
          KeptPlace.round => unsentFinishRound,
          KeptPlace.repair => unsentFinishRepair,
          KeptPlace.faultReport => unsentFinishFaultReport,
          KeptPlace.other => unsentCannotFinish,
        };
}

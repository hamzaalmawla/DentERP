import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/api/api_error.dart';
import '../../../../core/uploads/image_compressor.dart';
import '../../../../core/uploads/media_picker.dart';
import '../../../../core/uploads/upload_queue.dart';
import '../../../../shared/lookups/lookups_providers.dart';
import '../../../../shared/models/clinics.dart';
import '../../../../shared/models/lookups.dart';
import '../../../../shared/models/maintenance.dart';
import '../model/fault_report.dart';
import 'report_fault_providers.dart';

/// What happened when the supervisor asked for a photo.
enum PhotoPick {
  /// Queued; it shows "waiting to upload" until sent.
  added,

  /// The picker was closed without a photo.
  cancelled,

  /// The report has its photo already.
  full,

  /// The camera is not allowed (`uploadsCameraPermissionDenied`).
  cameraDenied,

  /// The image cannot be made small enough (`uploadsTooLarge`).
  tooLarge,
}

/// The answer to "Send report".
sealed class ReportFaultOutcome {
  const ReportFaultOutcome();
}

/// The ticket is open; the form starts again.
final class ReportFaultSent extends ReportFaultOutcome {
  const ReportFaultSent(this.ticket);

  final Ticket ticket;
}

/// Something is missing or still uploading; nothing was sent.
final class ReportFaultInvalid extends ReportFaultOutcome {
  const ReportFaultInvalid(this.problems);

  final Set<FaultProblem> problems;
}

/// The API refused the report; the draft is kept.
final class ReportFaultFailed extends ReportFaultOutcome {
  const ReportFaultFailed(this.error);

  final ApiError error;
}

/// A report is on its way already.
final class ReportFaultBusy extends ReportFaultOutcome {
  const ReportFaultBusy();
}

/// The clinics, the fault categories and the report being filled in.
class ReportFaultState {
  const ReportFaultState({
    required this.clinics,
    required this.categories,
    required this.draft,
    this.submitting = false,
    this.showProblems = false,
  });

  /// The diagnosis and treatment clinics, by number, with their chairs.
  final List<ClinicWithChairs> clinics;
  final List<FaultCategory> categories;
  final FaultDraft draft;

  /// The report is being sent.
  final bool submitting;

  /// "Send" was tapped with something missing: the form marks what.
  final bool showProblems;

  ClinicWithChairs? get clinic {
    for (final c in clinics) {
      if (c.id == draft.clinicId) return c;
    }
    return null;
  }

  /// The chairs of the chosen clinic, by number.
  List<Chair> get chairs => faultChairs(clinic);

  FaultCategory? get category {
    for (final c in categories) {
      if (c.id == draft.categoryId) return c;
    }
    return null;
  }

  /// The problems the form shows now (none until "Send" was tapped once).
  Set<FaultProblem> get shownProblems =>
      showProblems ? draft.problems : const {};

  ReportFaultState copyWith({
    FaultDraft? draft,
    bool? submitting,
    bool? showProblems,
  }) => ReportFaultState(
    clinics: clinics,
    categories: categories,
    draft: draft ?? this.draft,
    submitting: submitting ?? this.submitting,
    showProblems: showProblems ?? this.showProblems,
  );
}

/// Report a chair fault (SV-13): the supervisor picks a chair, a fault category, writes a
/// note (required) and may add a photo, which goes through the upload queue. The report is
/// sent once the photo has uploaded, and opens a ticket (POST /tickets/).
class ReportFaultViewModel extends AsyncNotifier<ReportFaultState> {
  StreamSubscription<List<UploadItem>>? _photoSubscription;
  late UploadOwner _owner;
  List<UploadItem> _queued = const [];

  /// Photos the supervisor removed; an uploaded one stays in the queue, so it is hidden.
  final Set<int> _dropped = {};

  @override
  Future<ReportFaultState> build() async {
    ref.onDispose(() => _photoSubscription?.cancel());
    final previous = state.value;
    final clinics = List<ClinicWithChairs>.unmodifiable(
      faultClinics(await ref.read(reportFaultRepositoryProvider).clinics()),
    );
    final lookups = await ref.read(lookupsProvider.future);
    // A reload keeps the clinic the supervisor chose.
    final clinicId = clinics.any((c) => c.id == previous?.draft.clinicId)
        ? previous!.draft.clinicId
        : clinics.length == 1
        ? clinics.single.id
        : null;
    _startDraft();
    return ReportFaultState(
      clinics: clinics,
      categories: List.unmodifiable(lookups.faultCategories),
      draft: FaultDraft(clinicId: clinicId),
    );
  }

  /// A new report: its photos are queued under a new owner.
  void _startDraft() {
    _photoSubscription?.cancel();
    _queued = const [];
    _dropped.clear();
    _owner = UploadOwner(
      'fault_report',
      ref.read(reportFaultClockProvider)().millisecondsSinceEpoch,
    );
    _photoSubscription = ref
        .read(faultPhotosProvider)
        .watch(_owner)
        .listen(_onPhotos);
  }

  void _onPhotos(List<UploadItem> items) {
    _queued = items;
    final s = state.value;
    if (s != null) {
      state = AsyncData(s.copyWith(draft: s.draft.copyWith(photos: _photos())));
    }
  }

  List<UploadItem> _photos() => List.unmodifiable([
    for (final item in _queued)
      if (!_dropped.contains(item.id)) item,
  ]);

  void _update(FaultDraft Function(FaultDraft draft) change) {
    final s = state.value;
    if (s == null) return;
    state = AsyncData(s.copyWith(draft: change(s.draft)));
  }

  /// Loads the clinics and categories again (retry).
  Future<void> refresh() async {
    ref.invalidateSelf();
    try {
      await future;
    } on Object {
      // The failure is shown from the state.
    }
  }

  /// Chooses clinic [clinicId] (one not offered is ignored); its chair is dropped.
  void selectClinic(int clinicId) {
    final s = state.value;
    if (s == null || !s.clinics.any((c) => c.id == clinicId)) return;
    _update((d) => d.copyWith(clinicId: () => clinicId, chairId: () => null));
  }

  /// Chooses chair [chairId] of the chosen clinic (another one is ignored).
  void selectChair(int chairId) {
    final s = state.value;
    if (s == null || !s.chairs.any((c) => c.id == chairId)) return;
    _update((d) => d.copyWith(chairId: () => chairId));
  }

  /// Chooses fault category [categoryId] (one not in the lookups is ignored).
  void selectCategory(int categoryId) {
    final s = state.value;
    if (s == null || !s.categories.any((c) => c.id == categoryId)) return;
    _update((d) => d.copyWith(categoryId: () => categoryId));
  }

  void setNote(String note) => _update((d) => d.copyWith(note: note));

  /// Takes or chooses the photo and queues it for this report.
  Future<PhotoPick> addPhoto(MediaSource source) async {
    final s = state.value;
    if (s == null || !s.draft.canAddPhoto) return PhotoPick.full;
    try {
      final item = await ref.read(faultPhotosProvider).pick(source, _owner);
      return item == null ? PhotoPick.cancelled : PhotoPick.added;
    } on CameraPermissionDeniedException {
      return PhotoPick.cameraDenied;
    } on ImageCompressionException {
      return PhotoPick.tooLarge;
    }
  }

  /// Sends a failed photo again.
  Future<void> retryPhoto(int id) => ref.read(faultPhotosProvider).retry(id);

  /// Takes photo [id] off the report.
  Future<void> removePhoto(int id) async {
    _dropped.add(id);
    _update((d) => d.copyWith(photos: _photos()));
    await ref.read(faultPhotosProvider).remove(id);
  }

  /// Sends the report once nothing is missing and the photo has uploaded. On success the
  /// form starts again in the same clinic.
  Future<ReportFaultOutcome> submit() async {
    final s = state.value;
    if (s == null || s.submitting) return const ReportFaultBusy();
    final problems = s.draft.problems;
    if (problems.isNotEmpty) {
      state = AsyncData(s.copyWith(showProblems: true));
      return ReportFaultInvalid(problems);
    }
    state = AsyncData(s.copyWith(submitting: true));
    // Read before the wait: the user may have left or logged out when the answer comes.
    final photos = ref.read(faultPhotosProvider);
    final request = s.draft.toRequest();
    try {
      final ticket = await ref
          .read(reportFaultRepositoryProvider)
          .report(request);
      photos.release(request.mediaIds ?? const []).ignore();
      final now = state.value ?? s;
      _startDraft();
      state = AsyncData(
        now.copyWith(
          draft: FaultDraft(clinicId: now.draft.clinicId),
          submitting: false,
          showProblems: false,
        ),
      );
      return ReportFaultSent(ticket);
    } on ApiError catch (error) {
      final now = state.value ?? s;
      state = AsyncData(now.copyWith(submitting: false));
      return ReportFaultFailed(error);
    }
  }
}

final reportFaultViewModelProvider =
    AsyncNotifierProvider.autoDispose<ReportFaultViewModel, ReportFaultState>(
      ReportFaultViewModel.new,
      retry: noReportFaultRetry,
    );

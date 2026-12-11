import '../../l10n/app_localizations.dart';
import '../db/tables.dart';

/// The text a screen shows for an upload's state.
String uploadStateLabel(AppLocalizations l10n, UploadState state) => switch (state) {
  UploadState.pending => l10n.uploadsWaiting,
  UploadState.uploading => l10n.uploadsUploading,
  UploadState.uploaded => l10n.uploadsUploaded,
  UploadState.failed => l10n.uploadsFailed,
};

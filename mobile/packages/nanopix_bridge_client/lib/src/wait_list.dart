import 'dart:convert';

import 'package:flutter/foundation.dart';

import 'bridge_exception.dart';
import 'json.dart';

/// One file the sensor software exported.
class WaitImage {
  const WaitImage._({
    required this.exportId,
    required this.fileName,
    required this.fileType,
    required this.previewPath,
    required this.downloadPath,
    required this.addedAt,
  });

  static final _safeId = RegExp(r'^[0-9A-Za-z_-]+$');

  static WaitImage? _tryParse(Object? value) {
    final json = asObject(value);
    final id = asString(json?['export_id']);
    // A store may use the id as a file name, so nothing that could be a path gets through.
    if (json == null || id == null || !_safeId.hasMatch(id)) return null;
    return WaitImage._(
      exportId: id,
      fileName: asString(json['file_name']) ?? '',
      fileType: asString(json['file_type']) ?? 'unknown',
      previewPath: asString(json['preview_path']),
      downloadPath: asString(json['download_path']) ?? '/api/files/$id',
      addedAt: asDate(json['added_at']),
    );
  }

  final String exportId;

  /// The name of the file, which is usually the patient's name.
  final String fileName;

  /// `image`, `pdf`, `dicom`, `json` or the file's extension.
  final String fileType;

  /// The JPEG preview on the bridge, made for any file type; null when there is none.
  final String? previewPath;
  final String downloadPath;
  final DateTime? addedAt;
}

/// One row of the bridge's list: the images exported under one patient name.
class WaitEntry {
  const WaitEntry._({
    required this.id,
    required this.patientName,
    required this.images,
    required this.addedAt,
    required this._rev,
    required this._removed,
    required this._json,
  });

  static WaitEntry? _tryParse(Object? value, {required String clinicNumber}) {
    final json = asObject(value);
    final id = asString(json?['id']);
    if (json == null || id == null) return null;
    final images = [
      if (json['images'] case final List<Object?> rows)
        for (final row in rows) ?WaitImage._tryParse(row),
    ]..sort((a, b) => _newestFirst(a.addedAt, b.addedAt));
    return WaitEntry._(
      id: id,
      patientName: asString(json['patient_name']) ?? '',
      images: List.unmodifiable(images),
      addedAt: images.firstOrNull?.addedAt ?? asDate(json['created_at']),
      rev: switch (json['rev']) {
        final int rev => rev,
        _ => 0,
      },
      // A row moved to another clinic is no longer on this list (BR-16).
      removed:
          json['status'] == 'removed' ||
          asString(json['clinic_id'])?.trim() != clinicNumber,
      json: json,
    );
  }

  final String id;
  final String patientName;

  /// Newest first.
  final List<WaitImage> images;

  /// When the newest image arrived.
  final DateTime? addedAt;

  final int _rev; // raised by the bridge on every change
  final bool _removed;
  final Map<String, Object?> _json;
}

int _newestFirst(DateTime? a, DateTime? b) {
  final oldest = DateTime.fromMillisecondsSinceEpoch(0);
  return (b ?? oldest).compareTo(a ?? oldest);
}

/// The clinic's image list, the same on every paired phone.
///
/// The bridge owns the rows. It sends them all after each connection and then every change; a
/// change made here is only shown once the bridge confirms it.
class WaitList extends ChangeNotifier {
  WaitList({required this._send, required this._save});

  /// Sends a message to the bridge; false when not connected.
  final bool Function(Map<String, Object?> message) _send;

  /// Keeps the list, and the ids of its images.
  final void Function(String json, Set<String> exportIds) _save;

  String? _clinicNumber;
  final Map<String, WaitEntry> _entries = {};
  final Map<String, int> _removedRevs = {};
  final Map<String, _PendingRemoval> _pending = {};
  int _lastRef = 0;

  /// The rows with images, the newest image first.
  List<WaitEntry> get entries =>
      _entries.values.where((entry) => entry.images.isNotEmpty).toList()
        ..sort((a, b) => _newestFirst(a.addedAt, b.addedAt));

  bool contains(WaitImage image) => _entries.values.any(
    (entry) => entry.images.any((other) => other.exportId == image.exportId),
  );

  /// Removes [entry], with all its images, from the list on the PC and on every phone. [onError]
  /// is called when the bridge refuses or the connection is lost.
  void remove(
    WaitEntry entry, {
    void Function(BridgeException error)? onError,
  }) {
    final ref = 'r${++_lastRef}';
    final sent = _send({
      'type': 'waitlist_edit',
      'id': entry.id,
      'rev': entry._rev,
      'changes': {'status': 'removed'},
      'ref': ref,
    });
    if (!sent) {
      onError?.call(const BridgeException(BridgeErrorCode.unreachable));
    } else if (onError != null) {
      _pending[ref] = (entryId: entry.id, onError: onError);
    }
  }

  // -- used by BridgeClient ---------------------------------------------------

  /// Starts the list of [clinicNumber], with the last list [saved] for it.
  void open(String clinicNumber, {String? saved}) {
    _reset();
    _clinicNumber = clinicNumber;
    final json = saved == null ? null : decodeObject(saved);
    if (json != null) _apply(json['entries']);
    notifyListeners();
  }

  /// Forgets everything, in memory only: the client clears the store.
  void clear() {
    _reset();
    _clinicNumber = null;
    notifyListeners();
  }

  /// The connection dropped, so the answers still awaited will not come.
  void connectionLost() {
    final waiting = _pending.values.toList();
    _pending.clear();
    for (final removal in waiting) {
      removal.onError(const BridgeException(BridgeErrorCode.unreachable));
    }
  }

  /// Applies a message of the bridge; false when it is not about the list.
  bool handle(Map<String, Object?> message) {
    switch (message['type']) {
      case 'waitlist_snapshot':
        _entries.clear();
        _removedRevs.clear();
        _applyAndSave(message['entries']);
        return true;
      case 'waitlist_update':
        _applyAndSave([message['entry']]);
        return true;
      case 'error':
        final code = asString(message['code']) ?? '';
        if (!code.startsWith('waitlist_')) return false;
        if (message['entry'] != null) _applyAndSave([message['entry']]);
        _pending
            .remove(message['ref'])
            ?.onError(
              BridgeException(switch (code) {
                'waitlist_conflict' => BridgeErrorCode.entryChanged,
                'waitlist_unknown' => BridgeErrorCode.entryGone,
                _ => BridgeErrorCode.badResponse,
              }),
            );
        return true;
      default:
        return false;
    }
  }

  void _reset() {
    _entries.clear();
    _removedRevs.clear();
    _pending.clear();
  }

  void _applyAndSave(Object? rows) {
    _apply(rows);
    _save(
      jsonEncode({
        'entries': [for (final entry in _entries.values) entry._json],
      }),
      {
        for (final entry in _entries.values)
          for (final image in entry.images) image.exportId,
      },
    );
    notifyListeners();
  }

  void _apply(Object? rows) {
    final clinicNumber = _clinicNumber;
    if (rows is! List<Object?> || clinicNumber == null) return;
    for (final row in rows) {
      final entry = WaitEntry._tryParse(row, clinicNumber: clinicNumber);
      if (entry == null) continue;
      final known = _entries[entry.id]?._rev ?? _removedRevs[entry.id] ?? -1;
      if (entry._rev < known) continue; // an older copy that arrived late
      if (entry._removed) {
        _entries.remove(entry.id);
        _removedRevs[entry.id] = entry._rev;
        _pending.removeWhere((_, removal) => removal.entryId == entry.id);
      } else {
        _removedRevs.remove(entry.id);
        _entries[entry.id] = entry;
      }
    }
  }
}

typedef _PendingRemoval = ({
  String entryId,
  void Function(BridgeException error) onError,
});

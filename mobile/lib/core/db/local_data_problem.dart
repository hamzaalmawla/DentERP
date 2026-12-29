/// Why the work kept on this phone is not there.
enum LocalDataProblem {
  /// The key is lost or the file is damaged: it cannot be read any more, by anybody. The app
  /// goes on with an empty database.
  lost,

  /// The phone did not give the key, or did not open the file, now. Nothing was changed; the
  /// next start tries again.
  unavailable,
}

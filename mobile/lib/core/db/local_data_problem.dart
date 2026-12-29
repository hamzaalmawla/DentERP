/// Why the work kept on this phone is not there.
enum LocalDataProblem {
  /// The key is lost or the file is damaged: it cannot be read any more, by anybody. The app
  /// goes on with an empty database.
  lost,

  /// The phone did not give the key, or did not open the file, now. Nothing was changed; the
  /// next start tries again.
  unavailable,

  /// The browser keeps nothing (a private window): the work is gone when the app is closed.
  temporary,

  /// The first login on empty storage: the browser may have cleared it, which nobody can know
  /// afterwards. So the user is told that no unsent work is here.
  empty,

  /// A picked image was not kept: the storage is full. What was there before still is.
  full,
}

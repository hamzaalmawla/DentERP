import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'dart:typed_data';

import 'local_cipher.dart';
import 'secret_storage.dart';
import 'storage_state.dart';

final _vault = BrowserVault();

SecretStorage deviceSecrets() => BrowserSecrets(_vault);

LocalCipher deviceCipher() => _vault;

StorageState deviceStorageState() => BrowserStorageState(_vault);

/// The browser's one key and what it encrypts (ADR-7ZADWZVWJH4CF). The key is an AES-GCM
/// `CryptoKey` in IndexedDB that no script can read out; WebKit encrypts it there with a key from
/// the iPhone's Keychain. Another first start at the same time, in another tab, gets the same key.
class BrowserVault implements LocalCipher {
  BrowserVault({this._name = 'spu_dental_vault'});

  static const _store = 'vault';
  static const _keyName = 'key';
  static const _ivLength = 12;

  final String _name;
  Future<({_Database db, JSObject key})>? _opened;

  /// Opened once; after a failure the next use tries again.
  Future<({_Database db, JSObject key})> _open() async {
    final opened = _opened ??= _openNow();
    try {
      return await opened;
    } on Object {
      if (identical(_opened, opened)) _opened = null;
      rethrow;
    }
  }

  Future<({_Database db, JSObject key})> _openNow() async {
    final request = _indexedDB.open(_name, 1);
    request.onupgradeneeded = ((JSAny? _) {
      (request.result! as _Database).createObjectStore(_store);
    }).toJS;
    final db = (await _result(request))! as _Database;
    final made = await _subtle
        .generateKey(_params({'name': 'AES-GCM', 'length': 256}), false, _usages)
        .toDart;
    // The one that is there wins, in one transaction.
    final done = Completer<JSObject>();
    final transaction = db.transaction(_store, 'readwrite');
    final store = transaction.objectStore(_store);
    final kept = store.get(_keyName);
    JSObject? key;
    kept.onsuccess = ((JSAny? _) {
      key = kept.result as JSObject?;
      if (key == null) {
        _forgetPlainLogin();
        key = made;
        store.put(made, _keyName);
      }
    }).toJS;
    _finish(transaction, () => done.complete(key!), done.completeError);
    return (db: db, key: await done.future);
  }

  /// The first web builds kept the login with its key beside it (flutter_secure_storage).
  static void _forgetPlainLogin() {
    for (var i = _localStorage.length - 1; i >= 0; i--) {
      final name = _localStorage.key(i);
      if (name != null && name.startsWith('FlutterSecureStorage')) _localStorage.removeItem(name);
    }
  }

  @override
  Future<Uint8List> seal(Uint8List plain, String place) async {
    final key = (await _open()).key;
    final iv = Uint8List(_ivLength).toJS;
    _crypto.getRandomValues(iv);
    final sealed = await _subtle.encrypt(_gcm(iv, place), key, plain.toJS).toDart;
    return (BytesBuilder(copy: false)
          ..add(iv.toDart)
          ..add(sealed.toDart.asUint8List()))
        .takeBytes();
  }

  @override
  Future<Uint8List> open(Uint8List sealed, String place) async {
    if (sealed.length <= _ivLength) throw const FormatException('Not a sealed value.');
    final key = (await _open()).key;
    final iv = sealed.sublist(0, _ivLength).toJS;
    final content = sealed.sublist(_ivLength).toJS;
    return (await _subtle.decrypt(_gcm(iv, place), key, content).toDart).toDart.asUint8List();
  }

  @override
  Future<String> sealText(String plain, String place) async =>
      base64Encode(await seal(utf8.encode(plain), place));

  @override
  Future<String> openText(String sealed, String place) async =>
      utf8.decode(await open(base64Decode(sealed), place));

  Future<JSAny?> _get(String name) async {
    final db = (await _open()).db;
    return _result(db.transaction(_store, 'readonly').objectStore(_store).get(name));
  }

  Future<void> _put(String name, JSAny value) => _change((store) => store.put(value, name));

  Future<void> _delete(String name) => _change((store) => store.delete(name));

  /// Done only when the browser has kept the change.
  Future<void> _change(void Function(_ObjectStore store) change) async {
    final transaction = (await _open()).db.transaction(_store, 'readwrite');
    final done = Completer<void>();
    _finish(transaction, done.complete, done.completeError);
    change(transaction.objectStore(_store));
    return done.future;
  }

  static JSObject _gcm(JSUint8Array iv, String place) => _params({'name': 'AES-GCM'})
    ..['iv'] = iv
    ..['additionalData'] = utf8.encode(place).toJS;

  static JSObject _params(Map<String, Object> values) => values.jsify()! as JSObject;

  static final _usages = ['encrypt'.toJS, 'decrypt'.toJS].toJS;

  static Future<JSAny?> _result(_Request request) {
    final done = Completer<JSAny?>();
    request
      ..onsuccess = ((JSAny? _) => done.complete(request.result)).toJS
      ..onerror = ((JSAny? _) => done.completeError(_failed(request.error))).toJS;
    return done.future;
  }

  static void _finish(
    _Transaction transaction,
    void Function() complete,
    void Function(Object error) fail,
  ) {
    // An aborted transaction (a full storage) ends with this event only.
    transaction
      ..oncomplete = ((JSAny? _) => complete()).toJS
      ..onabort = ((JSAny? _) => fail(_failed(transaction.error))).toJS;
  }

  static StateError _failed(_Error? error) =>
      StateError('The browser storage failed: ${error?.name ?? 'unknown'}');
}

/// The login in the [BrowserVault]. When the browser keeps nothing, it lasts until the app is
/// closed; it is never kept in plain form.
class BrowserSecrets implements SecretStorage {
  BrowserSecrets(this._vault);

  final BrowserVault _vault;
  final Map<String, String> _unkept = {};

  static String _place(String key) => 'secret/$key';

  @override
  Future<String?> read(String key) async {
    if (_unkept[key] case final value?) return value;
    try {
      final sealed = await _vault._get(_place(key)) as JSString?;
      return sealed == null ? null : await _vault.openText(sealed.toDart, _place(key));
    } on Object {
      return null;
    }
  }

  @override
  Future<void> write(String key, String value) async {
    try {
      final sealed = await _vault.sealText(value, _place(key));
      await _vault._put(_place(key), sealed.toJS);
      _unkept.remove(key);
    } on Object {
      _unkept[key] = value;
    }
  }

  @override
  Future<void> delete(String key) async {
    _unkept.remove(key);
    try {
      await _vault._open();
    } on Object {
      return; // Nothing can be read from it either.
    }
    await _vault._delete(_place(key));
  }
}

/// The marks beside the key. They are gone exactly when the key is gone.
class BrowserStorageState implements StorageState {
  const BrowserStorageState(this._vault);

  static const _clean = 'state/database_is_clean';
  static const _loggedIn = 'state/logged_in';

  final BrowserVault _vault;

  @override
  Future<bool> isKeyNewToDatabase() async => await _vault._get(_clean) == null;

  @override
  Future<void> databaseIsClean() => _vault._put(_clean, true.toJS);

  @override
  Future<bool> takeFirstLogin() async {
    if (await _vault._get(_loggedIn) != null) return false;
    await _vault._put(_loggedIn, true.toJS);
    return true;
  }

  @override
  Future<void> askToKeep() async {
    try {
      await _navigator.storage?.persist().toDart;
    } on Object {
      // It does not have to answer.
    }
  }
}

// The few parts of the browser used above.

@JS('indexedDB')
external _Factory get _indexedDB;

@JS('crypto')
external _Crypto get _crypto;

_Subtle get _subtle => _crypto.subtle;

@JS('localStorage')
external _LocalStorage get _localStorage;

extension type _LocalStorage(JSObject _) implements JSObject {
  external int get length;
  external String? key(int index);
  external void removeItem(String name);
}

@JS('navigator')
external _Navigator get _navigator;

extension type _Navigator(JSObject _) implements JSObject {
  external _Storage? get storage;
}

extension type _Storage(JSObject _) implements JSObject {
  external JSPromise<JSBoolean> persist();
}

extension type _Factory(JSObject _) implements JSObject {
  external _Request open(String name, int version);
}

extension type _Request(JSObject _) implements JSObject {
  external JSAny? get result;
  external _Error? get error;
  external set onsuccess(JSFunction value);
  external set onerror(JSFunction value);
  external set onupgradeneeded(JSFunction value);
}

extension type _Database(JSObject _) implements JSObject {
  external JSObject createObjectStore(String name);
  external _Transaction transaction(String store, String mode);
}

extension type _Transaction(JSObject _) implements JSObject {
  external _ObjectStore objectStore(String name);
  external _Error? get error;
  external set oncomplete(JSFunction value);
  external set onabort(JSFunction value);
}

extension type _ObjectStore(JSObject _) implements JSObject {
  external _Request get(String key);
  external _Request put(JSAny value, String key);
  external _Request delete(String key);
}

extension type _Error(JSObject _) implements JSObject {
  external String get name;
}

extension type _Crypto(JSObject _) implements JSObject {
  external _Subtle get subtle;
  external JSUint8Array getRandomValues(JSUint8Array array);
}

extension type _Subtle(JSObject _) implements JSObject {
  external JSPromise<JSObject> generateKey(
    JSObject algorithm,
    bool extractable,
    JSArray<JSString> usages,
  );
  external JSPromise<JSArrayBuffer> encrypt(JSObject algorithm, JSObject key, JSUint8Array data);
  external JSPromise<JSArrayBuffer> decrypt(JSObject algorithm, JSObject key, JSUint8Array data);
}

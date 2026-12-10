import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/api/api_providers.dart';
import '../model/auth_repository.dart';
import '../model/secure_session_store.dart';

/// The secure store of the tokens and roles. `main.dart` also gives it to the API client
/// by overriding `tokenStoreProvider`; tests override it with mock storage.
final secureSessionStoreProvider = Provider<SecureSessionStore>((ref) => SecureSessionStore());

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(ref.watch(apiClientProvider), ref.watch(secureSessionStoreProvider)),
);

/// The time now; tests override it to check the lockout countdown.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

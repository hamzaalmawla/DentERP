import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

/// The answer of the fake server: a status, a JSON body and extra response headers.
class FakeResponse {
  const FakeResponse(this.statusCode, [this.body, this.headers = const <String, String>{}]);

  final int statusCode;
  final Object? body;
  final Map<String, String> headers;
}

/// A dio adapter that never touches the network: [handler] answers each request and every
/// request is recorded in [requests].
class FakeAdapter implements HttpClientAdapter {
  FakeAdapter(this.handler);

  Future<FakeResponse> Function(RequestOptions options) handler;
  final List<RequestOptions> requests = <RequestOptions>[];

  /// The requests whose path ends with [path].
  List<RequestOptions> to(String path) => requests.where((r) => r.path.endsWith(path)).toList();

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    // Read the body like a server would (this also closes a multipart file).
    await requestStream?.drain<void>();
    final response = await handler(options);
    return ResponseBody.fromString(
      response.body == null ? '' : jsonEncode(response.body),
      response.statusCode,
      headers: <String, List<String>>{
        Headers.contentTypeHeader: <String>[Headers.jsonContentType],
        for (final header in response.headers.entries) header.key: <String>[header.value],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

/// The backend's error body (design section 7).
Map<String, Object?> errorBody(String code, [String message = '']) => <String, Object?>{
  'code': code,
  'message': message,
  'details': <String, Object?>{},
};

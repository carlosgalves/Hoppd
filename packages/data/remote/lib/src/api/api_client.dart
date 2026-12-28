import 'dart:async';

import 'package:data_remote/src/api/failure_mapping.dart';
import 'package:domain/core.dart';

/// How long a request may last (ADR 0015).
enum RequestKind { ordinary, upload, ai }

/// One call the [ApiTransport] makes.
class ApiRequest {
  const new({
    required this.method,
    required this.path,
    required this.kind,
    this.json,
    this.changeId,
  });

  final String method;
  final String path;
  final RequestKind kind;
  final Map<String, Object?>? json;
  final String? changeId;
}

/// The server's answer, before it becomes a [Result].
class ApiResponse {
  const new({
    required this.status,
    this.code,
    this.reference,
    this.details = const {},
    this.body,
  });

  final int status;
  final String? code;
  final String? reference;
  final Map<String, Object?> details;
  final Object? body;

  bool get isSuccess => status >= 200 && status < 300;
}

/// Sends one request. Tests use a fake.
abstract class ApiTransport {
  Future<ApiResponse> send(ApiRequest request);
}

/// Calls the server, with timeouts and retries of a read (ADR 0015).
class ApiClient {
  const new({
    required this.transport,
    required this.wait,
    required this.newReference,
    Duration? ordinaryTimeout,
    Duration? uploadTimeout,
    Duration? aiTimeout,
  }) : _ordinaryTimeout = ordinaryTimeout ?? ApiClient.ordinaryTimeout,
       _uploadTimeout = uploadTimeout ?? ApiClient.uploadTimeout,
       _aiTimeout = aiTimeout ?? ApiClient.aiTimeout;

  static const ordinaryTimeout = Duration(seconds: 10);
  static const uploadTimeout = Duration(seconds: 30);
  static const aiTimeout = Duration(seconds: 60);

  final ApiTransport transport;
  final Future<void> Function(Duration duration) wait;
  final String Function() newReference;
  final Duration _ordinaryTimeout;
  final Duration _uploadTimeout;
  final Duration _aiTimeout;

  /// Reads, and tries twice more if the connection fails or times out.
  Future<Result<T>> read<T>({
    required String path,
    required T Function(Object? body) decode,
    RequestKind kind = RequestKind.ordinary,
  }) {
    return _run(
      request: ApiRequest(method: 'GET', path: path, kind: kind),
      decode: decode,
      retries: 2,
    );
  }

  /// A change. Retried only when the User asks (ADR 0015).
  Future<Result<T>> send<T>({
    required String path,
    required T Function(Object? body) decode,
    Map<String, Object?>? json,
    String? changeId,
    RequestKind kind = RequestKind.ordinary,
  }) {
    return _run(
      request: ApiRequest(
        method: 'POST',
        path: path,
        kind: kind,
        json: json,
        changeId: changeId,
      ),
      decode: decode,
      retries: 0,
    );
  }

  Future<Result<T>> _run<T>({
    required ApiRequest request,
    required T Function(Object? body) decode,
    required int retries,
  }) async {
    var attempt = 0;
    while (true) {
      try {
        final response = await transport
            .send(request)
            .timeout(_timeoutFor(request.kind));
        if (response.isSuccess) {
          return Ok(decode(response.body));
        }
        return Failed(
          failureFromServer(
            status: response.status,
            code: response.code,
            reference: response.reference ?? newReference(),
            details: response.details,
          ),
        );
      } on TimeoutException {
        if (attempt >= retries) {
          return const Failed(NoConnection());
        }
      }

      attempt++;
      await wait(_pauseBefore(attempt));
    }
  }

  Duration _timeoutFor(RequestKind kind) {
    return switch (kind) {
      RequestKind.ordinary => _ordinaryTimeout,
      RequestKind.upload => _uploadTimeout,
      RequestKind.ai => _aiTimeout,
    };
  }

  Duration _pauseBefore(int attempt) {
    return Duration(seconds: attempt);
  }
}

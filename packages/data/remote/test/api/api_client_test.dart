import 'dart:async';

import 'package:data_remote/data_remote.dart';
import 'package:domain/core.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('ordinary requests time out after 10 seconds, uploads after 30, AI after 60', () {
    expect(ApiClient.ordinaryTimeout, const Duration(seconds: 10));
    expect(ApiClient.uploadTimeout, const Duration(seconds: 30));
    expect(ApiClient.aiTimeout, const Duration(seconds: 60));
  });

  test('A request that lasts longer than its timeout becomes a timeout failure, and a read is tried twice more', () async {
    final transport = _HangingTransport();
    final waits = <Duration>[];
    final client = ApiClient(
      transport: transport,
      wait: (duration) async => waits.add(duration),
      newReference: () => '7F3A-21',
      ordinaryTimeout: const Duration(milliseconds: 20),
    );

    final result = await client.read<String>(
      path: '/beers',
      decode: (body) => body! as String,
    );

    expect(result, isA<Failed<String>>());
    expect((result as Failed<String>).failure, const NoConnection());
    expect(transport.calls, 3);
    expect(waits, hasLength(2));
    expect(waits[1] > waits[0], isTrue);
  });

  test('a write that times out is not retried', () async {
    final transport = _HangingTransport();
    final client = ApiClient(
      transport: transport,
      wait: (_) async {},
      newReference: () => '7F3A-21',
      ordinaryTimeout: const Duration(milliseconds: 20),
    );

    final result = await client.send<void>(path: '/ratings', decode: (_) {});

    expect(result, isA<Failed<void>>());
    expect((result as Failed<void>).failure, const NoConnection());
    expect(transport.calls, 1);
  });
}

class _HangingTransport implements ApiTransport {
  int calls = 0;

  @override
  Future<ApiResponse> send(ApiRequest request) {
    calls++;
    return Completer<ApiResponse>().future;
  }
}

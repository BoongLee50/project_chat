import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project_chat/core/error/api_exception.dart';
import 'package:project_chat/core/network/dio_client.dart';
import 'package:project_chat/core/network/session_events.dart';
import 'package:project_chat/core/storage/token_storage.dart';

/// 늘 같은 응답을 돌려주는 가짜 통신 — 몇 번 불렸는지 센다.
class _FixedAdapter implements HttpClientAdapter {
  _FixedAdapter(this.status, this.body);

  final int status;
  final Map<String, dynamic> body;
  final paths = <String>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    paths.add(options.path);
    return ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // 한 계정 한 기기(기획서 261207 2-2 재저장분, 2026-12-12) — 서버가 401 `SESSION_REPLACED`를 주면
  // 앱은 **갱신하지 않고** 토큰을 지운 뒤 세션에 알린다(docs/01 §1.1).
  test('401 SESSION_REPLACED면 갱신·재시도 없이 토큰을 지우고 알린다', () async {
    FlutterSecureStorage.setMockInitialValues({
      'access_token': 'old-access',
      'refresh_token': 'old-refresh',
    });
    final storage = TokenStorage();
    final events = SessionEvents();
    var notified = 0;
    events.replaced.listen((_) => notified++);

    final adapter = _FixedAdapter(401, {
      'code': SessionEvents.replacedCode,
      'message': '다른 기기에서 로그인했습니다.',
    });
    final dio = Dio(
      BaseOptions(
        baseUrl: 'http://test.invalid',
        validateStatus: (s) => s != null && s < 500,
      ),
    )..httpClientAdapter = adapter;
    final client = DioClient(
      tokenStorage: storage,
      sessionEvents: events,
      dio: dio,
    );

    await expectLater(
      client.get('/me'),
      throwsA(
        isA<ApiException>()
            .having((e) => e.code, 'code', SessionEvents.replacedCode)
            .having((e) => e.statusCode, 'status', 401),
      ),
    );
    await Future<void>.delayed(Duration.zero);

    expect(adapter.paths, ['/me'], reason: '재시도하지 않는다');
    expect(await storage.readAccessToken(), isNull);
    expect(await storage.readRefreshToken(), isNull);
    expect(notified, 1);
  });
}

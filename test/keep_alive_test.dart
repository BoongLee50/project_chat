import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project_chat/core/network/dio_client.dart';

/// 사진을 한 장 보고 몇 초 뒤 다음 장으로 넘겨도 **같은 연결**을 이어 쓴다(2026-12-24).
/// dio 기본값(3초)이면 넘길 때마다 새로 연결해 시드니 서버까지 0.4초 넘게 더 걸린다.
void main() {
  test('3초 넘게 쉬어도 연결을 이어 쓴다', () async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    final ports = <int>[];
    server.listen((request) async {
      ports.add(request.connectionInfo!.remotePort);
      request.response.write('ok');
      await request.response.close();
    });
    final dio = Dio(BaseOptions(baseUrl: 'http://127.0.0.1:${server.port}'))
      ..httpClientAdapter = DioClient.keepAliveAdapter();

    await dio.get<String>('/a');
    await Future<void>.delayed(const Duration(milliseconds: 3600));
    await dio.get<String>('/b');

    expect(ports, hasLength(2));
    expect(ports[1], ports[0], reason: '새로 연결했다');

    dio.close(force: true);
    await server.close(force: true);
  });
}

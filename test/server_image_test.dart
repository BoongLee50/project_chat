import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:project_chat/core/error/api_exception.dart';
import 'package:project_chat/core/network/dio_client.dart';
import 'package:project_chat/core/network/server_image.dart';
import 'package:project_chat/core/storage/token_storage.dart';
import 'package:project_chat/core/util/jpeg.dart';

/// 서버 사진 받기(2026-12-24) — 폰에 저장 · 함께 부르면 한 번만 · 토큰이 끝나면 갱신해서 다시.
void main() {
  late Directory root;
  setUp(() => root = Directory.systemTemp.createTempSync('server_image_test'));
  tearDown(() async {
    // 사진 저장은 뒤에서 이어진다 — 끝난 뒤에 지운다(윈도우는 쓰는 중인 파일을 못 지운다).
    for (var i = 0; ; i++) {
      try {
        return root.deleteSync(recursive: true);
      } on FileSystemException {
        if (i == 50) rethrow;
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
    }
  });

  const url = '/files?key=posts/u1/a.jpg';
  final photo = [1, 2, 3];

  Future<void> saved() async {
    for (var i = 0; i < 100; i++) {
      final dir = Directory('${root.path}/server_images');
      if (dir.existsSync() &&
          dir.listSync().any((e) => e.path.endsWith('.jpg'))) {
        return;
      }
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }
    fail('저장되지 않았다');
  }

  test('한 번 받은 사진은 앱을 다시 켜도 서버에 안 묻는다', () async {
    var asked = 0;
    ServerImageLoader make() => ServerImageLoader((_) async {
      asked++;
      return photo;
    }, cacheRoot: () async => root);
    expect(await make().load(url), photo);
    await saved();
    expect(await make().load(url), photo);
    expect(asked, 1);
  });

  test('여러 칸이 함께 불러도 한 번만 받는다', () async {
    var asked = 0;
    final gate = Completer<List<int>>();
    final loader = ServerImageLoader((_) {
      asked++;
      return gate.future;
    }, cacheRoot: () async => root);
    final both = Future.wait([loader.load(url), loader.load(url)]);
    await Future<void>.delayed(const Duration(milliseconds: 100));
    gate.complete(photo);
    expect(await both, [photo, photo]);
    expect(asked, 1);
  });

  test('실패는 기억하지 않는다 — 다음에 다시 받는다', () async {
    var asked = 0;
    final loader = ServerImageLoader((_) async {
      if (asked++ == 0) {
        throw const ApiException(message: 'x', code: 'x', statusCode: 404);
      }
      return photo;
    }, cacheRoot: () async => root);
    await expectLater(loader.load(url), throwsA(isA<ApiException>()));
    expect(await loader.load(url), photo);
  });

  test('오래된 파일은 켤 때 지운다', () async {
    final dir = Directory('${root.path}/server_images')..createSync();
    final old = File('${dir.path}/old.jpg')
      ..writeAsBytesSync(photo)
      ..setLastModifiedSync(DateTime.now().subtract(const Duration(days: 8)));
    final fresh = File('${dir.path}/fresh.jpg')..writeAsBytesSync(photo);
    await ServerImageLoader((_) async => photo, cacheRoot: () async => root).load(url);
    expect(old.existsSync(), isFalse);
    expect(fresh.existsSync(), isTrue);
  });

  test('폴더를 못 열어도 사진은 받는다', () async {
    final loader = ServerImageLoader(
      (_) async => photo,
      cacheRoot: () async => throw const FileSystemException('x'),
    );
    expect(await loader.load(url), photo);
  });

  test('토큰이 끝나도 사진이 온다 — 여럿이 함께 401이면 갱신은 한 번', () async {
    final tokens = _Tokens('old');
    var refreshed = 0;
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => server.close(force: true));
    server.listen((req) async {
      final auth = req.headers.value('authorization');
      req.response.statusCode = auth == 'Bearer new' ? 200 : 401;
      if (auth == 'Bearer new') req.response.add(photo);
      await req.response.close();
    });
    final client = DioClient(
      tokenStorage: tokens,
      dio: Dio(
        BaseOptions(
          baseUrl: 'http://127.0.0.1:${server.port}',
          validateStatus: (s) => s != null && s < 500,
        ),
      ),
      refresh: () async {
        refreshed++;
        await Future<void>.delayed(const Duration(milliseconds: 200));
        tokens.access = 'new';
        return true;
      },
    );
    final loader = ServerImageLoader(client.getBytes, cacheRoot: () async => root);
    final got = await Future.wait([
      for (var i = 0; i < 5; i++) loader.load('/files?key=$i.jpg'),
    ]);
    expect(got, List.filled(5, photo));
    expect(refreshed, 1);
  });

  test('JPEG로 줄인다 — 크기와 색이 그대로', () {
    const w = 60, h = 90;
    final rgba = Uint8List(w * h * 4);
    for (var i = 0; i < rgba.length; i += 4) {
      rgba.setAll(i, [200, 40, 90, 255]);
    }
    final out = img.decodeJpg(encodeJpegRgba((width: w, height: h, rgba: rgba)))!;
    expect((out.width, out.height), (w, h));
    final p = out.getPixel(30, 45);
    expect(p.r, closeTo(200, 6));
    expect(p.g, closeTo(40, 6));
    expect(p.b, closeTo(90, 6));
  });
}

class _Tokens extends TokenStorage {
  _Tokens(this.access);
  String access;
  @override
  Future<String?> readAccessToken() async => access;
  @override
  Future<String?> readRefreshToken() async => 'r';
  @override
  Future<void> clear() async {}
}

import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:path_provider/path_provider.dart';

import '../error/api_exception.dart';

/// 서버 사진(`GET /files?key=`)을 받아 오는 **한 곳** — 앱의 모든 사진이 여기를 지난다(2026-12-24).
///
/// 예전에는 `Image.network`에 처음 읽은 토큰을 끝까지 실어 보냈다. 토큰은 60분이면 끝나서
/// 앱을 오래 켜 두면 **그 뒤 처음 보는 사진이 401로 안 떴다.** 이제 REST와 같은 길로 받으므로 토큰이 저절로 갱신된다.
///
/// 받은 사진은 폰의 캐시 폴더에 둔다 — 앱을 다시 켜도 서버에 또 묻지 않는다.
/// 사진은 바꾸면 key(UUID)도 바뀌므로 낡은 사진이 남아 보일 일이 없다.
/// 📌 예외는 이름이 고정된 임시 유저 사진(`seed/…`)이다 — 같은 이름으로 갈아 끼우면 [maxAge]까지 옛 사진이 보인다.
class ServerImageLoader {
  ServerImageLoader(this._fetch, {Future<Directory> Function()? cacheRoot})
    : _cacheRoot = cacheRoot ?? getApplicationCacheDirectory;

  /// 이보다 오래된 파일은 지우고 다시 받는다.
  static const maxAge = Duration(days: 7);

  /// 폴더가 이보다 크면 오래된 것부터 지운다.
  static const maxBytes = 200 * 1024 * 1024;

  final Future<List<int>> Function(String url) _fetch;
  final Future<Directory> Function() _cacheRoot;
  final _running = <String, Future<Uint8List>>{};
  Future<Directory?>? _dir;

  /// 같은 사진을 여러 칸이 함께 부르면 한 번만 받는다.
  Future<Uint8List> load(String url) =>
      _running[url] ??= _load(url).whenComplete(() {
        _running.remove(url);
      });

  Future<Uint8List> _load(String url) async {
    final file = await _fileOf(url);
    if (file != null) {
      try {
        if (await file.exists()) {
          final bytes = await file.readAsBytes();
          if (bytes.isNotEmpty) return bytes;
        }
      } on FileSystemException {
        // 못 읽으면 다시 받는다.
      }
    }
    final bytes = Uint8List.fromList(await _fetchWithRetry(url));
    if (bytes.isEmpty) throw StateError('빈 사진: $url');
    if (file != null) unawaited(_save(file, bytes));
    return bytes;
  }

  /// 연결이 끊긴 것이면 한 번만 더 해 본다. 서버가 거절한 것(404 등)은 다시 물어도 같다.
  Future<List<int>> _fetchWithRetry(String url) async {
    try {
      return await _fetch(url);
    } on ApiException {
      rethrow;
    } catch (_) {
      await Future<void>.delayed(const Duration(seconds: 1));
      return _fetch(url);
    }
  }

  /// 반쯤 쓰인 파일을 읽지 않게 옆에 쓰고 이름을 바꾼다.
  Future<void> _save(File file, Uint8List bytes) async {
    try {
      final part = File('${file.path}.part');
      await part.writeAsBytes(bytes, flush: true);
      await part.rename(file.path);
    } on FileSystemException {
      // 저장은 덤이다 — 자리가 없으면 다음에 또 받는다.
    }
  }

  Future<File?> _fileOf(String url) async {
    final dir = await (_dir ??= _open());
    if (dir == null) return null;
    final name = url.replaceAll(RegExp('[^A-Za-z0-9._-]'), '_');
    if (name.length > 200) return null;
    return File('${dir.path}/$name');
  }

  Future<Directory?> _open() async {
    try {
      final dir = Directory('${(await _cacheRoot()).path}/server_images');
      await dir.create(recursive: true);
      await _prune(dir);
      return dir;
    } catch (_) {
      return null; // 폴더를 못 열면 저장 없이 받기만 한다.
    }
  }

  static Future<void> _prune(Directory dir) async {
    final files = <(File, FileStat)>[];
    await for (final e in dir.list()) {
      if (e is File) files.add((e, await e.stat()));
    }
    files.sort((a, b) => b.$2.modified.compareTo(a.$2.modified));
    final oldest = DateTime.now().subtract(maxAge);
    var total = 0;
    for (final (file, stat) in files) {
      total += stat.size;
      if (total > maxBytes ||
          stat.modified.isBefore(oldest) ||
          file.path.endsWith('.part')) {
        await file.delete();
      }
    }
  }
}

/// [ServerImageLoader]로 받는 그림. 같은 주소면 같은 그림이다(토큰이 바뀌어도).
@immutable
class ServerImage extends ImageProvider<ServerImage> {
  const ServerImage(this.url, this.loader);

  final String url;
  final ServerImageLoader loader;

  @override
  Future<ServerImage> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture(this);

  @override
  ImageStreamCompleter loadImage(
    ServerImage key,
    ImageDecoderCallback decode,
  ) => MultiFrameImageStreamCompleter(
    codec: _codec(key, decode),
    scale: 1,
    debugLabel: url,
  );

  Future<ui.Codec> _codec(ServerImage key, ImageDecoderCallback decode) async {
    try {
      final bytes = await loader.load(url);
      return await decode(await ui.ImmutableBuffer.fromUint8List(bytes));
    } catch (_) {
      // 실패를 기억해 두지 않는다 — 다음에 그릴 때 다시 받는다.
      scheduleMicrotask(() => PaintingBinding.instance.imageCache.evict(key));
      rethrow;
    }
  }

  @override
  bool operator ==(Object other) => other is ServerImage && other.url == url;

  @override
  int get hashCode => url.hashCode;
}

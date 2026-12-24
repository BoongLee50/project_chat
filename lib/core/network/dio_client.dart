import 'dart:io';

import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:flutter/foundation.dart';

import '../config/app_config.dart';
import '../error/api_exception.dart';
import '../storage/token_storage.dart';
import 'session_events.dart';

/// REST 클라이언트. 요청에 JWT를 붙이고, 401이면 refresh 후 1회 재시도한다.
/// (docs/03-flutter-structure.md §2 네트워킹 레이어)
///
/// 단, 401의 `code`가 `SESSION_REPLACED`(다른 기기에서 같은 계정 로그인)면 **갱신하지 않는다** —
/// 토큰을 지우고 [SessionEvents.notifyReplaced]로 알린다(docs/01 §1.1, 2026-12-12).
class DioClient {
  DioClient({
    required TokenStorage tokenStorage,
    SessionEvents? sessionEvents,
    Dio? dio,
    @visibleForTesting Future<bool> Function()? refresh,
  })
    // ignore: prefer_initializing_formals (named private param은 Dart에서 불가)
    : _tokenStorage = tokenStorage,
       // ignore: prefer_initializing_formals
       _sessionEvents = sessionEvents,
       _refreshOverride = refresh,
       _dio =
           dio ??
           Dio(
             BaseOptions(
               baseUrl: AppConfig.apiBaseUrl,
               connectTimeout: const Duration(seconds: 20),
               receiveTimeout: const Duration(seconds: 30),
               contentType: 'application/json',
               // 4xx도 예외로 던지지 않고 아래 인터셉터/변환에서 일관 처리.
               validateStatus: (status) => status != null && status < 500,
             ),
           ) {
    if (dio == null) _dio.httpClientAdapter = keepAliveAdapter();
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          if (options.extra['noAuth'] != true) {
            final token = await _tokenStorage.readAccessToken();
            if (token != null) {
              options.headers['Authorization'] = 'Bearer $token';
            }
          }
          handler.next(options);
        },
        onResponse: (response, handler) async {
          // 401이면 refreshToken으로 갱신 후 원 요청을 1회 재시도.
          final isRetry = response.requestOptions.extra['retried'] == true;
          if (response.statusCode == 401 && _isReplaced(response.data)) {
            await _onReplaced();
            return handler.next(response);
          }
          if (response.statusCode == 401 && !isRetry) {
            final refreshed = await _tryRefresh();
            if (refreshed) {
              try {
                final retried = await _retry(response.requestOptions);
                return handler.resolve(retried);
              } on DioException catch (e) {
                return handler.next(e.response ?? response);
              }
            }
          }
          handler.next(response);
        },
      ),
    );
  }

  /// 쉬는 연결을 이만큼 붙들어 두고 다음 요청에 이어 쓴다(2026-12-24).
  ///
  /// dio 기본값은 **3초**라, 사진 한 장을 보고 다음 장으로 넘기는 사이에 연결이 끊겨 매번 새로 연결했다.
  /// 시드니 서버까지는 새 연결만 0.4초가 넘는다 — 80KB 사진이 새 연결 1.1초, 이어 쓰면 0.4초.
  /// 📌 앞단(Caddy)이 쉬는 연결을 닫는 5분보다 짧아야 한다 — 길면 닫힌 연결에 요청을 보낸다.
  static const idleTimeout = Duration(seconds: 30);

  @visibleForTesting
  static HttpClientAdapter keepAliveAdapter() => IOHttpClientAdapter(
    createHttpClient: () => HttpClient()..idleTimeout = idleTimeout,
  );

  final Dio _dio;
  final TokenStorage _tokenStorage;
  final SessionEvents? _sessionEvents;
  final Future<bool> Function()? _refreshOverride;

  static bool _isReplaced(Object? body) =>
      body is Map && body['code'] == SessionEvents.replacedCode;

  /// 다른 기기에서 로그인함 — 토큰을 지우고 알린다(갱신 시도 없음).
  Future<void> _onReplaced() async {
    await _tokenStorage.clear();
    _sessionEvents?.notifyReplaced();
  }

  Dio get raw => _dio;

  /// 액세스 토큰을 강제로 갱신한다(소켓 AUTH 실패 복구 등 REST 밖에서도 필요).
  Future<bool> refreshTokens() => _tryRefresh();

  /// 갱신은 **한 번에 하나만** — 사진 여러 장이 함께 401을 받으면 저마다 갱신하려 들고,
  /// 먼저 끝난 쪽이 바꾼 refresh 토큰 때문에 나머지가 실패해 로그아웃될 수 있다.
  Future<bool>? _refreshing;

  Future<bool> _tryRefresh() =>
      _refreshing ??= (_refreshOverride ?? _refresh)().whenComplete(() {
        _refreshing = null;
      });

  Future<bool> _refresh() async {
    final refreshToken = await _tokenStorage.readRefreshToken();
    if (refreshToken == null) return false;
    try {
      final res = await Dio(
        BaseOptions(baseUrl: AppConfig.apiBaseUrl),
      ).post('/auth/refresh', data: {'refreshToken': refreshToken});
      final data = res.data;
      if (res.statusCode == 200 && data is Map) {
        await _tokenStorage.save(
          accessToken: data['accessToken'] as String,
          refreshToken: data['refreshToken'] as String,
        );
        return true;
      }
    } on DioException catch (e) {
      // 갱신 실패 → 아래에서 false 반환(호출부가 로그아웃 처리).
      // 다른 기기 로그인 때문이면 그 이유를 알린다(소켓 AUTH_FAIL 복구가 여기로 올 수도 있다).
      if (e.response?.statusCode == 401 && _isReplaced(e.response?.data)) {
        await _onReplaced();
        return false;
      }
    }
    await _tokenStorage.clear();
    return false;
  }

  Future<Response<dynamic>> _retry(RequestOptions options) {
    return _dio.request<dynamic>(
      options.path,
      data: options.data,
      queryParameters: options.queryParameters,
      options: Options(
        method: options.method,
        headers: options.headers,
        // 빠지면 사진·음성 바이트를 글로 읽어 버린다.
        responseType: options.responseType,
        extra: {...options.extra, 'retried': true},
      ),
    );
  }

  Future<dynamic> get(
    String path, {
    Map<String, dynamic>? query,
    bool noAuth = false,
  }) async {
    return _send(
      () => _dio.get(path, queryParameters: query, options: _options(noAuth)),
    );
  }

  Future<dynamic> post(
    String path, {
    Object? body,
    Map<String, dynamic>? query,
    bool noAuth = false,
  }) async {
    return _send(
      () => _dio.post(
        path,
        data: body,
        queryParameters: query,
        options: _options(noAuth),
      ),
    );
  }

  Future<dynamic> put(String path, {Object? body, bool noAuth = false}) async {
    return _send(() => _dio.put(path, data: body, options: _options(noAuth)));
  }

  Future<dynamic> delete(String path, {bool noAuth = false}) async {
    return _send(() => _dio.delete(path, options: _options(noAuth)));
  }

  /// 파일 바이트를 그대로 PUT 한다(스토리지 업로드 URL 전용).
  ///
  /// 로컬 스토리지 모드의 업로드 URL(`/internal/files?key=...`)은 우리 서버라
  /// 인증 헤더가 필요하고, S3 presigned URL은 절대 URL이라 baseUrl이 무시된다.
  Future<void> putBytes(
    String url, {
    required List<int> bytes,
    required String contentType,
  }) async {
    await _send(
      () => _dio.put(
        url,
        data: Stream.fromIterable([bytes]),
        options: Options(
          headers: {
            Headers.contentTypeHeader: contentType,
            Headers.contentLengthHeader: bytes.length,
          },
        ),
      ),
    );
  }

  /// 파일 바이트를 그대로 받아온다(스토리지 다운로드 전용).
  ///
  /// `/files?key=...`에는 인증이 걸려 있어 플레이어나 `Image.network`가
  /// URL만으로는 못 가져온다. 여기서 헤더를 실어 받아 로컬에 두고 쓴다.
  Future<List<int>> getBytes(String url) async {
    final response = await _dio.get<List<int>>(
      url,
      options: Options(
        responseType: ResponseType.bytes,
        extra: const {'noAuth': false},
      ),
    );
    final status = response.statusCode ?? 0;
    if (status < 200 || status >= 300) {
      throw ApiException(
        message: '파일을 받지 못했어요.',
        code: ClientErrorCode.networkUnknown,
        statusCode: status,
      );
    }
    return response.data ?? const <int>[];
  }

  Options _options(bool noAuth) => Options(extra: {'noAuth': noAuth});

  /// 응답 상태를 확인해 성공이면 body를, 실패면 [ApiException]을 던진다.
  Future<dynamic> _send(Future<Response<dynamic>> Function() request) async {
    final Response<dynamic> response;
    try {
      response = await request();
    } on DioException catch (e) {
      throw ApiException(
        message: _networkMessage(e),
        code: _networkCode(e),
        statusCode: e.response?.statusCode,
      );
    }

    final status = response.statusCode ?? 0;
    if (status >= 200 && status < 300) return response.data;

    final data = response.data;
    throw ApiException(
      message: data is Map && data['message'] is String
          ? data['message'] as String
          : '요청을 처리하지 못했어요. (오류 $status)',
      code: data is Map ? data['code'] as String? : null,
      statusCode: status,
      field: data is Map ? data['field'] as String? : null,
    );
  }

  /// 서버 응답을 못 받은 경우도 코드를 실어 준다 —
  /// 화면이 서버 오류와 같은 매핑 함수로 문구를 고를 수 있도록. (docs/09 ②단계)
  String _networkCode(DioException e) {
    return switch (e.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout => ClientErrorCode.networkTimeout,
      DioExceptionType.connectionError => ClientErrorCode.networkUnreachable,
      _ => ClientErrorCode.networkUnknown,
    };
  }

  /// 폴백·로그용 원문. 화면 문구는 `errorMessage(l10n, e)`가 만든다.
  String _networkMessage(DioException e) {
    return switch (e.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout => '서버 응답이 늦어요. 잠시 후 다시 시도해 주세요.',
      DioExceptionType.connectionError => '서버에 연결할 수 없어요. 네트워크를 확인해 주세요.',
      _ => '통신 중 문제가 발생했어요.',
    };
  }
}

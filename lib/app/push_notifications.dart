import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/network/packet.dart';
import '../core/providers.dart';
import '../features/auth/presentation/providers/session_provider.dart';

/// 푸시를 눌러 들어왔을 때 띄울 대화 신청 id — `ChatRequestPopupHost`가 가져가며 비운다.
final pushedChatRequestProvider = StateProvider<String?>((ref) => null);

/// 앱이 켜져 있는 내내 산다(`DalbittokApp`이 지켜본다).
final pushNotificationsProvider = Provider<PushNotifications>((ref) {
  final push = PushNotifications(ref, ref.watch(pushMessagingProvider));
  ref.onDispose(push.dispose);
  return push;
});

final pushMessagingProvider = Provider<PushMessaging>(
  (ref) => FirebasePushMessaging(),
);

/// 대화 요청 푸시(기획서 261215 4-3, docs/01 §1.1).
///
/// - 로그인하면 이 기기의 토큰을 서버에 등록하고(언어와 함께 — 푸시 글이 그 말로 온다), 로그아웃하면 버린다.
/// - 앱이 화면에 떠 있는지를 소켓으로 알린다(`APP_STATE`) — 앱은 내려가도 한동안 소켓을 붙들고 있어서
///   서버 혼자서는 "앱을 안 쓰는 중"을 알 수 없다. **떠 있으면 팝업, 내려가 있으면 푸시**다.
/// - 푸시를 누르면 [pushedChatRequestProvider]에 신청 id를 넣는다.
///
/// Firebase 설정 파일(`google-services.json`)이 없는 빌드에서는 푸시만 조용히 꺼진다.
class PushNotifications {
  PushNotifications(this._ref, this._messaging) {
    _lifecycle = AppLifecycleListener(onStateChange: _onLifecycle);
    _ref.listen(socketPacketProvider, (_, next) {
      // 내려가 있는 동안 소켓이 다시 붙으면 서버는 "떠 있다"로 시작한다 — 다시 알려 준다.
      if (next.valueOrNull?.op == Op.authOk && !_active) _sendState();
    });
    _ref.listen(
      sessionProvider.select((s) => s.status),
      (_, status) => _onSession(status),
      fireImmediately: true,
    );
    _subscriptions.add(_messaging.opened.listen(_onOpened));
    _subscriptions.add(_messaging.tokens.listen(_register));
    unawaited(_openedFromPush());
  }

  final Ref _ref;
  final PushMessaging _messaging;
  final _subscriptions = <StreamSubscription<Object?>>[];
  late final AppLifecycleListener _lifecycle;
  bool _active = true;
  bool _signedIn = false;

  void _onLifecycle(AppLifecycleState state) {
    // inactive는 알림 서랍을 내리는 정도라 아직 쓰는 중이다.
    if (state == AppLifecycleState.inactive) return;
    final active = state == AppLifecycleState.resumed;
    if (active == _active) return;
    _active = active;
    _sendState();
  }

  void _sendState() =>
      _ref.read(socketClientProvider).send(Op.appState, {'active': _active});

  Future<void> _onSession(SessionStatus status) async {
    switch (status) {
      case SessionStatus.authenticated when !_signedIn:
        _signedIn = true;
        final token = await _messaging.requestToken();
        if (token != null) await _register(token);
      case SessionStatus.unauthenticated when _signedIn:
        _signedIn = false;
        // 로그아웃 뒤엔 서버를 부를 토큰이 없다 — 기기 쪽 푸시 토큰을 버리면 서버가 다음에 보낼 때 지운다.
        await _messaging.forget();
      default:
    }
  }

  Future<void> _register(String token) async {
    if (!_signedIn) return;
    final ko =
        WidgetsBinding.instance.platformDispatcher.locale.languageCode == 'ko';
    try {
      await _ref
          .read(dioClientProvider)
          .put(
            '/me/push-token',
            body: {
              'token': token,
              'platform': defaultTargetPlatform == TargetPlatform.iOS
                  ? 'IOS'
                  : 'ANDROID',
              'lang': ko ? 'ko' : 'ja',
            },
          );
    } catch (e) {
      debugPrint('푸시 토큰을 등록하지 못함: $e'); // 다음에 켤 때 다시 한다
    }
  }

  Future<void> _openedFromPush() async {
    final data = await _messaging.openedFromPush();
    if (data != null) _onOpened(data);
  }

  void _onOpened(Map<String, dynamic> data) {
    final id = data['requestId'];
    if (data['type'] == 'CHAT_REQUEST' && id is String) {
      _ref.read(pushedChatRequestProvider.notifier).state = id;
    }
  }

  void dispose() {
    _lifecycle.dispose();
    for (final s in _subscriptions) {
      s.cancel();
    }
  }
}

/// 푸시 서비스와 닿는 곳 — 시험에서 갈아끼운다.
abstract interface class PushMessaging {
  /// 알림 허락을 받고 이 기기의 토큰을 준다. 푸시를 못 쓰면 `null`.
  Future<String?> requestToken();

  /// 토큰이 바뀌면.
  Stream<String> get tokens;

  /// 내려가 있던 앱을 푸시로 열었을 때 그 데이터.
  Stream<Map<String, dynamic>> get opened;

  /// 꺼져 있던 앱이 푸시로 켜졌으면 그 데이터.
  Future<Map<String, dynamic>?> openedFromPush();

  /// 이 기기의 토큰을 버린다.
  Future<void> forget();
}

/// ⚠️ 토큰 API는 "곧 바뀐다" 표시가 붙었지만 **지금의 기본 방식**이다. 새 방식(FID, `register()`)은 네이티브 설정을 켜야 하고
/// 켜면 토큰이 막힌다 — 서버(`FcmClient`)가 토큰으로 보내므로 옮길 땐 앱·서버를 함께 바꿔야 한다.
class FirebasePushMessaging implements PushMessaging {
  final _tokens = StreamController<String>.broadcast();
  final _opened = StreamController<Map<String, dynamic>>.broadcast();

  /// Firebase를 켠다 — 설정 파일이 없으면 `false`.
  late final Future<bool> _ready = _init();

  Future<bool> _init() async {
    try {
      await Firebase.initializeApp();
    } catch (e) {
      debugPrint('푸시 꺼짐 — Firebase 설정이 없는 빌드');
      return false;
    }
    // ignore: deprecated_member_use
    FirebaseMessaging.instance.onTokenRefresh.listen(_tokens.add);
    FirebaseMessaging.onMessageOpenedApp.listen((m) => _opened.add(m.data));
    return true;
  }

  Future<T?> _safely<T>(Future<T?> Function() run) async {
    if (!await _ready) return null;
    try {
      return await run();
    } catch (e) {
      debugPrint('푸시 오류: $e'); // 구글 플레이 서비스가 없는 기기 등
      return null;
    }
  }

  @override
  Future<String?> requestToken() => _safely(() async {
    await FirebaseMessaging.instance.requestPermission();
    // ignore: deprecated_member_use
    return FirebaseMessaging.instance.getToken();
  });

  @override
  Stream<String> get tokens => _tokens.stream;

  @override
  Stream<Map<String, dynamic>> get opened => _opened.stream;

  @override
  Future<Map<String, dynamic>?> openedFromPush() => _safely(
    () async => (await FirebaseMessaging.instance.getInitialMessage())?.data,
  );

  @override
  Future<void> forget() => _safely(
    // ignore: deprecated_member_use
    () async => FirebaseMessaging.instance.deleteToken(),
  );
}

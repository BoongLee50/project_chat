import 'dart:async';

/// 로그인 세션에 생긴 일을 네트워크 층(REST·소켓)에서 세션 컨트롤러로 알리는 통로.
///
/// 네트워크 층은 화면·상태를 모른다 — 여기로 "무슨 일이 생겼다"만 흘리고,
/// `SessionController`가 듣고 로그아웃·팝업을 정한다.
class SessionEvents {
  final _replaced = StreamController<void>.broadcast();

  /// **한 계정 한 기기**(기획서 261207 2-2, 2026-12-12 재저장분) — 같은 계정이 다른 기기에서 로그인해
  /// 이 기기의 세션이 끝났다. 서버 코드 `SESSION_REPLACED`(docs/01 §1.1):
  /// REST 401 · `/auth/refresh` 401 · 소켓 `SESSION_REPLACED` 패킷(→ close 4001) · `AUTH_FAIL{code}`.
  /// 여러 요청이 한꺼번에 받아 여러 번 올 수 있다 — 듣는 쪽이 한 번만 처리한다.
  Stream<void> get replaced => _replaced.stream;

  /// 서버 오류 코드.
  static const replacedCode = 'SESSION_REPLACED';

  /// 소켓 close 코드(서버 `ChatWebSocketHandler`).
  static const replacedCloseCode = 4001;

  void notifyReplaced() {
    if (!_replaced.isClosed) _replaced.add(null);
  }

  void dispose() => _replaced.close();
}

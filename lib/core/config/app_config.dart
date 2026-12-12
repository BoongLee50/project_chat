/// 앱 전역 상수 / 운영 정책 값.
///
/// 시간 판정의 최종 권위는 서버(KST)에 있다. 아래 시각 값은
/// UI 힌트/폴백 용도일 뿐, 실제 게이트 개폐는 서버 응답을 신뢰한다.
/// (docs/01-protocol-api-spec.md, docs/02-db-schema.md 참고)
class AppConfig {
  const AppConfig._();

  /// 서비스 오픈 시각 (KST, 시) — Plan_2: 오후 5시
  static const int openHourKst = 17;

  /// 서비스 종료 시각 (KST, 시) — Plan_2: 새벽 6시
  static const int closeHourKst = 6;

  /// 포스트/스코어 초기화 시각 (KST, 시) — 새벽 6시 (하루 한마디는 유지)
  static const int postResetHourKst = 6;

  /// API base URL — 빌드 환경변수로 바꿀 수 있다.
  ///
  /// 🚨 기본값은 **AWS 테스트 서버**(사용자 2026-12-12: *"빌드는 전부 저 서버에 붙여야 한다"*).
  /// `--dart-define`을 잊어도 폰·에뮬 모두 이 서버에 붙는다.
  /// 로컬 서버로 **시험할 때만** 직접 넣는다:
  ///   에뮬 `--dart-define=API_BASE_URL=http://10.0.2.2:8080`
  ///   실기기·소켓 `adb reverse tcp:8080 tcp:8080` + `--dart-define=API_BASE_URL=http://localhost:8080`
  /// 주소가 바뀌면(도메인 · 서울 이전) 여기 한 곳만 고친다.
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://54-153-129-174.sslip.io',
  );

  /// 개발용 목 로그인 사용 여부(서버 local 프로필의 mock provider와 짝).
  ///
  /// 기본값: **개발(debug·profile) 빌드는 목, 릴리스 빌드는 실제 소셜 SDK**(2026-11-15).
  /// 예전엔 언제나 목이었다 — 릴리스에서 `--dart-define`을 잊으면 목 토큰이 운영 서버로 가서
  /// (운영 서버는 mock이 꺼져 있으므로) 아무도 로그인하지 못한다. 강제로 바꾸려면 `--dart-define=USE_MOCK_LOGIN=false|true`.
  static const bool useMockLogin = bool.fromEnvironment(
    'USE_MOCK_LOGIN',
    defaultValue: !bool.fromEnvironment('dart.vm.product'),
  );
}

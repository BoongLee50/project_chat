import '../../../../l10n/app_localizations.dart';

/// 신고 사유 — 시안 `팝업창/사용자 신고 팝업`(2026-12-16)의 여섯, 순서도 시안대로.
///
/// 서버에는 **코드**를 보낸다(집계·운영 대응용). 화면 문구가 바뀌어도 저장된 값은 그대로다.
/// 예전 일곱 중 이름이 그대로인 `ABUSIVE`만 이어 쓰고, 뜻이 달라진 것은 새 코드를 쓴다 —
/// 옛 코드의 뜻은 `docs/01` §1.7에 남아 있다.
enum ReportReason {
  abusive('ABUSIVE'),
  impersonation('FALSE_INFO'),
  harassment('HARASSMENT'),
  scam('SCAM'),
  sexual('SEXUAL'),
  spam('SPAM');

  const ReportReason(this.code);

  final String code;

  /// 화면 문구는 언어마다 달라 enum에 담아 둘 수 없다. 서버로 가는 건 [code]뿐.
  String label(L10n l10n) => switch (this) {
    abusive => l10n.reportReasonAbusive,
    impersonation => l10n.reportReasonFalseInfo,
    harassment => l10n.reportReasonHarassment,
    scam => l10n.reportReasonScam,
    sexual => l10n.reportReasonSexual,
    spam => l10n.reportReasonSpam,
  };
}

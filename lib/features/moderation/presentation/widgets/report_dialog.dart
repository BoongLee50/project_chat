import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/error_messages.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/confirm_dialog.dart';
import '../../../../shared/widgets/design_canvas.dart';
import '../../../../shared/widgets/popup_parts.dart';
import '../../data/models/report_reason.dart';
import '../providers/moderation_provider.dart';

/// [신고 이유] 팝업 — 기획서 5장 *"신고 안내 팝업"* · 시안 `팝업창/사용자 신고 팝업`(2026-12-16).
///
/// 🔁 2026-12-24부터 카드가 아니라 **아래에서 올라오는 시트**다. 이유 여섯 중 하나를 고르고 [신고하기].
/// 안 고르고 누르면 버튼을 죽이지 않고 이유를 말한다. 채팅창 · 친구 관리 · 포스트 정보가 함께 부른다.
class ReportDialog extends ConsumerStatefulWidget {
  const ReportDialog({super.key, required this.targetUserId});

  final String targetUserId;

  /// 시험용 — 내용을 찾는 열쇠.
  @visibleForTesting
  static const cardKey = ValueKey('report-dialog-card');

  /// 신고를 마쳤으면 **[신고 완료] 팝업까지 보여 준 뒤** true(기획서 261228 5장).
  /// 호출한 화면은 뒤로 가기 등만 정하면 된다 — 완료 안내를 또 띄우지 말 것.
  static Future<bool?> show(
    BuildContext context, {
    required String targetUserId,
  }) async {
    final message = L10n.of(context).reportDone;
    final navigator = Navigator.of(context); // 기다리는 사이 부른 화면이 사라져도 알리게
    final done = await showPopupSheet<bool>(
      context,
      (_) => ReportDialog(targetUserId: targetUserId),
    );
    if (done == true && navigator.mounted) {
      await ConfirmDialog.alert(navigator.context, message);
    }
    return done;
  }

  @override
  ConsumerState<ReportDialog> createState() => _ReportDialogState();
}

class _ReportDialogState extends ConsumerState<ReportDialog> {
  ReportReason? _selected;
  bool _busy = false;

  static const double _left = 100; // 버튼 왼쪽 끝
  static const double _rowTop = 540;
  static const double _rowPitch = 160;
  static const double _check = 92;
  static const double _blackTop = _rowTop + _rowPitch * 6 + 50;
  static const double _whiteTop = _blackTop + PopupButton.height + 32;

  void _notice(String text) => ConfirmDialog.notice(context, text);

  Future<void> _submit() async {
    if (_busy) return;
    final l10n = L10n.of(context);
    final reason = _selected;
    if (reason == null) return _notice(l10n.reportSelectReason);

    _busy = true;
    final error = await ref
        .read(moderationActionsProvider)
        .report(targetUserId: widget.targetUserId, reason: reason.code);
    if (!mounted) return;
    _busy = false;

    if (error != null) return _notice(errorMessage(l10n, error));
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    double px(double v) => DesignCanvas.px(context, v);
    final body = TextStyle(
      color: PopupColors.message,
      fontSize: px(58),
      height: 1.35,
    );

    // 글이 칸보다 길면(일본어) 그 줄만 줄어든다.
    Widget line(String text, double width, TextStyle style) => SizedBox(
      width: px(width),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: Text(text, style: style),
      ),
    );

    return PopupCanvas(
      height: _whiteTop + PopupButton.height,
      child: Stack(
        key: ReportDialog.cardKey,
        children: [
          Positioned(
            left: px(_left),
            top: px(86),
            child: line(
              l10n.reportTitle,
              PopupButton.width,
              TextStyle(
                color: PopupColors.title,
                fontSize: px(72),
                fontWeight: FontWeight.w800,
                height: 1.2,
              ),
            ),
          ),
          Positioned(
            left: px(_left),
            top: px(220),
            child: line(l10n.reportSelectReason, PopupButton.width, body),
          ),
          Positioned(
            left: px(_left),
            top: px(326),
            child: line(l10n.reportPrivacyNotice, PopupButton.width, body),
          ),
          for (final (i, reason) in ReportReason.values.indexed)
            Positioned(
              left: px(_left),
              right: px(40),
              // 누르는 칸은 줄 간격만큼 — 동그라미(92)가 그 가운데.
              top: px(_rowTop + _rowPitch * i),
              height: px(_rowPitch),
              child: Semantics(
                button: true,
                selected: _selected == reason,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => setState(() => _selected = reason),
                  child: Row(
                    children: [
                      ArtImage(
                        _selected == reason ? _on : _off,
                        width: _check,
                        height: _check,
                      ),
                      SizedBox(width: px(314 - 165 - _check)),
                      line(reason.label(l10n), 640, body),
                    ],
                  ),
                ),
              ),
            ),
          Positioned(
            left: px(_left),
            top: px(_blackTop),
            child: PopupButton.black(label: l10n.reportAction, onTap: _submit),
          ),
          Positioned(
            left: px(_left),
            top: px(_whiteTop),
            child: PopupButton.white(
              label: l10n.commonCancel,
              onTap: () => Navigator.of(context).pop(false),
            ),
          ),
        ],
      ),
    );
  }

  // 약관 동의의 동그란 체크와 같은 그림(대조 도구 SHARED).
  static const _on =
      'assets/images/scene_login/terms/button_profile_agreement.png';
  static const _off =
      'assets/images/scene_login/terms/button_profile_disagreement.png';
}

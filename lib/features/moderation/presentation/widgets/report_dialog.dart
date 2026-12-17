import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/error_messages.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/design_canvas.dart';
import '../../../../shared/widgets/popup_parts.dart';
import '../../data/models/report_reason.dart';
import '../providers/moderation_provider.dart';

/// [신고 이유] 팝업 — 기획서 5장 *"신고 안내 팝업"* · 시안 `팝업창/사용자 신고 팝업`(2026-12-16).
///
/// 카드 (79, 217) 942×2237 · 화면 아래쪽(아래 여백 186). 이유 여섯 중 하나를 고르고 [신고하기].
/// 안 고르고 누르면 버튼을 죽이지 않고 이유를 말한다. 채팅창 · 친구 관리 · 포스트 정보가 함께 부른다.
class ReportDialog extends ConsumerStatefulWidget {
  const ReportDialog({super.key, required this.targetUserId});

  final String targetUserId;

  /// 시험용 — 카드 상자를 찾는 열쇠.
  @visibleForTesting
  static const cardKey = ValueKey('report-dialog-card');

  /// 신고를 마쳤으면 true. 호출한 화면이 뒤로 가기 등을 결정할 수 있게 한다.
  static Future<bool?> show(
    BuildContext context, {
    required String targetUserId,
  }) => showDialog<bool>(
    context: context,
    barrierColor: PopupColors.barrier,
    builder: (_) => ReportDialog(targetUserId: targetUserId),
  );

  @override
  ConsumerState<ReportDialog> createState() => _ReportDialogState();
}

class _ReportDialogState extends ConsumerState<ReportDialog> {
  /// 팝업 안의 토스트 자리 — 바깥 화면의 토스트는 어두운 막과 카드 밑에 깔린다.
  final _messenger = GlobalKey<ScaffoldMessengerState>();

  ReportReason? _selected;
  bool _busy = false;

  // 시안 좌표에서 카드 왼쪽 위(79, 217)를 뺀 값.
  static const double _cardHeight = 2237;
  static const double _rowTop = 883 - 217;
  static const double _rowPitch = 178;
  static const double _check = 92;

  void _toast(String text) => _messenger.currentState
    ?..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));

  Future<void> _submit() async {
    if (_busy) return;
    final l10n = L10n.of(context);
    final reason = _selected;
    if (reason == null) return _toast(l10n.reportSelectReason);

    _busy = true;
    final error = await ref
        .read(moderationActionsProvider)
        .report(targetUserId: widget.targetUserId, reason: reason.code);
    if (!mounted) return;
    _busy = false;

    if (error != null) return _toast(errorMessage(l10n, error));
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    double px(double v) => DesignCanvas.px(context, v);
    final body = TextStyle(
      color: PopupColors.message,
      fontSize: px(65),
      height: 1.1,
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

    final card = SizedBox(
      key: ReportDialog.cardKey,
      width: px(PopupFrame.width),
      height: px(_cardHeight),
      child: Stack(
        children: [
          const Positioned.fill(child: PopupFrame(height: _cardHeight)),
          Positioned(
            left: 0,
            right: 0,
            top: px(110),
            child: Text(
              l10n.reportTitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: PopupColors.title,
                fontSize: px(78),
                fontWeight: FontWeight.w700,
                height: 1.2,
              ),
            ),
          ),
          Positioned(
            left: px(110),
            top: px(322),
            child: line(l10n.reportSelectReason, 782, body),
          ),
          Positioned(
            left: px(110),
            top: px(439),
            child: line(l10n.reportPrivacyNotice, 782, body),
          ),
          for (final (i, reason) in ReportReason.values.indexed)
            Positioned(
              left: px(86),
              right: px(40),
              // 누르는 칸은 줄 간격만큼 — 동그라미(92)가 그 가운데.
              top: px(_rowTop + _rowPitch * i - (_rowPitch - _check) / 2),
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
                      line(reason.label(l10n), 667, body),
                    ],
                  ),
                ),
              ),
            ),
          Positioned(
            left: px(100),
            top: px(1979 - 217),
            child: PopupButton.black(label: l10n.reportAction, onTap: _submit),
          ),
          Positioned(
            left: px(100),
            top: px(2180 - 217),
            child: PopupButton.white(
              label: l10n.commonCancel,
              onTap: () => Navigator.of(context).pop(false),
            ),
          ),
        ],
      ),
    );

    return ScaffoldMessenger(
      key: _messenger,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        // 투명한 Scaffold가 바깥 누름을 받으니 여기서 닫아 준다.
        body: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => Navigator.of(context).pop(),
          child: LayoutBuilder(
            builder: (context, box) {
              // 화면이 시안보다 낮으면 아래 여백(186)부터 줄이고, 그래도 모자라면 통째로 줄인다
              // (스크롤 없음 — 고정 화면 규칙).
              final room = box.maxHeight - px(_cardHeight) - px(20);
              return Padding(
                padding: EdgeInsets.only(
                  top: px(20),
                  bottom: room.clamp(px(20), px(186)),
                ),
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: GestureDetector(onTap: () {}, child: card),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  // 약관 동의의 동그란 체크와 같은 그림(대조 도구 SHARED).
  static const _on =
      'assets/images/scene_login/terms/button_profile_agreement.png';
  static const _off =
      'assets/images/scene_login/terms/button_profile_disagreement.png';
}

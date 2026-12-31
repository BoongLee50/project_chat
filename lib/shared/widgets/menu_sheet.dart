import 'package:flutter/material.dart';

import 'design_canvas.dart';
import 'popup_parts.dart';

/// 메뉴 아이콘 그림(104×104, 글자 없음) — 새 시안의 친구 관리 메뉴에서 잘라 냈다(`tools/spec/cut_menu_icons.py`).
abstract final class MenuArt {
  static const _dir = 'assets/images/scene_popup/menu';
  static const pin = '$_dir/icon_pin.png';
  static const profile = '$_dir/icon_profile.png';
  static const report = '$_dir/icon_report.png';
  static const block = '$_dir/icon_block.png';
  static const unfriend = '$_dir/icon_unfriend.png';
}

/// [showMenuSheet]의 한 줄.
class MenuSheetItem<T> {
  const MenuSheetItem(this.value, this.label, {this.art, this.icon})
    : assert(art == null || icon == null);

  /// 이 줄을 누르면 [showMenuSheet]가 돌려주는 값.
  final T value;
  final String label;

  /// 아이콘 그림([MenuArt]).
  final String? art;

  /// 그림이 아직 안 온 줄(친구 신청 · 대화 신청 · 나가기)의 자리 표시.
  final IconData? icon;
}

/// `⋯`·[친구 관리] 메뉴 — **화면 아래에서 올라온다**(사용자 2026-12-31). 팝업은 가운데로 돌아갔지만([showPopup]) 메뉴는 아래에 둔다.
///
/// 누른 줄의 값을 돌려준다. 바깥을 누르거나 끌어내리거나 뒤로 가면 `null`.
/// 시트가 닫힌 **뒤에** 값이 오므로, 받은 다음 바로 다른 팝업([ReportDialog] 등)을 띄워도 겹치지 않는다.
///
/// ```dart
/// final choice = await showMenuSheet(context, [
///   MenuSheetItem(_Menu.report, l10n.chatMenuReport, art: MenuArt.report),
///   MenuSheetItem(_Menu.block, l10n.chatMenuBlock, art: MenuArt.block),
/// ]);
/// ```
Future<T?> showMenuSheet<T>(
  BuildContext context,
  List<MenuSheetItem<T>> items,
) {
  // 자판이 메뉴를 밀어 올리지 않게(함정 #88). `FocusScope.of(context).unfocus()`는 글 칸을 기억해 두어서
  // 메뉴에서 연 화면을 닫고 돌아오면 자판이 저절로 다시 뜬다 — 글 칸 자신을 놓는다.
  FocusManager.instance.primaryFocus?.unfocus();
  return showPopupSheet<T>(context, (_) => _MenuSheet<T>(items: items));
}

class _MenuSheet<T> extends StatelessWidget {
  const _MenuSheet({required this.items});

  final List<MenuSheetItem<T>> items;

  static const double _left = (PopupCanvas.width - PopupButton.width) / 2;
  static const double _top = 110; // 손잡이 자리
  static const double _row = 160;
  static const double _icon = 104;

  static const _handle = Color(0xFFB4B6C1);
  static const _line = Color(0xFFE1E1E3);

  @override
  Widget build(BuildContext context) {
    double px(double v) => DesignCanvas.px(context, v);

    return PopupCanvas(
      height: _top + _row * items.length,
      child: Stack(
        children: [
          Positioned(
            left: px((PopupCanvas.width - 158) / 2),
            top: px(42),
            width: px(158),
            height: px(20),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: _handle,
                borderRadius: BorderRadius.circular(px(10)),
              ),
            ),
          ),
          for (final (i, item) in items.indexed)
            Positioned(
              left: px(_left),
              top: px(_top + _row * i),
              width: px(PopupButton.width),
              height: px(_row),
              child: Semantics(
                button: true,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => Navigator.of(context).pop(item.value),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      border: i == items.length - 1
                          ? null
                          : Border(
                              bottom: BorderSide(color: _line, width: px(4)),
                            ),
                    ),
                    child: Row(
                      children: [
                        SizedBox.square(
                          dimension: px(_icon),
                          child: item.art != null
                              ? Image.asset(item.art!)
                              : Icon(
                                  item.icon,
                                  size: px(84),
                                  color: PopupColors.title,
                                ),
                        ),
                        SizedBox(width: px(44)),
                        // 글이 칸보다 길면(일본어) 그 줄만 줄어든다.
                        Expanded(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              item.label,
                              maxLines: 1,
                              style: TextStyle(
                                color: PopupColors.title,
                                fontSize: px(58),
                                fontWeight: FontWeight.w600,
                                height: 1.2,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

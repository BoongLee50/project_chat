import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/util/korean_wrap.dart';
import 'authed_image.dart';
import 'design_canvas.dart';
import 'popup_parts.dart';
import 'request_message_input.dart';

/// 팝업에 나오는 상대 — 얼굴 · 이름 나이 · 지역.
///
/// 화면마다 들고 있는 모델이 달라(`PostInfo` · `ChatRequest` …) 글자로 받는다.
class PopupPerson {
  const PopupPerson({
    required this.nickname,
    this.age,
    this.region,
    this.photoUrl,
    this.female = true,
  });

  final String nickname;
  final int? age;

  /// "한국, 서울" — `ProfileCatalog.regionLabel`로 만든 글자.
  final String? region;

  /// 얼굴 사진. 없으면 성별 그림.
  final String? photoUrl;
  final bool female;
}

/// 👤 **얼굴 + 메시지 팝업** — 친구 신청 · 친구 수락 · 대화 신청 · 대화 요청 수락 넷이 쓰는 공용 틀.
///
/// 그래픽 소스 `팝업창`의 네 폴더(2026-12-16)는 골격이 픽셀까지 같고 **글자만 다르다.**
/// 카드 (79, 562) 942×1892 · 화면 아래쪽(아래 여백 186). 치수는 시안 픽셀(1080 캔버스) 그대로다.
///
/// - [compose] — 한마디를 **써서 보내는** 쪽(친구 신청 · 대화 신청)
/// - [incoming] — 받은 한마디를 **보고 답하는** 쪽(친구 수락 · 대화 요청 수락)
///
/// 글자는 전부 부르는 쪽이 ARB에서 넣는다(ko·ja 둘 다).
class PersonPopup {
  const PersonPopup._();

  /// 시험용 — 카드 상자를 찾는 열쇠.
  @visibleForTesting
  static const cardKey = ValueKey('person-popup-card');

  /// 검은 버튼이면 쓴 글(앞뒤 공백 뗌, **비어 있을 수 있다** — 시안 "(선택)"),
  /// 흰 버튼·바깥·뒤로 가기면 `null`.
  ///
  /// [body] 안의 [highlight](보통 상대 이름)는 보라색으로 나온다. 시안의 보내는 팝업은 강조가 없다.
  static Future<String?> compose(
    BuildContext context, {
    required PopupPerson person,
    required String title,
    required String body,
    required String hint,
    required String sendLabel,
    required String closeLabel,
    String? highlight,
    int maxLength = RequestMessageInput.defaultMax,
  }) =>
      showDialog<String>(
        context: context,
        barrierColor: PopupColors.barrier,
        builder: (_) => _ComposeCard(
          person: person,
          title: title,
          body: body,
          highlight: highlight,
          hint: hint,
          sendLabel: sendLabel,
          closeLabel: closeLabel,
          maxLength: maxLength,
        ),
      );

  /// 검은 버튼이면 `true`, 흰 버튼이면 `false`, **바깥·뒤로 가기면 `null`**.
  ///
  /// 🚨 흰 버튼이 [거절]인 팝업(친구 수락)은 `false`만 거절로 다룰 것 — 바깥을 잘못 눌러
  /// 거절되면 안 된다.
  static Future<bool?> incoming(
    BuildContext context, {
    required PopupPerson person,
    required String title,
    required String body,
    required String message,
    required String acceptLabel,
    required String declineLabel,
    String? highlight,
  }) =>
      showDialog<bool>(
        context: context,
        barrierColor: PopupColors.barrier,
        builder: (ctx) => _PersonCard(
          person: person,
          title: title,
          body: body,
          highlight: highlight,
          messageBox: Builder(
            builder: (context) => _FitText(
              TextSpan(text: message, style: _messageStyle(context)),
              minScale: 0.5,
            ),
          ),
          black: PopupButton.black(
            label: acceptLabel,
            onTap: () => Navigator.of(ctx).pop(true),
          ),
          white: PopupButton.white(
            label: declineLabel,
            onTap: () => Navigator.of(ctx).pop(false),
          ),
        ),
      );

  static TextStyle _messageStyle(BuildContext context) => TextStyle(
        color: PopupColors.message,
        fontSize: DesignCanvas.px(context, 55),
        height: 1.2,
      );
}

class _ComposeCard extends StatefulWidget {
  const _ComposeCard({
    required this.person,
    required this.title,
    required this.body,
    required this.highlight,
    required this.hint,
    required this.sendLabel,
    required this.closeLabel,
    required this.maxLength,
  });

  final PopupPerson person;
  final String title;
  final String body;
  final String? highlight;
  final String hint;
  final String sendLabel;
  final String closeLabel;
  final int maxLength;

  @override
  State<_ComposeCard> createState() => _ComposeCardState();
}

class _ComposeCardState extends State<_ComposeCard> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    double px(double v) => DesignCanvas.px(context, v);
    final style = PersonPopup._messageStyle(context);
    return _PersonCard(
      person: widget.person,
      title: widget.title,
      body: widget.body,
      highlight: widget.highlight,
      messageBox: Stack(
        children: [
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            // 두 줄이 보이고, 더 길면 칸 안에서만 올라간다(아래 줄은 남은 글자 수 자리).
            bottom: px(56),
            child: TextField(
              controller: _controller,
              // `maxLength`는 글자 모양 단위라 서버(코드포인트)와 어긋난다 — 규칙으로 막는다.
              inputFormatters: RequestMessageInput.formatters(widget.maxLength),
              keyboardType: TextInputType.text,
              textInputAction: TextInputAction.done,
              maxLines: null,
              expands: true,
              textAlignVertical: TextAlignVertical.top,
              cursorColor: PopupColors.accent,
              style: style,
              decoration: InputDecoration(
                isCollapsed: true,
                filled: false,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                hintText: widget.hint,
                hintStyle: style,
                hintMaxLines: 2,
              ),
            ),
          ),
          // 시안의 `100` — 아직 안 썼을 때의 **남은** 글자 수.
          Positioned(
            right: 0,
            bottom: px(10),
            child: ValueListenableBuilder<TextEditingValue>(
              valueListenable: _controller,
              builder: (_, value, _) => Text(
                '${widget.maxLength - RequestMessageInput.length(value.text)}',
                style: TextStyle(
                  color: PopupColors.counter,
                  fontSize: px(42),
                  fontWeight: FontWeight.w700,
                  height: 1.0,
                ),
              ),
            ),
          ),
        ],
      ),
      black: PopupButton.black(
        label: widget.sendLabel,
        onTap: () => Navigator.of(context).pop(_controller.text.trim()),
      ),
      white: PopupButton.white(
        label: widget.closeLabel,
        onTap: () => Navigator.of(context).pop(),
      ),
    );
  }
}

/// 네 팝업의 골격. 자리는 전부 **카드 왼쪽 위(79, 562) 기준**이다.
class _PersonCard extends StatelessWidget {
  const _PersonCard({
    required this.person,
    required this.title,
    required this.body,
    required this.highlight,
    required this.messageBox,
    required this.black,
    required this.white,
  });

  final PopupPerson person;
  final String title;
  final String body;
  final String? highlight;
  final Widget messageBox;
  final Widget black;
  final Widget white;

  static const double _w = PopupFrame.width;
  static const double _h = 1892;
  static const double _bottomGap = 186;

  /// 검은 버튼 아랫변(2118)에서 카드 아랫변까지.
  static const double _belowBlack = _h - (2118 - 562);

  @override
  Widget build(BuildContext context) {
    double px(double v) => DesignCanvas.px(context, v);

    Widget at(double top, double height, Widget child, {double side = 70}) =>
        Positioned(
          left: px(side),
          right: px(side),
          top: px(top),
          height: px(height),
          child: child,
        );
    // 한 줄짜리 글 — 길면 글만 줄인다.
    Widget line(String text, double size, Color color, {FontWeight? weight}) =>
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            text,
            maxLines: 1,
            style: TextStyle(
              color: color,
              fontSize: px(size),
              fontWeight: weight,
              height: 1.2,
            ),
          ),
        );

    final card = SizedBox(
      key: PersonPopup.cardKey,
      width: px(_w),
      height: px(_h),
      child: Stack(
        children: [
          const Positioned.fill(child: PopupFrame(height: _h)),
          at(105, 100, line(title, 78, PopupColors.title, weight: FontWeight.w700)),
          Positioned(
            left: px(289),
            top: px(248),
            width: px(350),
            height: px(356),
            child: _Face(person: person),
          ),
          at(
            610,
            90,
            line(
              person.age == null ? person.nickname : '${person.nickname} ${person.age}',
              70,
              PopupColors.name,
              weight: FontWeight.w700,
            ),
          ),
          if (person.region != null)
            at(708, 76, line(person.region!, 60, PopupColors.title)),
          Positioned(
            left: px(109),
            right: px(80),
            top: px(862),
            height: px(150),
            child: _FitText(_bodySpan(px), minScale: 0.6),
          ),
          Positioned(
            left: px(51),
            top: px(1056),
            width: px(838),
            height: px(252),
            child: Image.asset(
              'assets/images/scene_popup/button_friend_message.png',
              fit: BoxFit.fill,
            ),
          ),
          Positioned(
            left: px(116),
            top: px(1098),
            width: px(728),
            height: px(184),
            child: messageBox,
          ),
          Positioned(left: px(86), top: px(1417), child: black),
          Positioned(left: px(86), top: px(1618), child: white),
        ],
      ),
    );

    return LayoutBuilder(
      builder: (context, box) {
        final gap = px(_bottomGap);
        final topRoom = MediaQuery.paddingOf(context).top + px(20);
        // 화면 분할처럼 창이 낮으면 통째로 줄인다(스크롤은 두지 않는다 — 고정 화면 규칙).
        final k = math.min(1.0, math.max(0.1, (box.maxHeight - gap - topRoom) / px(_h)));
        // 자판이 올라오면 **검은 버튼까지 보이도록** 카드를 올린다. 위로는 화면 밖에 나가지 않는 만큼만.
        final keyboard = MediaQuery.viewInsetsOf(context).bottom;
        final lift = math.max(0.0, keyboard + px(30) - (gap + px(_belowBlack) * k));
        final room = math.max(0.0, box.maxHeight - gap - px(_h) * k - topRoom);
        return AnimatedPadding(
          duration: const Duration(milliseconds: 120),
          padding: EdgeInsets.only(bottom: gap + math.min(lift, room)),
          child: Align(
            alignment: Alignment.bottomCenter,
            child: SizedBox(
              width: px(_w) * k,
              height: px(_h) * k,
              child: FittedBox(
                child: Material(type: MaterialType.transparency, child: card),
              ),
            ),
          ),
        );
      },
    );
  }

  TextSpan _bodySpan(double Function(double) px) {
    final style = TextStyle(color: PopupColors.message, fontSize: px(65), height: 1.1);
    // 낱말 중간에서 줄이 바뀌지 않게 — 강조할 이름도 같은 꼴로 바꿔야 찾을 수 있다.
    final text = keepKoreanWords(body);
    final mark = highlight == null ? null : keepKoreanWords(highlight!);
    final i = mark == null || mark.isEmpty ? -1 : text.indexOf(mark);
    if (i < 0) return TextSpan(text: text, style: style);
    return TextSpan(
      style: style,
      children: [
        TextSpan(text: text.substring(0, i)),
        TextSpan(text: mark, style: const TextStyle(color: PopupColors.accent)),
        TextSpan(text: text.substring(i + mark!.length)),
      ],
    );
  }
}

/// 얼굴 동그라미. 사진이 없으면 성별 그림.
///
/// 📌 전달본 `frame_face_area.png`에는 **여자 얼굴**이 그려져 있다. 남자판이 안 와서
/// 가입 STEP 1의 남자 버튼 그림을 동그랗게 잘라 쓴다 — 남자판이 오면 그걸로 바꾼다.
class _Face extends StatelessWidget {
  const _Face({required this.person});

  final PopupPerson person;

  @override
  Widget build(BuildContext context) {
    final empty = person.female
        ? Image.asset('assets/images/scene_popup/frame_face_area.png', fit: BoxFit.fill)
        : ClipOval(
            child: Transform.scale(
              scale: 1.12, // 버튼 테두리를 동그라미 밖으로 밀어낸다.
              child: Image.asset(
                'assets/images/scene_login/step1/button_male_unselect.png',
                fit: BoxFit.cover,
              ),
            ),
          );
    final url = person.photoUrl;
    if (url == null) return empty;
    return ClipOval(child: AuthedImage(url: url, fallback: empty));
  }
}

/// 칸에 다 들어갈 때까지 **글자만 줄이는** 글. 줄은 줄인 크기로 다시 나눈다.
/// 가장 작은 크기([minScale])로도 안 들어가면 끝을 …로 자른다.
class _FitText extends StatelessWidget {
  const _FitText(this.span, {required this.minScale});

  final TextSpan span;
  final double minScale;

  @override
  Widget build(BuildContext context) {
    final base = MediaQuery.textScalerOf(context);
    // 🚨 그릴 때 덧씌워지는 글꼴·자간까지 넣고 재야 한다 — 빼고 재면 "들어간다"고 보고 끝을 …로 자른다.
    final measured = TextSpan(
      style: DefaultTextStyle.of(context).style,
      children: [span],
    );
    final locale = Localizations.maybeLocaleOf(context);
    return LayoutBuilder(
      builder: (context, box) {
        final line = (span.style?.fontSize ?? 14) * (span.style?.height ?? 1.2);
        var k = 1.0;
        while (k > minScale) {
          final p = TextPainter(
            text: measured,
            locale: locale,
            textDirection: Directionality.of(context),
            textScaler: TextScaler.linear(base.scale(1) * k),
          )..layout(maxWidth: box.maxWidth);
          final fits = p.height <= box.maxHeight;
          p.dispose();
          if (fits) break;
          k = math.max(minScale, k - 0.05);
        }
        final scale = base.scale(1) * k;
        return Text.rich(
          span,
          textScaler: TextScaler.linear(scale),
          maxLines: math.max(1, (box.maxHeight / (line * scale)).floor()),
          overflow: TextOverflow.ellipsis,
        );
      },
    );
  }
}

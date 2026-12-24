import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project_chat/app/theme/app_theme.dart';
import 'package:project_chat/features/auth/presentation/providers/session_provider.dart';
import 'package:project_chat/features/onboarding/presentation/screens/birth_date_step_screen.dart';
import 'package:project_chat/features/onboarding/presentation/screens/intro_step_screen.dart';
import 'package:project_chat/features/onboarding/presentation/screens/residence_step_screen.dart';
import 'package:project_chat/l10n/app_localizations.dart';
import 'package:project_chat/core/util/korean_wrap.dart';

class _Session extends SessionController {
  @override
  SessionState build() => const SessionState(status: SessionStatus.onboarding);
}

/// 가입 STEP 2 · 3 · 6 — `수정사항/20261224` `<프로필 생성>`.
void main() {
  setUpAll(() async {
    for (final (family, file) in [
      ('AppKo', 'NotoSansKR'),
      ('AppJa', 'NotoSansJP'),
    ]) {
      final bytes = File('assets/fonts/$file.ttf').readAsBytesSync();
      await (FontLoader(
        family,
      )..addFont(Future.value(ByteData.sublistView(bytes)))).load();
    }
  });

  const ratio = 2.625;

  Future<void> open(WidgetTester t, Widget screen, {String lang = 'ko'}) async {
    t.view.physicalSize = const Size(1080, 2640);
    t.view.devicePixelRatio = ratio;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        overrides: [sessionProvider.overrideWith(_Session.new)],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          locale: Locale(lang),
          theme: AppTheme.darkFor(lang),
          localizationsDelegates: L10n.localizationsDelegates,
          supportedLocales: L10n.supportedLocales,
          home: screen,
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  /// 눈으로 볼 때: POPUP_SHOT=<폴더> flutter test --update-goldens …
  Future<void> shot(WidgetTester t, String name) async {
    final dir = Platform.environment['POPUP_SHOT'];
    if (dir == null) return;
    await t.runAsync(() async {
      for (final e in find.byType(Image).evaluate()) {
        await precacheImage((e.widget as Image).image, e);
      }
    });
    await t.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile(Uri.file('$dir/$name.png')),
    );
  }

  testWidgets('생년월일 — 빈칸으로 시작하고, 숫자 칸을 누르면 다 지워진다', (t) async {
    await open(t, const BirthDateStepScreen());
    String digits() =>
        t.widget<TextField>(find.byType(TextField)).controller!.text;

    expect(digits(), isEmpty);
    await shot(t, 'birth_ko');

    const tapAt = Offset(540 / ratio, 1300 / ratio);
    for (final typed in ['19980', '19980214']) {
      await t.enterText(find.byType(TextField), typed);
      await t.pump();
      expect(digits(), typed);
      await t.tapAt(tapAt);
      await t.pump();
      expect(digits(), isEmpty, reason: '$typed 에서 누름');
    }
  });

  testWidgets('거주 — 국가도 "선택해 주세요"로 시작, 국가 없이 다음 줄을 누르면 이유를 말한다', (t) async {
    for (final lang in ['ko', 'ja']) {
      await open(t, ResidenceStepScreen(key: ValueKey(lang)), lang: lang);
      final l10n = await L10n.delegate.load(Locale(lang));
      expect(find.text(l10n.onboardingResidencePick), findsNWidgets(3));
      await shot(t, 'residence_$lang');

      for (final row in [
        l10n.onboardingResidenceRegion,
        l10n.onboardingResidenceDetail,
      ]) {
        await t.tap(find.text(row));
        await t.pumpAndSettle();
        expect(
          find.text(keepKoreanWords(l10n.onboardingMsgCountry)),
          findsOneWidget,
        );
        Navigator.of(t.element(find.byType(ResidenceStepScreen))).pop();
        await t.pumpAndSettle();
      }
    }
  });

  testWidgets('자기소개 — 안내는 한 줄, 쓰는 글과 같은 크기 그대로 보인다', (t) async {
    for (final lang in ['ko', 'ja']) {
      await open(t, IntroStepScreen(key: ValueKey(lang)), lang: lang);
      final l10n = await L10n.delegate.load(Locale(lang));
      final hint = find.text(l10n.onboardingIntroHint);
      expect(hint, findsOneWidget);
      final field = t.widget<TextField>(find.byType(TextField));
      expect(t.widget<Text>(hint).style!.fontSize, field.style!.fontSize);
      // 폭이 모자라 줄어들면(FittedBox) 크기가 달라 보인다 — 줄지 않아야 한다.
      final natural = t.renderObject<RenderBox>(hint).size.width;
      expect(t.getRect(hint).width, closeTo(natural, 0.01), reason: lang);
      await shot(t, 'intro_$lang');

      await t.enterText(find.byType(TextField), 'ㅎ');
      await t.pump();
      expect(hint, findsNothing);
    }
  });
}

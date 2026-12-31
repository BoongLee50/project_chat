import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project_chat/app/theme/app_theme.dart';
import 'package:project_chat/core/util/korean_wrap.dart';
import 'package:project_chat/features/auth/presentation/providers/session_provider.dart';
import 'package:project_chat/features/onboarding/presentation/screens/interest_step_screen.dart';
import 'package:project_chat/features/profile/data/models/me_profile.dart';
import 'package:project_chat/l10n/app_localizations.dart';

class _Session extends SessionController {
  _Session(this.interests);
  final List<String> interests;

  @override
  SessionState build() => SessionState(
    status: SessionStatus.onboarding,
    profile: MeProfile(id: 'me', interests: interests),
  );
}

/// 관심사 — 가입 STEP 4와 프로필 [관심사 편집](기획서 261228 · 사용자 2026-12-31).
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

  Future<void> open(
    WidgetTester t, {
    required bool edit,
    String lang = 'ko',
    double height = 2640,
    List<String> picked = const [],
  }) async {
    t.view.physicalSize = Size(1080, height);
    t.view.devicePixelRatio = ratio;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        overrides: [sessionProvider.overrideWith(() => _Session(picked))],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          locale: Locale(lang),
          theme: AppTheme.darkFor(lang),
          localizationsDelegates: L10n.localizationsDelegates,
          supportedLocales: L10n.supportedLocales,
          home: InterestStepScreen(edit: edit),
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

  final list = find.byType(SingleChildScrollView);
  Finder inList(Finder f) => find.descendant(of: list, matching: f);

  /// 위 세 칸에 있는 글(목록 밖의 칩, 왼쪽부터). 빈 칸은 ''.
  List<String> slots(WidgetTester t) {
    final listed = inList(find.byType(InterestChip)).evaluate().toSet();
    return [
      for (final e in find.byType(InterestChip).evaluate())
        if (!listed.contains(e)) (e.widget as InterestChip).label,
    ];
  }

  /// 위 세 칸의 진하기(칩, 말풍선) — 1이면 활성.
  List<(double, double)> shades(WidgetTester t, L10n l10n) {
    double of(Finder f) => t
        .widgetList<Opacity>(
          find.ancestor(of: f, matching: find.byType(Opacity)),
        )
        .fold(1.0, (a, o) => a * o.opacity);
    final listed = inList(find.byType(InterestChip)).evaluate().toSet();
    final top = [
      for (final e in find.byType(InterestChip).evaluate())
        if (!listed.contains(e)) e,
    ];
    return [
      for (var i = 0; i < 3; i++)
        (
          of(find.byElementPredicate((e) => e == top[i])),
          of(find.text(l10n.onboardingInterestSlot(i + 1))),
        ),
    ];
  }

  for (final edit in [false, true]) {
    final name = edit ? '편집' : '가입';
    final at = edit ? InterestLayout.edit : InterestLayout.step;

    testWidgets('$name — 고른 것이 위 세 칸에 순서대로, 누르면 해제된다', (t) async {
      await open(t, edit: edit);
      expect(slots(t), ['', '', '']);
      final l10n = await L10n.delegate.load(const Locale('ko'));
      // 안 고른 칸은 말풍선까지 비활성(흐림), 고르면 그 칸만 켜진다(수정사항 20261231).
      const off = (InterestLayout.offOpacity, InterestLayout.offOpacity);
      const on = (1.0, 1.0);
      expect(shades(t, l10n), [off, off, off]);
      await shot(t, '${edit ? 'edit' : 'step'}_ko_none');
      await t.tap(inList(find.text('산책')));
      await t.pumpAndSettle();
      expect(shades(t, l10n), [on, off, off]);
      await shot(t, '${edit ? 'edit' : 'step'}_ko_one');
      await t.tap(inList(find.text('산책')));
      await t.pumpAndSettle();
      expect(shades(t, l10n), [off, off, off]);

      for (final label in ['산책', '해외여행', '드라이브']) {
        await t.tap(inList(find.text(label)));
        await t.pumpAndSettle();
      }
      expect(slots(t), ['산책', '해외여행', '드라이브']);

      // 넷째는 이유를 말하고 안 들어간다.
      await t.tap(inList(find.text('캠핑')));
      await t.pumpAndSettle();
      expect(
        find.text(keepKoreanWords(l10n.onboardingMsgInterestMax(3))),
        findsOneWidget,
      );
      Navigator.of(t.element(find.byType(InterestStepScreen))).pop();
      await t.pumpAndSettle();
      expect(slots(t), ['산책', '해외여행', '드라이브']);

      // 첫 칸을 누르면 빠지고 뒤가 당겨진다.
      await t.tapAt(Offset((95 + 130) / ratio, (at.chip + 57) / ratio));
      await t.pumpAndSettle();
      expect(slots(t), ['해외여행', '드라이브', '']);
    });

    testWidgets('$name — 스크롤 칸은 가로줄 바로 밑부터, 위는 안 움직인다', (t) async {
      for (final lang in ['ko', 'ja']) {
        for (final height in [2640.0, 2400.0, 1920.0]) {
          await open(
            t,
            edit: edit,
            lang: lang,
            height: height,
            picked: ['INT001', 'INT007', 'INT039'],
          );
          if (!edit) {
            for (final i in [0, 1]) {
              await t.tap(inList(find.byType(InterestChip)).at(i));
            }
            await t.pumpAndSettle();
          }
          final key = '${edit ? 'edit' : 'step'}_${lang}_${height.toInt()}';
          expect(t.takeException(), isNull, reason: key);
          expect(
            t.getRect(list).top * ratio,
            closeTo(at.line + InterestLayout.lineHeight, 0.6),
            reason: key,
          );
          await shot(t, '${key}_top');

          final l10n = await L10n.delegate.load(Locale(lang));
          final fixed = [
            for (var n = 1; n <= 3; n++)
              find.text(l10n.onboardingInterestSlot(n)),
            find.text(l10n.onboardingInterestQuestion(3)),
          ];
          final before = [for (final f in fixed) t.getRect(f)];
          await t.drag(list, const Offset(0, -5000));
          await t.pumpAndSettle();
          expect([for (final f in fixed) t.getRect(f)], before, reason: key);
          // 끝까지 내리면 마지막 칩이 칸 안에 다 보인다.
          expect(
            t.getRect(inList(find.byType(InterestChip)).last).bottom,
            lessThan(t.getRect(list).bottom),
            reason: key,
          );
          await shot(t, '${key}_end');
        }
      }
    });
  }
}

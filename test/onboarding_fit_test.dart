import 'package:flutter_test/flutter_test.dart';
import 'package:project_chat/features/onboarding/presentation/widgets/onboarding_frame.dart';

/// 온보딩 판이 짧은 폰에서 넘칠 때(STEP 6·7 — 시안 2640 기준) 먼저 버튼 아래 여백을 줄이고,
/// 그래도 모자라면 위쪽 판을 같은 비율로 줄이는지(2026-11-28).
void main() {
  test('시안 높이(2640)면 그대로 — 여백 174', () {
    final r = OnboardingFrame.fitFor(
      topHeight: 2205,
      screenHeight: 2640,
      scale: 1,
      minGap: 60,
    );
    expect(r.fit, 1.0);
    expect(r.bottomGap, 174);
  });

  test('조금 짧으면 여백만 줄인다', () {
    final r = OnboardingFrame.fitFor(
      topHeight: 2110,
      screenHeight: 2424,
      scale: 1,
      minGap: 60,
    );
    expect(r.fit, 1.0);
    expect(r.bottomGap, 2424 - 171 - 2110);
  });

  test('여백을 최소로 줄여도 모자라면 위쪽 판을 줄인다', () {
    final r = OnboardingFrame.fitFor(
      topHeight: 2205,
      screenHeight: 2424,
      scale: 1,
      minGap: 60,
    );
    expect(r.bottomGap, 60);
    expect(r.fit, closeTo((2424 - 171 - 60) / 2205, 1e-9));
    expect(r.fit, lessThan(1));
  });

  test('STEP 1~3처럼 짧은 판은 건드리지 않는다', () {
    final r = OnboardingFrame.fitFor(
      topHeight: 1875,
      screenHeight: 2424,
      scale: 1,
      minGap: 60,
    );
    expect(r.fit, 1.0);
    expect(r.bottomGap, 174);
  });
}

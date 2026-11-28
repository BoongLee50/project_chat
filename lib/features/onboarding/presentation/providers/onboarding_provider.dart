import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/api_exception.dart';
import '../../../../core/providers.dart';
import '../../../auth/presentation/providers/session_provider.dart';
import '../../../profile/data/datasources/profile_api.dart';
import '../../../profile/data/models/profile_catalog.dart';

/// 온보딩(가입 정보 입력)에서 모은 값 — 그래픽 소스 `로그인 화면`(2026-11-21 · 11-28).
///
/// [약관 동의] → STEP 1 성별 · 2 생년월일 · 3 거주 국가·지역 · 4 관심사 · 5 닉네임 · 6 자기소개 · 7 프로필 사진
/// (2026-11-28 전달부터 5·6 순서가 바뀌었다). STEP 7에서 `>`를 누르면 [OnboardingController.submitProfile]이 한 번에 저장한다.
/// 자기소개·사진은 **비워도 넘어간다**(사용자 2026-11-28 — 바뀔 수 있다).
class OnboardingForm {
  const OnboardingForm({
    this.termsAgreed = false,
    this.privacyAgreed = false,
    this.marketingAgreed = false,
    this.gender,
    this.birthDate,
    this.country,
    this.region,
    this.place,
    this.interests = const [],
    this.nickname,
    this.intro = '',
    this.photo,
    this.busy = false,
  });

  /// 약관 동의 — 이용약관(필수) · 개인정보 수집·이용(필수) · 광고성 정보 수신(선택). 서버 V34.
  final bool termsAgreed;
  final bool privacyAgreed;
  final bool marketingAgreed;

  /// MALE | FEMALE
  final String? gender;

  /// 생년월일(시각은 버린다).
  final DateTime? birthDate;

  /// 거주 국가 KR | JP — `users.country`가 된다(앱 언어와는 다른 것).
  final String? country;

  /// 거주 지역(2단계) 코드 — `KR01`(서울특별시) · `JP13`(東京都) …
  final String? region;

  /// 세부 지역(3단계) 코드 — `KR01-01`(강남) … 이것이 프로필의 **활동 지역 1곳**으로 저장된다
  /// (사용자 2026-11-28 — 남이 보는 프로필도 나중에 세부 지역까지 보여 준다).
  final String? place;

  /// 관심사 코드(최대 [ProfileCatalog.maxInterests]개, 고른 순서) — 프로필 관심사로 그대로 저장한다.
  final List<String> interests;

  final String? nickname;

  /// 자기소개(최대 [ProfileCatalog.maxIntro]자) — 비어도 된다.
  final String intro;

  /// 프로필 **자유 사진**(미리 보기 큰 칸, `main_photo_key`, 사용자 2026-11-28) —
  /// [사진 수정하기]에서 2:3으로 잘라 낸 PNG. 비어도 된다.
  final Uint8List? photo;

  /// 가입 마무리(STEP 7 `>`) 중.
  final bool busy;

  OnboardingForm copyWith({
    bool? termsAgreed,
    bool? privacyAgreed,
    bool? marketingAgreed,
    String? gender,
    DateTime? birthDate,
    String? country,
    String? region,
    bool clearRegion = false,
    String? place,
    bool clearPlace = false,
    List<String>? interests,
    String? nickname,
    String? intro,
    Uint8List? photo,
    bool clearPhoto = false,
    bool? busy,
  }) => OnboardingForm(
    termsAgreed: termsAgreed ?? this.termsAgreed,
    privacyAgreed: privacyAgreed ?? this.privacyAgreed,
    marketingAgreed: marketingAgreed ?? this.marketingAgreed,
    gender: gender ?? this.gender,
    birthDate: birthDate ?? this.birthDate,
    country: country ?? this.country,
    region: clearRegion ? null : (region ?? this.region),
    place: clearPlace ? null : (place ?? this.place),
    interests: interests ?? this.interests,
    nickname: nickname ?? this.nickname,
    intro: intro ?? this.intro,
    photo: clearPhoto ? null : (photo ?? this.photo),
    busy: busy ?? this.busy,
  );
}

class OnboardingController extends Notifier<OnboardingForm> {
  @override
  OnboardingForm build() => const OnboardingForm();

  void setConsents({
    required bool terms,
    required bool privacy,
    required bool marketing,
  }) => state = state.copyWith(
    termsAgreed: terms,
    privacyAgreed: privacy,
    marketingAgreed: marketing,
  );

  void setGender(String gender) => state = state.copyWith(gender: gender);

  void setBirthDate(DateTime date) => state = state.copyWith(birthDate: date);

  /// 나라를 바꾸면 고른 지역·세부 지역은 비운다 — 다른 나라의 지역이 남으면 안 된다.
  void setCountry(String country) {
    final changed = country != state.country;
    state = state.copyWith(
      country: country,
      clearRegion: changed,
      clearPlace: changed,
    );
  }

  /// 지역을 바꾸면 세부 지역은 비운다.
  void setRegion(String region) => state = state.copyWith(
    region: region,
    clearPlace: region != state.region,
  );

  void setPlace(String place) => state = state.copyWith(place: place);

  /// 관심사 한 개를 넣거나 뺀다. 한도는 화면이 먼저 막고 이유를 말한다 — 여기서는 넘치면 무시한다.
  void toggleInterest(String code) {
    final now = state.interests;
    if (now.contains(code)) {
      state = state.copyWith(interests: [...now]..remove(code));
    } else if (now.length < ProfileCatalog.maxInterests) {
      state = state.copyWith(interests: [...now, code]);
    }
  }

  void setNickname(String nickname) =>
      state = state.copyWith(nickname: nickname);

  void setIntro(String intro) => state = state.copyWith(intro: intro);

  void setPhoto(Uint8List? photo) => state = photo == null
      ? state.copyWith(clearPhoto: true)
      : state.copyWith(photo: photo);

  /// 닉네임 검사(서버 판정 — 형식·중복·금지어). 쓸 수 있으면 null, 아니면 그 이유([ApiException]).
  ///
  /// 서버가 `available: false`로만 답하면(이미 쓰는 이름) 중복(`NICKNAME_DUPLICATE`)으로 본다.
  Future<ApiException?> checkNickname(String value) async {
    try {
      final ok = await ref.read(profileApiProvider).isNicknameAvailable(value);
      return ok
          ? null
          : const ApiException(
              statusCode: 409,
              code: 'NICKNAME_DUPLICATE',
              message: '',
            );
    } on ApiException catch (e) {
      return e;
    }
  }

  /// 가입 마무리 — 프로필 생성(약관 동의 포함) → 거주 지역 · 관심사 · 자기소개 · 자유 사진 → 세션 전환.
  ///
  /// ⚠️ 지역·관심사·자기소개·사진은 프로필이 만들어진 **뒤에** 저장한다(`PUT /me/…`). 세션 전환([completeOnboarding])이
  /// 마지막이어야 한다 — 먼저 바꾸면 라우터가 메인으로 넘어가 버린다. 중간에 실패해도 다시 누르면 처음부터 보낸다
  /// (프로필 생성은 같은 닉네임이면 중복 검사를 건너뛰고 덮어쓴다). 실패하면 그 [ApiException], 성공이면 null.
  Future<ApiException?> submitProfile() async {
    final form = state;
    if (form.nickname == null ||
        form.birthDate == null ||
        form.gender == null ||
        form.country == null) {
      return const ApiException(
        statusCode: 400,
        code: 'VALIDATION_FAILED',
        message: '',
      );
    }

    state = state.copyWith(busy: true);
    try {
      final api = ref.read(profileApiProvider);
      await api.createProfile(
        nickname: form.nickname!,
        birthDate: form.birthDate!,
        gender: form.gender!,
        country: form.country!,
        termsAgreed: form.termsAgreed,
        privacyAgreed: form.privacyAgreed,
        marketingAgreed: form.marketingAgreed,
      );
      if (form.place != null) await api.updateRegions([form.place!]);
      if (form.interests.isNotEmpty) await api.updateInterests(form.interests);
      final intro = form.intro.trim();
      if (intro.isNotEmpty) await api.updateIntro(intro);
      if (form.photo != null) {
        await api.uploadProfilePhoto(
          bytes: form.photo!,
          slot: ProfilePhotoSlot.main,
          contentType: 'image/png',
        );
      }
      await ref.read(sessionProvider.notifier).completeOnboarding();
      state = const OnboardingForm();
      return null;
    } on ApiException catch (e) {
      state = state.copyWith(busy: false);
      return e;
    }
  }
}

final onboardingProvider =
    NotifierProvider<OnboardingController, OnboardingForm>(
      OnboardingController.new,
    );

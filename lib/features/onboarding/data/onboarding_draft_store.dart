import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';

import '../presentation/providers/onboarding_provider.dart';

/// 가입 중이던 단계·값을 기기에 이어 둔다 — 기획서 261128 2-2 *"프로필 작성이 완료되지 않은 상태에서 접속할 경우는
/// 작성 중인 단계를 출력한다"*(2026-11-28).
///
/// 앱 전용 폴더에 JSON 하나(`onboarding_draft.json`) + 사진 한 장(`onboarding_photo.png`).
/// **계정(user id)으로 묶는다** — 다른 계정으로 들어오면 읽지 않는다. 가입을 마치면 지운다.
/// 실패해도 가입은 계속된다(이어 두기는 덤이다) — 그래서 여기 오류는 삼킨다.
class OnboardingDraftStore {
  const OnboardingDraftStore();

  static const _json = 'onboarding_draft.json';
  static const _photo = 'onboarding_photo.png';

  Future<Directory> _dir() => getApplicationSupportDirectory();

  /// 지금 단계([route])와 값을 적어 둔다.
  Future<void> save(String userId, String route, OnboardingForm form) async {
    try {
      final dir = await _dir();
      final photo = File('${dir.path}/$_photo');
      if (form.photo != null) {
        await photo.writeAsBytes(form.photo!, flush: true);
      } else if (await photo.exists()) {
        await photo.delete();
      }
      final data = {
        'userId': userId,
        'route': route,
        'termsAgreed': form.termsAgreed,
        'privacyAgreed': form.privacyAgreed,
        'marketingAgreed': form.marketingAgreed,
        'gender': form.gender,
        'birthDate': form.birthDate?.toIso8601String(),
        'country': form.country,
        'region': form.region,
        'place': form.place,
        'interests': form.interests,
        'nickname': form.nickname,
        'intro': form.intro,
        'hasPhoto': form.photo != null,
      };
      await File('${dir.path}/$_json').writeAsString(jsonEncode(data));
    } catch (_) {}
  }

  /// [userId]의 것이 있으면 (단계, 값), 없으면 null.
  Future<(String, OnboardingForm)?> load(String userId) async {
    try {
      final dir = await _dir();
      final file = File('${dir.path}/$_json');
      if (!await file.exists()) return null;
      final data =
          jsonDecode(await file.readAsString()) as Map<String, dynamic>;
      if (data['userId'] != userId) return null;
      Uint8List? photo;
      if (data['hasPhoto'] == true) {
        final f = File('${dir.path}/$_photo');
        if (await f.exists()) photo = await f.readAsBytes();
      }
      final birth = data['birthDate'] as String?;
      final form = OnboardingForm(
        termsAgreed: data['termsAgreed'] as bool? ?? false,
        privacyAgreed: data['privacyAgreed'] as bool? ?? false,
        marketingAgreed: data['marketingAgreed'] as bool? ?? false,
        gender: data['gender'] as String?,
        birthDate: birth == null ? null : DateTime.tryParse(birth),
        country: data['country'] as String?,
        region: data['region'] as String?,
        place: data['place'] as String?,
        interests: [
          for (final c in data['interests'] as List? ?? const []) c as String,
        ],
        nickname: data['nickname'] as String?,
        intro: data['intro'] as String? ?? '',
        photo: photo,
      );
      return (data['route'] as String, form);
    } catch (_) {
      return null;
    }
  }

  Future<void> clear() async {
    try {
      final dir = await _dir();
      for (final name in [_json, _photo]) {
        final f = File('${dir.path}/$name');
        if (await f.exists()) await f.delete();
      }
    } catch (_) {}
  }
}

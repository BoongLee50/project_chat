import '../../../../core/network/dio_client.dart';
import '../models/me_profile.dart';

/// 온보딩/프로필 REST 호출. (docs/01-protocol-api-spec.md §1.2)
class ProfileApi {
  const ProfileApi(this._client);

  final DioClient _client;

  /// 닉네임을 못 쓰는 이유(쓸 수 있으면 null) — 특수문자·길이·중복·금지어는 서버가 판정한다.
  ///
  /// 서버가 `reason`(ErrorCode 이름: `NICKNAME_FORMAT` · `NICKNAME_DUPLICATE` · `NICKNAME_INVALID`)을 함께 준다(2026-11-28).
  /// 옛 서버처럼 이유 없이 `available: false`면 중복으로 본다.
  Future<String?> nicknameUnavailableReason(String value) async {
    final data = Map<String, dynamic>.from(
      await _client.get('/profile/nickname:check', query: {'value': value})
          as Map,
    );
    if (data['available'] as bool? ?? false) return null;
    return data['reason'] as String? ?? 'NICKNAME_DUPLICATE';
  }

  /// 프로필 생성(온보딩 완료).
  ///
  /// 나이는 **생년월일**(연·월·일)로 보낸다 — 서버가 만 나이(생일까지)로 18세를 검사하고
  /// `birth_year`도 함께 채운다(V33, 온보딩 STEP 2).
  Future<void> createProfile({
    required String nickname,
    required DateTime birthDate,
    required String gender,
    required String country,
    bool? termsAgreed,
    bool? privacyAgreed,
    bool? marketingAgreed,
  }) async {
    String two(int v) => v.toString().padLeft(2, '0');
    await _client.post(
      '/profile',
      body: {
        'nickname': nickname,
        'birthDate':
            '${birthDate.year}-${two(birthDate.month)}-${two(birthDate.day)}',
        'gender': gender,
        'country': country,
        // 약관 동의(V34) — 로그인 다음 [약관 동의] 화면의 세 칸.
        'termsAgreed': ?termsAgreed,
        'privacyAgreed': ?privacyAgreed,
        'marketingAgreed': ?marketingAgreed,
      },
    );
  }

  /// 내 프로필 조회.
  Future<MeProfile> me() async {
    final data = await _client.get('/me');
    return MeProfile.fromJson(Map<String, dynamic>.from(data as Map));
  }

  /// 프로필 사진 교체: 업로드 URL 발급 → 바이트 직접 전송 → 등록.
  ///
  /// 포스트 사진(`PostApi.uploadPhoto`)과 **같은 3단 흐름**이다(docs/01 §1.2).
  /// 다만 프로필 사진은 칸마다 **1장을 갈아끼우는 것**이라 등록이 PUT이고,
  /// 서버가 등록 시점에 이전 사진을 스토리지에서 지운다.
  ///
  /// 칸은 둘이다(기획서 261002 8-1) — [slot]이 얼굴 사진이면 `/me/profile-photo`,
  /// 자유 사진이면 `/me/profile-main-photo`에 등록한다. 업로드 URL은 함께 쓴다.
  Future<void> uploadProfilePhoto({
    required List<int> bytes,
    ProfilePhotoSlot slot = ProfilePhotoSlot.face,
    String contentType = 'image/jpeg',
  }) async {
    final issued = await _client.post(
      '/me/profile-photo:upload-url',
      query: {'contentType': contentType},
    );
    final map = Map<String, dynamic>.from(issued as Map);

    await _client.putBytes(
      map['uploadUrl'] as String,
      bytes: bytes,
      contentType: contentType,
    );

    await _client.put(slot.path, body: {'storageKey': map['storageKey']});
  }

  /// 프로필 사진 제거.
  ///
  /// 등록과 **같은 엔드포인트**에 `storageKey: null`을 보낸다(docs/01 §1.2).
  /// 서버가 photo_key를 비우고 이전 파일을 스토리지에서 지운다.
  Future<void> deleteProfilePhoto([
    ProfilePhotoSlot slot = ProfilePhotoSlot.face,
  ]) => _client.put(slot.path, body: {'storageKey': null});

  /// 관심사 교체(최대 3). 서버가 전체를 덮어쓰므로 **선택된 전체 목록**을 보낸다.
  Future<void> updateInterests(List<String> codes) =>
      _client.put('/me/interests', body: {'codes': codes});

  /// 자기소개(최대 300자, 띄어쓰기 포함). 빈 문자열을 보내면 지워진다.
  Future<void> updateIntro(String intro) =>
      _client.put('/me/intro', body: {'intro': intro});

  /// 활동 지역 교체(최대 1). 관심사와 같은 전체 교체 방식.
  Future<void> updateRegions(List<String> codes) =>
      _client.put('/me/regions', body: {'codes': codes});

  /// 닉네임 변경(새 프로필 UI, 2026-12-07) — 가입 때와 같은 규칙. 못 바꾸면 `ApiException`(코드 = 이유).
  Future<void> updateNickname(String nickname) =>
      _client.put('/me/nickname', body: {'nickname': nickname});

  /// 거주 국가 + 세부 지역 한 곳을 함께 바꾼다(새 프로필 UI [거주 지역 수정], 2026-12-07).
  Future<void> updateResidence({
    required String country,
    required String code,
  }) => _client.put('/me/residence', body: {'country': country, 'code': code});
}

/// 프로필 사진 두 칸(기획서 261002 8-1).
enum ProfilePhotoSlot {
  /// 얼굴 사진 — 친구·대화 목록 같은 간략한 목록에 쓰인다.
  face('/me/profile-photo'),

  /// 자유 사진 — [미리 보기]·[프로필 보기]의 큰 메인 사진.
  main('/me/profile-main-photo');

  const ProfilePhotoSlot(this.path);

  final String path;
}

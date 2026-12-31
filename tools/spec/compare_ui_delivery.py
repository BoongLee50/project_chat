# -*- coding: utf-8 -*-
"""그래픽 전달본(Plan_Chat/그래픽 소스 — 2026-11-14까지는 Plan_Chat/UI)과 저장소 에셋을 **같은 이름끼리** 맞대 본다.

🚨 "그 해시가 에셋 어딘가에 있나"로는 부족하다. 기획은 **같은 이름으로 내용만 살짝 바꿔**
다시 보내기도 한다 — 그럴 때는 **그 이름의 파일이 같은가**를 봐야 잡힌다.

사용법:
    python tools/spec/compare_ui_delivery.py                 # 기본 경로
    python tools/spec/compare_ui_delivery.py                             # 기본값 = 달빛톡 드라이브의 그래픽 소스

전달본 → 저장소 이름 규칙(docs/08 §0, docs/14 §2):
  - 폴더:  Scene_Post → scene_post,  "Talk List" → talk_list  (소문자 · 공백은 밑줄)
  - 파일:  `*_jap.png`·`*_jp.png` → 같은 폴더의 `ja/*.png`(UI 언어 변형) ·  `*_kor.png`·`*_kr.png` → 접미사를 뗀 원문
           · 파일명의 공백은 밑줄(`frame_post_album Pass.png` → `frame_post_album_pass.png`)
  - ⚠️ `icon_flag_kor/jap`·`filtering_nation_kor/jap`·`icon_sflag_*`·`icon_mflag_*`·`icon_mmflag_*`(달빛 한마디)은
    **언어가 아니라 나라**라서 이름 그대로 둔다(둘 다 항상 필요하다).
  - 시안(좌표·참고 그림)은 에셋이 아니라서 보지 않는다 — 예전엔 `Example/` 폴더, 2026-11부터는 **한글 파일명**(is_mockup).

결과 네 가지:
  같음            — 그대로 적용돼 있다
  🔴 이름 같고 다름 — 기획이 같은 이름으로 바꿔 보낸 것. 규격·바뀐 영역을 함께 보여 준다
  🆕 저장소에 없음  — 아직 안 들인 새 그림
  (저장소에만 있음) — 전달본에서 빠졌거나 이름이 바뀐 것
"""
import hashlib
import io
import os
import sys

try:
    from PIL import Image, ImageChops
except ImportError:  # 픽셀 비교 없이도 해시 대조는 된다
    Image = None

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
ASSETS = os.path.join(ROOT, 'assets', 'images')
# 2026-11-28부터 기획 자료 정본은 구글 드라이브 "달빛톡" 폴더(데스크톱 앱) — D:/Plan_Chat은 지웠다.
DEFAULT_UI = 'G:/.shortcut-targets-by-id/16J-v7zLfufEWJm6ywqeqlbo6QMvFoEE4/달빛톡/그래픽 소스'

# 🚨 2026-11-15부터 전달 폴더가 `Plan_Chat/그래픽 소스/`로 바뀌었다 — 폴더 이름이 **한글**이다.
# 한글은 소문자·밑줄 규칙으로 저장소 경로가 안 나오므로 **여기서 짝을 지어 준다**(저장소 쪽은 예전 `scene_*` 그대로).
# 표에 없는 폴더는 예전 규칙(소문자·공백→밑줄)으로 떨어지고 `⚠️ 짝 없음`으로 표시된다 — 새 폴더가 오면 여기에 한 줄.
KOREAN_DIRS = {
    # 공용 확인 팝업(2026-11-28) — 모든 화면이 쓴다(ConfirmDialog)
    '팝업창': 'scene_popup',
    # 2026-12-02 `팝업창`이 팝업별 하위 폴더로 나뉘었다 — 공용 확인 팝업은 `사진 삭제 팝업`.
    '팝업창/사진 삭제 팝업': 'scene_popup',
    # 2026-12-09 `확인 메세지 팝업` — 같은 카드·버튼 사본 + 양식 시안(제목 없는 [확인] 한 버튼, 짧은 카드).
    '팝업창/확인 메세지 팝업': 'scene_popup',
    # `포스트 앨범 등록 팝업`은 시안뿐(2026-12-02) — 그림이 오면 여기로(포스트 세션이 정함, 12-07)
    '팝업창/포스트 앨범 등록 팝업': 'scene_popup/album_register',
    # 2026-12-16 흰 팝업 여덟 — 카드·버튼은 공용 사본, 얼굴·메시지 칸은 네 폴더가 같은 파일(PersonPopup)
    '팝업창/친구 신청 팝업': 'scene_popup',
    '팝업창/친구 수락 팝업': 'scene_popup',
    '팝업창/대화 신청 팝업': 'scene_popup',
    '팝업창/대화 요청 수락 팝업': 'scene_popup',
    '팝업창/대화 신청 발송 확인 팝업': 'scene_popup',
    '팝업창/사용자 신고 팝업': 'scene_popup',
    '팝업창/사용자 차단 팝업': 'scene_popup',
    '팝업창/대화방 나가기 팝업': 'scene_popup',
    '포스트 화면': 'scene_post',
    # 2026-12-01 `포스트 화면`이 화면별 하위 폴더로 나뉘었다 — 메인은 예전 그대로 `scene_post`.
    '포스트 화면/포스트 메인 화면': 'scene_post',
    # 앨범 화면 셋(2026-12-02) — 포스트 세션이 정함(12-07). 편집·추가 방식은 아직 시안뿐.
    '포스트 화면/포스트 앨범 화면': 'scene_post/album',
    '포스트 화면/포스트 앨범 사진 편집': 'scene_post/album_edit',
    '포스트 화면/사진 추가 방식 선택 화면': 'scene_post/add_method',
    '달빛가든 화면': 'scene_garden',
    '대화방 화면': 'scene_talk', '대화방 화면/대화 목록': 'scene_talk/talk_list',
    '대화방 화면/받은 신청': 'scene_talk/application_received',
    '채팅창': 'scene_chat',
    # 2026-12-16 `채팅창`이 화면별 하위 폴더로 나뉘었다. [프로필 보기]는 프로필 미리보기와 같은 위젯이라 그림도 그 폴더다.
    '채팅창/채팅창 화면': 'scene_chat',
    '채팅창/채팅창_프로필 보기 화면': 'scene_profile/preview',
    '친구방 화면': 'scene_friend', '친구방 화면/친구목록': 'scene_friend/friend_list',
    '친구방 화면/받은 신청': 'scene_friend/application_received',
    # 2026-12-28 새 판 — 두 목록은 같은 그림이라 한 폴더, 상세의 `<`·[프로필]·[원문]·✕·💬는 대화방 것(SHARED)
    '친구방 화면/받은 친구 신청': 'scene_friend/friend_list',
    '친구방 화면/친구목록_친구 포스트 정보': 'scene_friend/friend_list',
    '친구방 화면/받은 친구 신청_친구 신청 포스트 정보': 'scene_friend/application_received',
    '팝업창/친구 요청 거절': 'scene_popup',
    '팝업창/친구 해제': 'scene_popup',
    '프로필 화면': 'scene_profile', '프로필 화면/작성하기': 'scene_profile/create',
    '프로필 화면/미리보기': 'scene_profile/preview',
    # 새 프로필 UI(2026-12-06~07) — 메인 + 편집 화면 여섯. 편집 화면 그림은 거의 온보딩(`scene_login/step*`)과 같아 SHARED로 가리킨다.
    # 옛 `작성하기`·`미리보기` 폴더는 드라이브에서 없어졌다 — `scene_profile/preview`는 [미리 보기]·[프로필 보기]가 아직 쓴다.
    '프로필 화면/1. 프로필 메인 화면': 'scene_profile/main',
    '프로필 화면/2. 프로필_얼굴 사진 편집 화면': 'scene_profile/face_edit',
    '프로필 화면/3. 프로필_닉네임 수정 화면': 'scene_profile/nickname',
    '프로필 화면/4. 프로필_프로필 사진 편집 화면': 'scene_profile/photo_edit',
    '프로필 화면/5. 프로필_자기소개 편집 화면': 'scene_profile/intro',
    '프로필 화면/6. 프로필_관심사 편집 화면': 'scene_profile/interest',
    '프로필 화면/7. 프로필_거주지역 수정 화면': 'scene_profile/residence',
    # 미리보기 기본·상세(2026-12-08~09) — 옛 [미리 보기] 폴더 자리를 그대로 쓴다(남의 [프로필 보기]도 같은 화면).
    '프로필 화면/8. 프로필_미리보기 화면': 'scene_profile/preview',
    '달빛 한마디 화면': 'scene_word', '달빛 한마디 화면/타이틀': 'scene_word/title',
    '달빛 한마디 화면/질문 답글 화면': 'scene_word/reply_register',
    '달빛 한마디 화면/답글 목록 화면': 'scene_word/reply_list',
    '달빛 한마디 화면/답글 상세 화면': 'scene_word/reply_detail',
    # 상점(신버전)은 상점 세션이 **상품 화면 그림을 한 벌로 모아** `scene_shop/item`에 들였다(폴더마다 겹쳐 와서).
    # 프라임 구독 관리 쪽만 `prime_sub/` 아래 화면별로 나뉜다.
    # 로그인(타이틀 · 온보딩 일곱 단계) — 2026-11-21 첫 전달, 프로필 세션.
    '로그인 화면': 'scene_login', '로그인 화면/타이틀 화면': 'scene_login/title',
    '로그인 화면/1. 성별 선택 화면': 'scene_login/step1',
    '로그인 화면/2. 생년월일 작성 화면': 'scene_login/step2',
    '로그인 화면/3. 거주 지역 선택 화면': 'scene_login/step3',
    '로그인 화면/4. 관심사 등록 화면': 'scene_login/step4',
    # 2026-11-28 전달에서 순서가 바뀌었다 — 5 닉네임 · 6 자기소개(예전 이름은 5 자기소개 · 6 닉네임). 약관 동의(0)가 새로 왔다.
    '로그인 화면/0. 이용약관 및 개인정보처리 방침 동의': 'scene_login/terms',
    '로그인 화면/5. 닉네임 등록 화면': 'scene_login/step5',
    '로그인 화면/6. 자기 소개 작성 화면': 'scene_login/step6',
    '로그인 화면/7. 프로필 사진 등록 화면': 'scene_login/step7',
    '상점 화면 (신버전)': 'scene_shop/item',
    '상점 화면 (신버전)/상품별 관리 화면/프라임 구독 관리 화면/프라임 구독 관리': 'scene_shop/prime_sub/sub_manage',
    '상점 화면 (신버전)/상품별 관리 화면/프라임 구독 관리 화면/프라임 구독 해지': 'scene_shop/prime_sub/sub_end',
    '상점 화면 (신버전)/상품별 관리 화면/프라임 구독 관리 화면/프라임 구독 해지 취소': 'scene_shop/prime_sub/sub_end_cancel',
    '상점 화면 (신버전)/상품별 구매 화면/프라임 구독 구매': 'scene_shop/prime_sub/sub_start',
}
# 들이지 않는 폴더 — 구버전 상점은 루나 상점이 폐지되며 신버전으로 대체됐다(기획서 261111).
SKIP_DIRS = ('상점 화면 (구버전)',)
# 들이지 않는 그림 한 장씩 — 전달본엔 계속 오지만 앱이 안 쓴다.
# `달빛가든 화면/button_luna.png`: 루나 폐지(기획서 261111)로 상단 [루나] 버튼이 없어져 저장소에서 지웠다(2026-11-15 가든).
# 🚨 이름이 한글인데 **시안이 아니라 리소스**인 것 — 저장소에는 영문 이름으로 들인다(전달본 경로 → 저장소 파일 이름).
# 화면 전체가 아니라 UI 조각이면 리소스다(2026-11-28 `팝업창` 버튼 틀 둘이 처음 —
# 2026-12-02 판부터는 전달본도 영문 이름 `button_popup_black/white.png`이라 지금은 비어 있다).
KOREAN_NAMED = {
}

# `친구방 화면/받은 신청/icon_next.png`: 셀의 `>` 화살표. 친구 [받은 신청]은 대화방 셀 그대로이고 기획사항(2026-09-19)
#   "뒤로가기 말고는 대화방에는 화살표가 없음!"으로 안 쓴다(`talk_art.dart` 머리 주석). 2026-09-19부터 계속 오던 그림이다(2026-12-07 친구).
#   ⚠️ 같은 그림 `대화방 화면/받은 신청/icon_next.png`는 대화방 세션 몫이라 여기 넣지 않았다.
SKIP_FILES = (
    '달빛가든 화면/button_luna.png',
    '친구방 화면/받은 신청/icon_next.png',
    # 대화방도 같은 셀 `>` — "뒤로가기 말고는 대화방에는 화살표가 없음!"(기획사항 9-19), 안 들인다
    '대화방 화면/받은 신청/icon_next.png',
    '대화방 화면/대화 목록/icon_next.png',  # 새 시안(12-29)의 `>`도 잘못 들어간 것(사용자 12-31)
    # 사진이 들어갈 자리 표시(분홍 네모 1012×1527, 모서리 33) — 앱은 그 크기로 사진을 잘라 그린다(2026-12-17)
    '대화방 화면/받은 신청/frame_chat_photoarea.png',
    # 친구 새 판의 예시 사진(얼굴 · 포스트) — 앱은 서버 사진을 그 크기로 잘라 그린다(2026-12-31)
    '친구방 화면/친구목록/frame_firend_facephoto.png',
    '친구방 화면/받은 친구 신청/frame_firend_facephoto.png',
    '친구방 화면/친구목록_친구 포스트 정보/frame_firendpost_photo.png',
    '친구방 화면/받은 친구 신청_친구 신청 포스트 정보/frame_firendpost_photo.png',
    # 가운데 뜨는 메뉴 판 — 메뉴는 아래 시트로 그린다(`showMenuSheet`, 아이콘은 여기서 잘라 씀)
    '친구방 화면/친구목록_친구 포스트 정보/frame_firendmanage.png',
)
# 다른 폴더로 **새 판이 먼저 와서** 저장소가 앞서 있는 그림의 옛 판(md5). 전달본에 아직 옛 판이 남아 있어도 같은 것으로 센다 —
# 🔴를 보고 옛 그림으로 되돌리지 않게. 그 폴더에 또 다른 그림이 오면 md5가 달라 다시 알려 준다.
OUTDATED = {
    # 흰 바탕 로고 옛 판(한 · 일) — 새 판이 `8. 프로필_미리보기 화면`에 왔는데(2026-12-24)
    # 같은 위젯을 쓰는 `채팅창_프로필 보기 화면` 폴더에는 옛 그림이 남아 있다.
    'e9f86d61830ef08ba5bb9cdcd5906433',
    'a4e2794f55b8a2b24bf5aa6ef507c168',
}
# 상점(신버전)의 짝 없는 하위 폴더는 모두 `scene_shop/item`으로 모은다(위 주석).
FLATTEN_PREFIX = {'상점 화면 (신버전)': 'scene_shop/item'}


def map_korean_dir(rel_dir):
    """한글 전달 폴더 → 저장소 폴더. 짝이 없으면 None."""
    if rel_dir in KOREAN_DIRS:
        return KOREAN_DIRS[rel_dir]
    for prefix, target in FLATTEN_PREFIX.items():
        if rel_dir.startswith(prefix + '/'):
            return target
    return None


def is_mockup(name):
    """시안(좌표값·참고화면)인가 — 2026-11부터 `Example/` 없이 리소스와 섞여 온다.

    **파일명에 한글이 있으면 시안**이다(`…_좌표값.png` · `… 참고화면.png` · `화면 확인 샘플.png`).
    실제 리소스는 영문 이름(`button_*` · `frame_*` · `icon_*` · `title_*` · `back_*`)이다.
    """
    return any('\uac00' <= ch <= '\ud7a3' for ch in name)

# 언어가 아니라 **나라**를 뜻하는 접미사 — ja/로 옮기지 않는다.
# 타이틀 화면의 카카오(한국)·라인(일본) 버튼도 언어판이 아니라 **나라별 버튼**이다(2026-11-21).
COUNTRY_PREFIXES = ('icon_flag_', 'filtering_nation_', 'icon_sflag_', 'icon_mflag_',
                    'icon_mmflag_', 'button_kakao_', 'button_line_')


def dir_name(part):
    return part.lower().replace(' ', '_')


def file_name(name):
    """공백이 든 이름만 **밑줄 + 소문자**로 바꾼다(`frame_post_album Pass` → `_pass`).

    그 밖의 대소문자는 전달본 그대로 둔다(`button_Moonlight`·`Interest_movie`).
    """
    return name.replace(' ', '_').lower() if ' ' in name else name


def target_rel(rel_dir, name):
    """전달 파일(상대 폴더, 이름) → 저장소 상대 경로."""
    folder = map_korean_dir(rel_dir) or '/'.join(dir_name(p) for p in rel_dir.split('/') if p)
    is_country = name.startswith(COUNTRY_PREFIXES)
    # 프로필(Scene_Profile)부터는 접미사가 `_jp`·`_kr`로도 온다 — 뜻은 같다.
    for suffix in ('_jap.png', '_jp.png'):
        if not is_country and name.endswith(suffix):
            return folder + '/ja/' + file_name(name[:-len(suffix)] + '.png')
    for suffix in ('_kor.png', '_kr.png'):
        if not is_country and name.endswith(suffix):
            return folder + '/' + file_name(name[:-len(suffix)] + '.png')
    return folder + '/' + file_name(name)


def md5(path):
    return hashlib.md5(io.open(path, 'rb').read()).hexdigest()


def describe_change(src, dst):
    if Image is None:
        return ''
    a = Image.open(src).convert('RGBA')
    b = Image.open(dst).convert('RGBA')
    if a.size != b.size:
        return '규격 %dx%d → %dx%d' % (b.size + a.size)
    diff = ImageChops.difference(a, b)
    # 🚨 RGBA의 getbbox()는 기본이 **알파 채널만** 본다(Pillow 10+) — 색만 바뀐 그림을
    # "픽셀 동일"로 잘못 말한다(실제로 그랬다). 모든 채널을 보게 한다.
    try:
        box = diff.getbbox(alpha_only=False)
    except TypeError:  # alpha_only가 없는 옛 Pillow
        box = diff.convert('RGB').getbbox() or diff.split()[3].getbbox()
    return '픽셀 동일(다시 저장만 됨)' if box is None else '바뀐 영역 %s' % (box,)


# 🚨 **같은 그림은 한 벌만**(사용자 결정 2026-11-15) — 여러 화면 폴더에 **바이트까지 같은** 그림이 오면
# **먼저 들어온 곳 한 벌만** 저장소에 두고 나머지 화면은 그것을 가리킨다. 이 표는
# "전달본의 이 자리(저장소 경로로 옮긴 것) → 실제로 쓰는 한 벌"이다.
# - 전달본이 그 자리에 **같은 그림**을 계속 보내면 `같음`으로 센다(군더더기를 다시 들이지 않는다).
# - **그 폴더 판만 바뀌어 오면** `🟠 공용 그림 다름`으로 따로 알린다 — 고치면 그 한 벌을 쓰는 화면이 **전부** 바뀐다.
#   두 화면이 같이 바뀌어도 되는지 보고, 안 되면 그때 따로 들여 가른다(그리고 이 표에서 그 줄을 지운다).
SHARED = {
    # 포스트 앨범의 `<` = 프로필 미리보기 것(2026-12-24)
    'scene_post/album/button_previewback.png': 'scene_profile/preview/button_previewback.png',
    # 주메뉴 [대화방] N마크 = 대화방 셀의 N(2026-12-17)
    'scene_garden/icon_newmark.png': 'scene_talk/talk_list/icon_newmark.png',
    # 받은 신청 상세의 `<` = 프로필 미리보기 것(2026-12-17). 로고는 12-23 수정사항으로 빠졌다
    'scene_talk/application_received/button_previewback.png': 'scene_profile/preview/button_previewback.png',
    # 신고 팝업의 동그란 체크 둘 = 약관 동의 것(2026-12-16)
    'scene_popup/button_profile_agreement.png': 'scene_login/terms/button_profile_agreement.png',
    'scene_popup/button_profile_disagreement.png': 'scene_login/terms/button_profile_disagreement.png',
    # 새 프로필 UI(2026-12-07, 프로필) — 편집 화면은 온보딩 그림을 그대로 쓴다. [완료]는 로그인 STEP 7 폴더에 먼저 왔다(12-02).
    'scene_profile/main/button_back.png': 'scene_talk/application_received/button_back.png',
    'scene_profile/nickname/button_back.png': 'scene_talk/application_received/button_back.png',
    'scene_profile/intro/button_back.png': 'scene_talk/application_received/button_back.png',
    'scene_profile/interest/button_back.png': 'scene_talk/application_received/button_back.png',
    'scene_profile/residence/button_back.png': 'scene_talk/application_received/button_back.png',
    'scene_profile/face_edit/button_finish.png': 'scene_login/step7/button_finish.png',
    'scene_profile/face_edit/ja/button_finish.png': 'scene_login/step7/ja/button_finish.png',
    'scene_profile/nickname/button_finish.png': 'scene_login/step7/button_finish.png',
    'scene_profile/nickname/ja/button_finish.png': 'scene_login/step7/ja/button_finish.png',
    'scene_profile/photo_edit/button_finish.png': 'scene_login/step7/button_finish.png',
    'scene_profile/photo_edit/ja/button_finish.png': 'scene_login/step7/ja/button_finish.png',
    'scene_profile/intro/button_finish.png': 'scene_login/step7/button_finish.png',
    'scene_profile/intro/ja/button_finish.png': 'scene_login/step7/ja/button_finish.png',
    'scene_profile/interest/button_finish.png': 'scene_login/step7/button_finish.png',
    'scene_profile/interest/ja/button_finish.png': 'scene_login/step7/ja/button_finish.png',
    'scene_profile/residence/button_finish.png': 'scene_login/step7/button_finish.png',
    'scene_profile/residence/ja/button_finish.png': 'scene_login/step7/ja/button_finish.png',
    'scene_profile/face_edit/button_previewback.png': 'scene_profile/preview/button_previewback.png',
    'scene_profile/photo_edit/button_previewback.png': 'scene_profile/preview/button_previewback.png',
    'scene_profile/main/icon_porfile_agreefillbar.png': 'scene_login/terms/icon_porfile_agreefillbar.png',
    'scene_profile/preview/icon_porfile_agreefillbar.png': 'scene_login/terms/icon_porfile_agreefillbar.png',
    'scene_profile/preview/icon_garden_online.png': 'scene_garden/icon_garden_online.png',
    'scene_profile/face_edit/icon_porfile_photoedit.png': 'scene_login/step7/icon_porfile_photoedit.png',
    'scene_profile/photo_edit/frame_profile_photoediting.png': 'scene_login/step7/frame_profile_photoediting.png',
    'scene_profile/nickname/back_porfile_nickname.png': 'scene_login/step5/back_porfile_nickname.png',
    'scene_profile/nickname/button_profile_nickname.png': 'scene_login/step5/button_profile_nickname.png',
    'scene_profile/intro/back_porfile_introduction.png': 'scene_login/step6/back_porfile_introduction.png',
    'scene_profile/intro/button_profile_introduction.png': 'scene_login/step6/button_profile_introduction.png',
    'scene_profile/interest/back_porfile_interest.png': 'scene_login/step4/back_porfile_interest.png',
    'scene_profile/interest/frame_interest_selected.png': 'scene_login/step4/frame_interest_selected.png',
    'scene_profile/interest/frame_interest_unselected.png': 'scene_login/step4/frame_interest_unselected.png',
    'scene_profile/interest/icon_interest_art.png': 'scene_login/step4/icon_interest_art.png',
    'scene_profile/interest/icon_interest_creation.png': 'scene_login/step4/icon_interest_creation.png',
    'scene_profile/interest/icon_interest_food.png': 'scene_login/step4/icon_interest_food.png',
    'scene_profile/interest/icon_interest_health.png': 'scene_login/step4/icon_interest_health.png',
    'scene_profile/interest/icon_interest_hobby.png': 'scene_login/step4/icon_interest_hobby.png',
    'scene_profile/interest/icon_interest_music.png': 'scene_login/step4/icon_interest_music.png',
    'scene_profile/interest/icon_interest_reading.png': 'scene_login/step4/icon_interest_reading.png',
    'scene_profile/interest/icon_interest_trip.png': 'scene_login/step4/icon_interest_trip.png',
    'scene_profile/interest/icon_interest_step.png': 'scene_login/step4/icon_interest_step.png',
    'scene_profile/interest/icon_porfile_agreefillbar.png': 'scene_login/terms/icon_porfile_agreefillbar.png',
    'scene_login/step4/icon_porfile_agreefillbar.png': 'scene_login/terms/icon_porfile_agreefillbar.png',
    'scene_profile/residence/back_porfile_residence.png': 'scene_login/step3/back_porfile_residence.png',
    'scene_profile/residence/button_profile_selectregion.png': 'scene_login/step3/button_profile_selectregion.png',
    'scene_profile/residence/button_profile_unselectregion.png': 'scene_login/step3/button_profile_unselectregion.png',
    'scene_chat/icon_flag_jap.png': 'scene_garden/icon_flag_jap.png',
    'scene_chat/icon_flag_kor.png': 'scene_garden/icon_flag_kor.png',
    'scene_word/reply_detail/icon_flag_jap.png': 'scene_garden/icon_flag_jap.png',
    'scene_word/reply_detail/icon_flag_kor.png': 'scene_garden/icon_flag_kor.png',
    'scene_chat/button_infotrans.png': 'scene_word/reply_detail/button_infotrans.png',
    'scene_chat/button_message_color.png': 'scene_word/reply_detail/button_message_color.png',
    'scene_chat/button_message_normal.png': 'scene_word/reply_detail/button_message_normal.png',
    'scene_chat/frame_chat_profile.png': 'scene_word/reply_detail/frame_commentprofile.png',
    'scene_word/reply_detail/button_heart.png': 'scene_garden/button_heart.png',
    'scene_post/icon_pick.png': 'scene_garden/button_Pick.png',
    'scene_profile/create/Interest_movie.png': 'scene_garden/Interest_movie.png',
    'scene_word/reply_detail/button_previewback.png': 'scene_profile/preview/button_previewback.png',
    # 온보딩 STEP 7(사진) — 흰 판 · 사진 편집 `<` · 약관 `>`가 다른 폴더 것과 바이트까지 같다(2026-11-28)
    'scene_login/step7/back_porfile_bottom.png': 'scene_login/step1/back_porfile_bottom.png',
    'scene_login/step7/button_previewback.png': 'scene_profile/preview/button_previewback.png',
    'scene_login/step7/icon_preview.png': 'scene_login/terms/icon_preview.png',
    # 이름에 ` copy`가 붙은 사본 두 장(앨범·자동 번역 관리) = 프라임 구독분 칸 그림(2026-12-24)
    'scene_shop/item/frame_primealbum_kr_copy.png': 'scene_shop/item/frame_primealbum.png',
    'scene_shop/item/icon_notice.png': 'scene_shop/prime_sub/sub_end/icon_notice.png',
    'scene_shop/item/icon_primecheck.png': 'scene_shop/prime_sub/sub_start/icon_primecheck.png',
    'scene_shop/item/icon_primeuse.png': 'scene_shop/prime_sub/sub_manage/icon_primeuse.png',
    'scene_shop/item/ja/icon_primeuse.png': 'scene_shop/prime_sub/sub_manage/ja/icon_primeuse.png',
    'scene_word/reply_detail/frame_userprofile.png': 'scene_word/reply_list/frame_userprofile.png',
    'scene_word/reply_detail/icon_mmflag_jap.png': 'scene_word/reply_list/icon_mmflag_jap.png',
    'scene_word/reply_detail/icon_mmflag_kor.png': 'scene_word/reply_list/icon_mmflag_kor.png',
    # 친구 [받은 신청] 탭 = 대화방 그림(2026-09-19부터 한 벌)
    'scene_friend/friend_list/button_receive_color.png': 'scene_talk/talk_list/button_receive_color.png',
    'scene_friend/friend_list/button_receive_normal.png': 'scene_talk/talk_list/button_receive_normal.png',
    # 친구 상세 두 화면(2026-12-31) — 대화방 [받은 신청] 상세와 같은 그림
    'scene_friend/friend_list/button_accept.png': 'scene_talk/application_received/button_accept.png',
    'scene_friend/friend_list/button_chatprofile.png': 'scene_talk/application_received/button_chatprofile.png',
    'scene_friend/friend_list/ja/button_chatprofile.png': 'scene_talk/application_received/ja/button_chatprofile.png',
    'scene_friend/friend_list/button_view_trans.png': 'scene_talk/application_received/button_view_trans.png',
    'scene_friend/friend_list/ja/button_view_trans.png': 'scene_talk/application_received/ja/button_view_trans.png',
    'scene_friend/friend_list/button_previewback.png': 'scene_profile/preview/button_previewback.png',
    'scene_friend/application_received/button_chatprofile.png': 'scene_talk/application_received/button_chatprofile.png',
    'scene_friend/application_received/ja/button_chatprofile.png': 'scene_talk/application_received/ja/button_chatprofile.png',
    'scene_friend/application_received/button_view_trans.png': 'scene_talk/application_received/button_view_trans.png',
    'scene_friend/application_received/ja/button_view_trans.png': 'scene_talk/application_received/ja/button_view_trans.png',
    'scene_friend/application_received/button_previewback.png': 'scene_profile/preview/button_previewback.png',
    'scene_friend/application_received/button_refusal.png': 'scene_talk/application_received/button_refusal.png',
    # 화면 폴더마다 따라오는 상단 [Prime] — 공용은 가든 것 하나(ArtTopBar)
    'scene_post/button_prime.png': 'scene_garden/button_prime.png',
    # 대화방 두 목록은 같은 그림이라 한 폴더(talk_list), 파란 이름표는 친구 목록 것(2026-12-31)
    'scene_talk/application_received/button_list_color.png': 'scene_talk/talk_list/button_list_color.png',
    'scene_talk/application_received/button_list_normal.png': 'scene_talk/talk_list/button_list_normal.png',
    'scene_talk/application_received/button_receive_color.png': 'scene_talk/talk_list/button_receive_color.png',
    'scene_talk/application_received/button_receive_normal.png': 'scene_talk/talk_list/button_receive_normal.png',
    'scene_talk/application_received/frame_list.png': 'scene_talk/talk_list/frame_list.png',
    'scene_talk/application_received/icon_newmark.png': 'scene_talk/talk_list/icon_newmark.png',
    'scene_talk/application_received/icon_online.png': 'scene_talk/talk_list/icon_online.png',
    'scene_talk/talk_list/frame_chat_name.png': 'scene_friend/friend_list/frame_chat_name.png',
    'scene_talk/application_received/frame_chat_name.png': 'scene_friend/friend_list/frame_chat_name.png',
    'scene_talk/talk_list/button_prime.png': 'scene_garden/button_prime.png',
    'scene_talk/application_received/button_prime.png': 'scene_garden/button_prime.png',
    'scene_friend/friend_list/button_prime.png': 'scene_garden/button_prime.png',
    'scene_friend/application_received/button_prime.png': 'scene_garden/button_prime.png',
}


def asset_hashes():
    """저장소 에셋 전부의 해시 → 경로. 새 그림이 **이미 다른 이름·폴더로 있는지** 알려 주려고."""
    out = {}
    for dp, _, files in os.walk(ASSETS):
        for f in files:
            p = os.path.join(dp, f)
            out.setdefault(md5(p), os.path.relpath(p, ASSETS).replace(os.sep, '/'))
    return out


def main(ui_root):
    if not os.path.isdir(ui_root):
        print('전달본 폴더가 없다: %s' % ui_root)
        return 2

    seen_targets = set()
    counts = {'same': 0, 'changed': 0, 'new': 0, 'mockup': 0, 'shared_changed': 0}
    report = []
    unmapped = set()
    by_hash = asset_hashes()

    for dp, dirs, files in os.walk(ui_root):
        dirs[:] = [d for d in dirs if d != 'Example']
        rel_dir = os.path.relpath(dp, ui_root).replace(os.sep, '/')
        if rel_dir == '.':
            continue
        if rel_dir.startswith(SKIP_DIRS):
            continue
        if is_mockup(rel_dir.split('/')[0]) and map_korean_dir(rel_dir) is None:
            unmapped.add(rel_dir)
        for name in sorted(files):
            if not name.lower().endswith('.png'):
                continue
            if rel_dir + '/' + name in SKIP_FILES:
                continue
            src = os.path.join(dp, name)
            if md5(src) in OUTDATED:
                counts['same'] += 1
                continue
            named = KOREAN_NAMED.get(rel_dir + '/' + name)
            if named is None and is_mockup(name):
                counts['mockup'] += 1  # 시안 — 에셋이 아니다
                continue
            rel = target_rel(rel_dir, named or name)
            if rel in SHARED:  # 공용 한 벌과 맞대 본다
                shared = SHARED[rel]
                seen_targets.add(shared)
                dst = os.path.join(ASSETS, shared.replace('/', os.sep))
                if md5(src) == md5(dst):
                    counts['same'] += 1
                else:
                    counts['shared_changed'] += 1
                    report.append(('🟠 공용 그림 다름', rel_dir + '/' + name,
                                   '공용 %s · %s — 고치면 쓰는 화면 전부 바뀐다'
                                   % (shared, describe_change(src, dst))))
                continue
            dst = os.path.join(ASSETS, rel.replace('/', os.sep))
            seen_targets.add(rel)
            if not os.path.exists(dst):
                counts['new'] += 1
                twin = by_hash.get(md5(src))
                report.append(('🆕 저장소에 없음', rel_dir + '/' + name,
                               ('⚠️ 같은 그림이 이미 있다: %s → 들이지 말고 SHARED에 한 줄' % twin) if twin else ''))
            elif md5(src) == md5(dst):
                counts['same'] += 1
            else:
                counts['changed'] += 1
                report.append(('🔴 이름 같고 다름', rel_dir + '/' + name,
                               describe_change(src, dst)))

    only_repo = []
    for dp, _, files in os.walk(ASSETS):
        for f in files:
            rel = os.path.relpath(os.path.join(dp, f), ASSETS).replace(os.sep, '/')
            if rel.startswith('scene_') and rel not in seen_targets:
                only_repo.append(rel)

    print('전달본: %s' % ui_root)
    print('같음 %d · 🔴 이름 같고 다름 %d · 🟠 공용 그림 다름 %d · 🆕 새 그림 %d · 저장소에만 %d  (시안 %d장은 건너뜀)\n'
          % (counts['same'], counts['changed'], counts['shared_changed'], counts['new'],
             len(only_repo), counts['mockup']))
    for d in sorted(unmapped):
        print('  ⚠️ 짝 없음(KOREAN_DIRS에 한 줄 넣을 것): %s' % d)
    for kind, path, note in report:
        print('  %-16s %-58s %s' % (kind, path, note))
    for rel in sorted(only_repo):
        print('  %-16s %s' % ('(저장소에만 있음)', rel))
    return 0


if __name__ == '__main__':
    sys.exit(main(sys.argv[1] if len(sys.argv) > 1 else DEFAULT_UI))

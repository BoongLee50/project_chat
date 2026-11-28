// 🤖 생성 파일 — 손으로 고치지 말 것. `python tools/spec/gen_interest_catalog.py`로 다시 만든다.
// 출처: 달빛톡 드라이브 `로그인 화면/4. 관심사 등록 화면/interest_category_options.xlsx`.
// ignore_for_file: lines_longer_than_80_chars

part of 'profile_catalog.dart';

const _interestGroups = <InterestGroup>[
  InterestGroup(
    'TRIP',
    '여행·외출',
    '旅行・お出かけ',
    'assets/images/scene_login/step4/icon_interest_trip.png',
    Icons.flight_takeoff,
    [
      InterestItem('INT001', '해외여행', '海外旅行'),
      InterestItem('INT002', '국내여행', '国内旅行'),
      InterestItem('INT003', '드라이브', 'ドライブ'),
      InterestItem('INT004', '캠핑', 'キャンプ'),
      InterestItem('INT005', '산책', '散歩'),
    ],
  ),
  InterestGroup(
    'ART',
    '문화·예술',
    '文化・芸術',
    'assets/images/scene_login/step4/icon_interest_art.png',
    Icons.palette_outlined,
    [
      InterestItem('INT006', '영화', '映画'),
      InterestItem('INT007', '드라마', 'ドラマ'),
      InterestItem('INT008', '전시회', '展覧会'),
      InterestItem('INT009', '미술', '美術'),
      InterestItem('INT010', '공연', '公演'),
    ],
  ),
  InterestGroup(
    'READING',
    '독서·학습',
    '読書・学習',
    'assets/images/scene_login/step4/icon_interest_reading.png',
    Icons.menu_book_outlined,
    [
      InterestItem('INT011', '독서', '読書'),
      InterestItem('INT012', '소설', '小説'),
      InterestItem('INT013', '자기계발', '自己啓発'),
      InterestItem('INT014', '외국어', '外国語'),
      InterestItem('INT015', '인문학', '人文学'),
    ],
  ),
  InterestGroup(
    'MUSIC',
    '음악',
    '音楽',
    'assets/images/scene_login/step4/icon_interest_music.png',
    Icons.headphones_outlined,
    [
      InterestItem('INT016', '음악 감상', '音楽鑑賞'),
      InterestItem('INT017', '팝', 'ポップス'),
      InterestItem('INT018', '재즈', 'ジャズ'),
      InterestItem('INT019', '클래식', 'クラシック'),
      InterestItem('INT020', '콘서트', 'コンサート'),
    ],
  ),
  InterestGroup(
    'CREATION',
    '사진·창작',
    '写真・創作',
    'assets/images/scene_login/step4/icon_interest_creation.png',
    Icons.photo_camera_outlined,
    [
      InterestItem('INT021', '사진 촬영', '写真撮影'),
      InterestItem('INT022', '영상', '動画'),
      InterestItem('INT023', '디자인', 'デザイン'),
      InterestItem('INT024', '글쓰기', '文章を書く'),
    ],
  ),
  InterestGroup(
    'HEALTH',
    '운동·건강',
    '運動・健康',
    'assets/images/scene_login/step4/icon_interest_health.png',
    Icons.fitness_center,
    [
      InterestItem('INT025', '헬스', 'ジム・トレーニング'),
      InterestItem('INT026', '러닝', 'ランニング'),
      InterestItem('INT027', '요가', 'ヨガ'),
      InterestItem('INT028', '필라테스', 'ピラティス'),
      InterestItem('INT029', '등산', '登山'),
    ],
  ),
  InterestGroup(
    'FOOD',
    '음식·라이프',
    '食・ライフスタイル',
    'assets/images/scene_login/step4/icon_interest_food.png',
    Icons.restaurant_outlined,
    [
      InterestItem('INT030', '맛집', 'グルメ'),
      InterestItem('INT031', '카페', 'カフェ'),
      InterestItem('INT032', '커피', 'コーヒー'),
      InterestItem('INT033', '요리', '料理'),
      InterestItem('INT034', '와인', 'ワイン'),
    ],
  ),
  InterestGroup(
    'HOBBY',
    '일상·취미',
    '日常・趣味',
    'assets/images/scene_login/step4/icon_interest_hobby.png',
    Icons.sports_esports_outlined,
    [
      InterestItem('INT035', '반려동물', 'ペット'),
      InterestItem('INT036', '게임', 'ゲーム'),
      InterestItem('INT037', '인테리어', 'インテリア'),
      InterestItem('INT038', '쇼핑', 'ショッピング'),
      InterestItem('INT039', '패션', 'ファッション'),
    ],
  ),
];

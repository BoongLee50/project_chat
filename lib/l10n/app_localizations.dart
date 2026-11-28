import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ja.dart';
import 'app_localizations_ko.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of L10n
/// returned by `L10n.of(context)`.
///
/// Applications need to include `L10n.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: L10n.localizationsDelegates,
///   supportedLocales: L10n.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the L10n.supportedLocales
/// property.
abstract class L10n {
  L10n(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static L10n of(BuildContext context) {
    return Localizations.of<L10n>(context, L10n)!;
  }

  static const LocalizationsDelegate<L10n> delegate = _L10nDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ja'),
    Locale('ko'),
  ];

  /// 앱 이름. 태스크 스위처와 MaterialApp title
  ///
  /// In ko, this message translates to:
  /// **'달빛톡'**
  String get appTitle;

  /// No description provided for @commonSave.
  ///
  /// In ko, this message translates to:
  /// **'저장하기'**
  String get commonSave;

  /// No description provided for @commonCancel.
  ///
  /// In ko, this message translates to:
  /// **'취소'**
  String get commonCancel;

  /// No description provided for @commonConfirm.
  ///
  /// In ko, this message translates to:
  /// **'확인'**
  String get commonConfirm;

  /// No description provided for @commonDelete.
  ///
  /// In ko, this message translates to:
  /// **'삭제'**
  String get commonDelete;

  /// No description provided for @commonRetry.
  ///
  /// In ko, this message translates to:
  /// **'다시 시도'**
  String get commonRetry;

  /// No description provided for @commonBack.
  ///
  /// In ko, this message translates to:
  /// **'뒤로'**
  String get commonBack;

  /// No description provided for @commonClose.
  ///
  /// In ko, this message translates to:
  /// **'닫기'**
  String get commonClose;

  /// 로그인 화면 상단 문구
  ///
  /// In ko, this message translates to:
  /// **'밤에만 열리는 채팅의 시간'**
  String get loginTagline;

  /// No description provided for @loginProviderUnavailable.
  ///
  /// In ko, this message translates to:
  /// **'아직 준비 중인 로그인이에요. 다른 방법으로 로그인해 주세요.'**
  String get loginProviderUnavailable;

  /// No description provided for @loginChooseMethod.
  ///
  /// In ko, this message translates to:
  /// **'로그인 방법을 선택해 주세요'**
  String get loginChooseMethod;

  /// No description provided for @onboardingHeaderTitle.
  ///
  /// In ko, this message translates to:
  /// **'프로필'**
  String get onboardingHeaderTitle;

  /// No description provided for @onboardingHeaderDesc.
  ///
  /// In ko, this message translates to:
  /// **'나를 가장 잘 보여주는\n프로필을 만들어보세요.'**
  String get onboardingHeaderDesc;

  /// No description provided for @onboardingGenderQuestion.
  ///
  /// In ko, this message translates to:
  /// **'성별을 선택해 주세요'**
  String get onboardingGenderQuestion;

  /// No description provided for @onboardingGenderNote.
  ///
  /// In ko, this message translates to:
  /// **'등록한 성별은 변경할 수 없어요'**
  String get onboardingGenderNote;

  /// No description provided for @onboardingBirthQuestion.
  ///
  /// In ko, this message translates to:
  /// **'생년월일을 입력해 주세요'**
  String get onboardingBirthQuestion;

  /// No description provided for @onboardingBirthNote.
  ///
  /// In ko, this message translates to:
  /// **'등록된 생년월일은 변경할 수 없어요'**
  String get onboardingBirthNote;

  /// No description provided for @onboardingBirthInvalid.
  ///
  /// In ko, this message translates to:
  /// **'생년월일을 정확히 입력해 주세요'**
  String get onboardingBirthInvalid;

  /// No description provided for @onboardingResidenceQuestion.
  ///
  /// In ko, this message translates to:
  /// **'거주 지역을 선택해 주세요'**
  String get onboardingResidenceQuestion;

  /// No description provided for @onboardingResidenceNote.
  ///
  /// In ko, this message translates to:
  /// **'등록된 프로필은 나중에 수정할 수 있어요'**
  String get onboardingResidenceNote;

  /// No description provided for @onboardingResidenceCountry.
  ///
  /// In ko, this message translates to:
  /// **'거주 국가'**
  String get onboardingResidenceCountry;

  /// No description provided for @onboardingResidenceRegion.
  ///
  /// In ko, this message translates to:
  /// **'거주 지역'**
  String get onboardingResidenceRegion;

  /// No description provided for @onboardingResidenceDetail.
  ///
  /// In ko, this message translates to:
  /// **'세부 지역'**
  String get onboardingResidenceDetail;

  /// No description provided for @onboardingResidencePick.
  ///
  /// In ko, this message translates to:
  /// **'선택해 주세요'**
  String get onboardingResidencePick;

  /// No description provided for @onboardingResidenceDetailSoon.
  ///
  /// In ko, this message translates to:
  /// **'세부 지역은 준비 중이에요'**
  String get onboardingResidenceDetailSoon;

  /// No description provided for @onboardingInterestQuestion.
  ///
  /// In ko, this message translates to:
  /// **'관심사를 {max}개까지 선택해 주세요'**
  String onboardingInterestQuestion(int max);

  /// No description provided for @onboardingInterestRequired.
  ///
  /// In ko, this message translates to:
  /// **'관심사를 1개 이상 선택해 주세요'**
  String get onboardingInterestRequired;

  /// No description provided for @onboardingTermsTagline.
  ///
  /// In ko, this message translates to:
  /// **'하루의 끝,\n사진으로 나누는 작은 일상'**
  String get onboardingTermsTagline;

  /// No description provided for @onboardingTermsAll.
  ///
  /// In ko, this message translates to:
  /// **'약관 전체동의'**
  String get onboardingTermsAll;

  /// No description provided for @onboardingTermsService.
  ///
  /// In ko, this message translates to:
  /// **'이용약관 동의(필수)'**
  String get onboardingTermsService;

  /// No description provided for @onboardingTermsPrivacy.
  ///
  /// In ko, this message translates to:
  /// **'개인정보 수집 및 이용동의(필수)'**
  String get onboardingTermsPrivacy;

  /// No description provided for @onboardingTermsMarketing.
  ///
  /// In ko, this message translates to:
  /// **'광고성 정보 수신동의(선택)'**
  String get onboardingTermsMarketing;

  /// No description provided for @onboardingTermsMarketingDesc.
  ///
  /// In ko, this message translates to:
  /// **'프로모션 소식 및 신규 혜택 정보를 보내 드립니다.'**
  String get onboardingTermsMarketingDesc;

  /// No description provided for @onboardingTermsNotice.
  ///
  /// In ko, this message translates to:
  /// **'달빛톡은 사용자의 개인정보 보호를 최우선적으로 생각합니다. 서비스에 필요한 최소한의 정보만 수집하고, 모든 정보는 엄격한 보안기준에 따라 관리합니다.'**
  String get onboardingTermsNotice;

  /// No description provided for @onboardingTermsNext.
  ///
  /// In ko, this message translates to:
  /// **'다음'**
  String get onboardingTermsNext;

  /// No description provided for @onboardingTermsRequired.
  ///
  /// In ko, this message translates to:
  /// **'필수 약관에 동의해 주세요'**
  String get onboardingTermsRequired;

  /// No description provided for @onboardingTermsDetailSoon.
  ///
  /// In ko, this message translates to:
  /// **'약관 내용은 준비 중이에요'**
  String get onboardingTermsDetailSoon;

  /// No description provided for @onboardingNicknameQuestion.
  ///
  /// In ko, this message translates to:
  /// **'닉네임을 만들어 주세요'**
  String get onboardingNicknameQuestion;

  /// No description provided for @onboardingNicknameSub.
  ///
  /// In ko, this message translates to:
  /// **'상대방에게 표시될 이름을 입력해 주세요'**
  String get onboardingNicknameSub;

  /// No description provided for @onboardingNicknameHint.
  ///
  /// In ko, this message translates to:
  /// **'닉네임을 입력하세요'**
  String get onboardingNicknameHint;

  /// No description provided for @onboardingNicknameGuideLength.
  ///
  /// In ko, this message translates to:
  /// **'2자 이상 10자 이하로 입력해 주세요'**
  String get onboardingNicknameGuideLength;

  /// No description provided for @onboardingNicknameGuideChars.
  ///
  /// In ko, this message translates to:
  /// **'특수문자 및 이모지는 사용할 수 없어요'**
  String get onboardingNicknameGuideChars;

  /// No description provided for @onboardingNicknameGuideEdit.
  ///
  /// In ko, this message translates to:
  /// **'등록된 닉네임은 나중에 수정할 수 있어요'**
  String get onboardingNicknameGuideEdit;

  /// No description provided for @onboardingIntroQuestion.
  ///
  /// In ko, this message translates to:
  /// **'간단한 자기소개를 작성해 주세요'**
  String get onboardingIntroQuestion;

  /// No description provided for @onboardingIntroHint.
  ///
  /// In ko, this message translates to:
  /// **'자기소개를 입력해 주세요 (최대 {max}자)'**
  String onboardingIntroHint(int max);

  /// No description provided for @onboardingIntroExamples.
  ///
  /// In ko, this message translates to:
  /// **'평소 즐기는 취미나 관심사는 무엇인가요?\n휴일에는 주로 무엇을 하시나요?\n요즘 푹 빠져 있는 것은 무엇인가요?\n어떤 친구와 친해지고 싶으신가요?'**
  String get onboardingIntroExamples;

  /// No description provided for @onboardingIntroGuidePrivacy.
  ///
  /// In ko, this message translates to:
  /// **'개인정보 보호를 위해 개인 연락처 및\nSNS 정보는 기재하지 말아주세요'**
  String get onboardingIntroGuidePrivacy;

  /// No description provided for @onboardingIntroGuideEdit.
  ///
  /// In ko, this message translates to:
  /// **'등록된 자기소개는 나중에 수정할 수 있어요'**
  String get onboardingIntroGuideEdit;

  /// No description provided for @onboardingPhotoQuestion.
  ///
  /// In ko, this message translates to:
  /// **'프로필 사진을 등록해 주세요'**
  String get onboardingPhotoQuestion;

  /// No description provided for @onboardingPhotoSub.
  ///
  /// In ko, this message translates to:
  /// **'사진을 등록하면 매칭율이 크게 높아져요!'**
  String get onboardingPhotoSub;

  /// No description provided for @onboardingPhotoGuideFace.
  ///
  /// In ko, this message translates to:
  /// **'얼굴이 잘 보이는 사진을 추천해요!'**
  String get onboardingPhotoGuideFace;

  /// No description provided for @onboardingPhotoGuideEdit.
  ///
  /// In ko, this message translates to:
  /// **'등록된 사진은 나중에 바꿀 수 있어요'**
  String get onboardingPhotoGuideEdit;

  /// No description provided for @onboardingPhotoSheetTitle.
  ///
  /// In ko, this message translates to:
  /// **'프로필 사진 추가'**
  String get onboardingPhotoSheetTitle;

  /// No description provided for @onboardingPhotoAlbum.
  ///
  /// In ko, this message translates to:
  /// **'앨범에서 선택하기'**
  String get onboardingPhotoAlbum;

  /// No description provided for @onboardingPhotoAlbumDesc.
  ///
  /// In ko, this message translates to:
  /// **'저장된 사진 중에서 선택해요.'**
  String get onboardingPhotoAlbumDesc;

  /// No description provided for @onboardingPhotoCamera.
  ///
  /// In ko, this message translates to:
  /// **'지금 촬영하기'**
  String get onboardingPhotoCamera;

  /// No description provided for @onboardingPhotoCameraDesc.
  ///
  /// In ko, this message translates to:
  /// **'카메라로 사진을 바로 촬영해요.'**
  String get onboardingPhotoCameraDesc;

  /// No description provided for @onboardingPhotoEditTitle.
  ///
  /// In ko, this message translates to:
  /// **'사진 수정하기'**
  String get onboardingPhotoEditTitle;

  /// No description provided for @onboardingPhotoEditDrag.
  ///
  /// In ko, this message translates to:
  /// **'드래그하여 이동'**
  String get onboardingPhotoEditDrag;

  /// No description provided for @onboardingPhotoEditPinch.
  ///
  /// In ko, this message translates to:
  /// **'두 손가락으로\n확대 · 축소'**
  String get onboardingPhotoEditPinch;

  /// No description provided for @onboardingPhotoLoadFailed.
  ///
  /// In ko, this message translates to:
  /// **'사진을 불러오지 못했어요'**
  String get onboardingPhotoLoadFailed;

  /// No description provided for @birthYearTitle.
  ///
  /// In ko, this message translates to:
  /// **'출생년도 설정'**
  String get birthYearTitle;

  /// No description provided for @genderMale.
  ///
  /// In ko, this message translates to:
  /// **'남자'**
  String get genderMale;

  /// No description provided for @genderFemale.
  ///
  /// In ko, this message translates to:
  /// **'여자'**
  String get genderFemale;

  /// No description provided for @countryKorea.
  ///
  /// In ko, this message translates to:
  /// **'한국'**
  String get countryKorea;

  /// No description provided for @countryJapan.
  ///
  /// In ko, this message translates to:
  /// **'일본'**
  String get countryJapan;

  /// No description provided for @commonEdit.
  ///
  /// In ko, this message translates to:
  /// **'수정'**
  String get commonEdit;

  /// No description provided for @commonEmptyValue.
  ///
  /// In ko, this message translates to:
  /// **'—'**
  String get commonEmptyValue;

  /// No description provided for @homeTitle.
  ///
  /// In ko, this message translates to:
  /// **'오늘의 포스트'**
  String get homeTitle;

  /// No description provided for @homeSubtitle.
  ///
  /// In ko, this message translates to:
  /// **'오늘의 일상을 사진으로 공유해 보세요.'**
  String get homeSubtitle;

  /// No description provided for @homeTodayMoon.
  ///
  /// In ko, this message translates to:
  /// **'오늘의 달'**
  String get homeTodayMoon;

  /// No description provided for @homeMoonCrescent.
  ///
  /// In ko, this message translates to:
  /// **'초승달'**
  String get homeMoonCrescent;

  /// No description provided for @homeLoadFailed.
  ///
  /// In ko, this message translates to:
  /// **'포스트를 불러오지 못했어요.'**
  String get homeLoadFailed;

  /// No description provided for @homePullToRefresh.
  ///
  /// In ko, this message translates to:
  /// **'아래로 당겨 새로고침해 주세요.'**
  String get homePullToRefresh;

  /// No description provided for @homeEmptyGreeting.
  ///
  /// In ko, this message translates to:
  /// **'{nickname}님'**
  String homeEmptyGreeting(String nickname);

  /// No description provided for @homeEmptyHint.
  ///
  /// In ko, this message translates to:
  /// **'달빛 아래의 지금을 포스트해 보세요.\n새로운 대화의 시작이 될 수 있어요.'**
  String get homeEmptyHint;

  /// No description provided for @homeAlbumPass.
  ///
  /// In ko, this message translates to:
  /// **'포스트 앨범 패스'**
  String get homeAlbumPass;

  /// No description provided for @homeAlbumPassRemaining.
  ///
  /// In ko, this message translates to:
  /// **'{days}일 남음'**
  String homeAlbumPassRemaining(int days);

  /// No description provided for @homeAlbumPassMaxPhotos.
  ///
  /// In ko, this message translates to:
  /// **'최대 {count}장 등록 가능'**
  String homeAlbumPassMaxPhotos(int count);

  /// 달빛가든에 노출되는 대표 사진임을 알리는 배지. Plan_4에서 [메인] → [TOP]으로 이름이 바뀌었다
  ///
  /// In ko, this message translates to:
  /// **'TOP'**
  String get homeMainPhoto;

  /// 보고 있는 사진을 대표 사진으로 지정하는 버튼. 화면에는 그림(btn_top_*)이 나가고 이 문구는 접근성 라벨로 쓴다
  ///
  /// In ko, this message translates to:
  /// **'TOP'**
  String get homeSetMainPhoto;

  /// No description provided for @homeMainPhotoSet.
  ///
  /// In ko, this message translates to:
  /// **'TOP 사진으로 지정했어요.'**
  String get homeMainPhotoSet;

  /// 삭제 버튼을 누르면 뜨는 확인 팝업(기획서 지정 문구)
  ///
  /// In ko, this message translates to:
  /// **'이 사진을 삭제할까요?'**
  String get homeDeletePhotoConfirm;

  /// 포스트 공유하기 버튼을 누르면 뜨는 확인 팝업(기획서 지정 문구)
  ///
  /// In ko, this message translates to:
  /// **'예쁘게 완성된 포스트를 공유해 볼까요?'**
  String get homeSharePostConfirm;

  /// No description provided for @homeBoost.
  ///
  /// In ko, this message translates to:
  /// **'부스트'**
  String get homeBoost;

  /// No description provided for @homeBoostActive.
  ///
  /// In ko, this message translates to:
  /// **'부스트 사용 중'**
  String get homeBoostActive;

  /// No description provided for @homeBoostStock.
  ///
  /// In ko, this message translates to:
  /// **'보유 {count}매'**
  String homeBoostStock(int count);

  /// No description provided for @homeShare.
  ///
  /// In ko, this message translates to:
  /// **'포스트 공유하기'**
  String get homeShare;

  /// No description provided for @homeShareAgain.
  ///
  /// In ko, this message translates to:
  /// **'다시 공유'**
  String get homeShareAgain;

  /// No description provided for @homeShared.
  ///
  /// In ko, this message translates to:
  /// **'포스트를 공유했어요 🌙'**
  String get homeShared;

  /// No description provided for @homeBuy.
  ///
  /// In ko, this message translates to:
  /// **'구매'**
  String get homeBuy;

  /// No description provided for @homeBoostReady.
  ///
  /// In ko, this message translates to:
  /// **'가능'**
  String get homeBoostReady;

  /// No description provided for @homeBoostRemaining.
  ///
  /// In ko, this message translates to:
  /// **'{minutes}분'**
  String homeBoostRemaining(int minutes);

  /// No description provided for @homePassRemainingDays.
  ///
  /// In ko, this message translates to:
  /// **'{days}일'**
  String homePassRemainingDays(int days);

  /// No description provided for @homePick.
  ///
  /// In ko, this message translates to:
  /// **'PICK'**
  String get homePick;

  /// No description provided for @commonAll.
  ///
  /// In ko, this message translates to:
  /// **'전체'**
  String get commonAll;

  /// No description provided for @commonSend.
  ///
  /// In ko, this message translates to:
  /// **'보내기'**
  String get commonSend;

  /// No description provided for @commonOnline.
  ///
  /// In ko, this message translates to:
  /// **'접속 중'**
  String get commonOnline;

  /// No description provided for @ageDecade.
  ///
  /// In ko, this message translates to:
  /// **'{decade}대'**
  String ageDecade(int decade);

  /// No description provided for @gardenTitle.
  ///
  /// In ko, this message translates to:
  /// **'달빛가든'**
  String get gardenTitle;

  /// No description provided for @gardenSubtitle.
  ///
  /// In ko, this message translates to:
  /// **'달빛 아래, 우리의 하루를 나누는 공간'**
  String get gardenSubtitle;

  /// No description provided for @gardenLoadFailed.
  ///
  /// In ko, this message translates to:
  /// **'피드를 불러오지 못했어요.'**
  String get gardenLoadFailed;

  /// No description provided for @gardenEmptyTitle.
  ///
  /// In ko, this message translates to:
  /// **'지금은 보여줄 포스트가 없어요.'**
  String get gardenEmptyTitle;

  /// No description provided for @gardenEmptyDetail.
  ///
  /// In ko, this message translates to:
  /// **'필터를 바꾸거나 잠시 후 다시 확인해 주세요.'**
  String get gardenEmptyDetail;

  /// No description provided for @gardenChatRequestTitle.
  ///
  /// In ko, this message translates to:
  /// **'{nickname}님에게 대화 신청'**
  String gardenChatRequestTitle(String nickname);

  /// No description provided for @gardenChatRequestHint.
  ///
  /// In ko, this message translates to:
  /// **'첫 인사를 남겨보세요'**
  String get gardenChatRequestHint;

  /// No description provided for @gardenChatRequestSent.
  ///
  /// In ko, this message translates to:
  /// **'대화 신청을 보냈어요. 상대의 응답을 기다려 주세요.'**
  String get gardenChatRequestSent;

  /// No description provided for @gardenChatRequestShort.
  ///
  /// In ko, this message translates to:
  /// **'대화 신청'**
  String get gardenChatRequestShort;

  /// No description provided for @gardenChatRequestPrompt.
  ///
  /// In ko, this message translates to:
  /// **'{nickname}님에게 대화를 신청해 보세요.\n상대방이 수락해야 대화를 시작할 수 있어요.'**
  String gardenChatRequestPrompt(String nickname);

  /// count는 오늘 남은 무료 신청 횟수(서버가 준다)
  ///
  /// In ko, this message translates to:
  /// **'대화 신청 (무료 {count}회)'**
  String gardenChatRequestFree(int count);

  /// No description provided for @gardenChatRequestFreeNotice.
  ///
  /// In ko, this message translates to:
  /// **'하루 {count}회까지 무료로 대화 신청할 수 있어요.'**
  String gardenChatRequestFreeNotice(int count);

  /// No description provided for @gardenChatRequestResetNotice.
  ///
  /// In ko, this message translates to:
  /// **'무료 횟수는 매일 18시에 다시 채워져요. ✨'**
  String get gardenChatRequestResetNotice;

  /// No description provided for @gardenChatRequestPrimeNotice.
  ///
  /// In ko, this message translates to:
  /// **'Prime 구독 시 대화 신청 무제한!'**
  String get gardenChatRequestPrimeNotice;

  /// No description provided for @gardenChatRequestUnlimited.
  ///
  /// In ko, this message translates to:
  /// **'대화 신청을 무제한으로 보낼 수 있어요.'**
  String get gardenChatRequestUnlimited;

  /// No description provided for @gardenChatRequestSentTitle.
  ///
  /// In ko, this message translates to:
  /// **'대화 신청을 보냈어요! ✨'**
  String get gardenChatRequestSentTitle;

  /// No description provided for @gardenChatRequestWhere.
  ///
  /// In ko, this message translates to:
  /// **'상대방의 수락 여부는 하단 메뉴 \'대화방 > 받은 신청\'에서 확인할 수 있어요.'**
  String get gardenChatRequestWhere;

  /// No description provided for @gardenPhotoLockedTitle.
  ///
  /// In ko, this message translates to:
  /// **'사진 {count}장이 더 있어요'**
  String gardenPhotoLockedTitle(int count);

  /// No description provided for @gardenPhotoLockedBody.
  ///
  /// In ko, this message translates to:
  /// **'오늘 내 포스트를 공유하면 상대의 사진을 모두 볼 수 있어요.'**
  String get gardenPhotoLockedBody;

  /// No description provided for @gardenPhotoLockedAction.
  ///
  /// In ko, this message translates to:
  /// **'내 포스트 등록하기'**
  String get gardenPhotoLockedAction;

  /// No description provided for @dailyTitle.
  ///
  /// In ko, this message translates to:
  /// **'달빛 한마디'**
  String get dailyTitle;

  /// No description provided for @dailyTodayQuestion.
  ///
  /// In ko, this message translates to:
  /// **'오늘의 질문'**
  String get dailyTodayQuestion;

  /// No description provided for @dailyRemaining.
  ///
  /// In ko, this message translates to:
  /// **'남은시간'**
  String get dailyRemaining;

  /// No description provided for @dailyJoin.
  ///
  /// In ko, this message translates to:
  /// **'참여하기'**
  String get dailyJoin;

  /// No description provided for @dailySortLatest.
  ///
  /// In ko, this message translates to:
  /// **'최신'**
  String get dailySortLatest;

  /// No description provided for @dailySortPopular.
  ///
  /// In ko, this message translates to:
  /// **'인기'**
  String get dailySortPopular;

  /// No description provided for @dailyMine.
  ///
  /// In ko, this message translates to:
  /// **'내 한마디'**
  String get dailyMine;

  /// No description provided for @dailyMineEmpty.
  ///
  /// In ko, this message translates to:
  /// **'아직 작성한 내 한마디가 없어요. 오늘의 질문에 답해 보세요.'**
  String get dailyMineEmpty;

  /// No description provided for @dailyWriteTitle.
  ///
  /// In ko, this message translates to:
  /// **'내 한마디 등록'**
  String get dailyWriteTitle;

  /// No description provided for @dailyWriteHint.
  ///
  /// In ko, this message translates to:
  /// **'여기에 당신의 이야기를\n자유롭게 남겨주세요.'**
  String get dailyWriteHint;

  /// No description provided for @dailyWriteImage.
  ///
  /// In ko, this message translates to:
  /// **'사진 추가 (선택 사항)'**
  String get dailyWriteImage;

  /// No description provided for @dailyWriteSubmit.
  ///
  /// In ko, this message translates to:
  /// **'등록하기'**
  String get dailyWriteSubmit;

  /// No description provided for @dailyEmpty.
  ///
  /// In ko, this message translates to:
  /// **'아직 한마디가 없어요. 첫 번째로 답해 보세요.'**
  String get dailyEmpty;

  /// No description provided for @dailyLoadFailed.
  ///
  /// In ko, this message translates to:
  /// **'달빛 한마디를 불러오지 못했어요.'**
  String get dailyLoadFailed;

  /// No description provided for @dailyDetailTitle.
  ///
  /// In ko, this message translates to:
  /// **'내 달빛 한마디'**
  String get dailyDetailTitle;

  /// No description provided for @dailyWriteEmpty.
  ///
  /// In ko, this message translates to:
  /// **'답변을 입력해 주세요.'**
  String get dailyWriteEmpty;

  /// No description provided for @dailyWriteUploading.
  ///
  /// In ko, this message translates to:
  /// **'사진을 올리는 중이에요. 잠시만 기다려 주세요.'**
  String get dailyWriteUploading;

  /// No description provided for @dailyViewOriginal.
  ///
  /// In ko, this message translates to:
  /// **'원문보기'**
  String get dailyViewOriginal;

  /// No description provided for @dailyCommentHint.
  ///
  /// In ko, this message translates to:
  /// **'메시지를 입력해 주세요'**
  String get dailyCommentHint;

  /// No description provided for @dailyCommentPhotoTitle.
  ///
  /// In ko, this message translates to:
  /// **'사진 1/1'**
  String get dailyCommentPhotoTitle;

  /// No description provided for @dailyCommentPhotoAttached.
  ///
  /// In ko, this message translates to:
  /// **'사진이 첨부되었습니다.'**
  String get dailyCommentPhotoAttached;

  /// No description provided for @dailyCommentSend.
  ///
  /// In ko, this message translates to:
  /// **'보내기'**
  String get dailyCommentSend;

  /// No description provided for @dailyLike.
  ///
  /// In ko, this message translates to:
  /// **'좋아요'**
  String get dailyLike;

  /// No description provided for @dailyPhotoSheetTitle.
  ///
  /// In ko, this message translates to:
  /// **'한마디 사진 등록'**
  String get dailyPhotoSheetTitle;

  /// No description provided for @dailyPhotoSheetSubtitle.
  ///
  /// In ko, this message translates to:
  /// **'오늘의 질문에 어울리는 사진 한 장을 남겨보세요.'**
  String get dailyPhotoSheetSubtitle;

  /// No description provided for @commentsTitle.
  ///
  /// In ko, this message translates to:
  /// **'{nickname}님의 포스트'**
  String commentsTitle(String nickname);

  /// No description provided for @commentsSection.
  ///
  /// In ko, this message translates to:
  /// **'댓글'**
  String get commentsSection;

  /// No description provided for @commentsHint.
  ///
  /// In ko, this message translates to:
  /// **'따뜻한 댓글을 남겨보세요 😊'**
  String get commentsHint;

  /// No description provided for @commentsHintOwnPost.
  ///
  /// In ko, this message translates to:
  /// **'댓글을 눌러 답글 달기'**
  String get commentsHintOwnPost;

  /// No description provided for @commentsCount.
  ///
  /// In ko, this message translates to:
  /// **'댓글 {count}'**
  String commentsCount(int count);

  /// No description provided for @commentsSend.
  ///
  /// In ko, this message translates to:
  /// **'등록'**
  String get commentsSend;

  /// No description provided for @commentsMore.
  ///
  /// In ko, this message translates to:
  /// **'더보기'**
  String get commentsMore;

  /// No description provided for @commentsEmpty.
  ///
  /// In ko, this message translates to:
  /// **'첫 댓글을 남겨보세요.'**
  String get commentsEmpty;

  /// No description provided for @commentsLoadFailed.
  ///
  /// In ko, this message translates to:
  /// **'댓글을 불러오지 못했어요.'**
  String get commentsLoadFailed;

  /// No description provided for @commentsReply.
  ///
  /// In ko, this message translates to:
  /// **'답글'**
  String get commentsReply;

  /// No description provided for @commentsReplyingTo.
  ///
  /// In ko, this message translates to:
  /// **'{name}님에게 답글 남기는 중'**
  String commentsReplyingTo(String name);

  /// No description provided for @commentsCancelReply.
  ///
  /// In ko, this message translates to:
  /// **'답글 취소'**
  String get commentsCancelReply;

  /// No description provided for @commentsAttachImage.
  ///
  /// In ko, this message translates to:
  /// **'사진 첨부'**
  String get commentsAttachImage;

  /// No description provided for @commentsImageAttached.
  ///
  /// In ko, this message translates to:
  /// **'사진 1장 첨부됨'**
  String get commentsImageAttached;

  /// No description provided for @commentsRemoveImage.
  ///
  /// In ko, this message translates to:
  /// **'첨부 사진 삭제'**
  String get commentsRemoveImage;

  /// No description provided for @commentsImageViewer.
  ///
  /// In ko, this message translates to:
  /// **'첨부 사진'**
  String get commentsImageViewer;

  /// No description provided for @chatRoomsTitle.
  ///
  /// In ko, this message translates to:
  /// **'대화방'**
  String get chatRoomsTitle;

  /// No description provided for @chatRoomsSubtitle.
  ///
  /// In ko, this message translates to:
  /// **'마음이 통하는 사람들과 이야기를 나눠보세요.'**
  String get chatRoomsSubtitle;

  /// No description provided for @chatTabFriend.
  ///
  /// In ko, this message translates to:
  /// **'친구'**
  String get chatTabFriend;

  /// No description provided for @chatTabReceived.
  ///
  /// In ko, this message translates to:
  /// **'받은 신청'**
  String get chatTabReceived;

  /// No description provided for @chatTabChats.
  ///
  /// In ko, this message translates to:
  /// **'대화'**
  String get chatTabChats;

  /// No description provided for @chatRequestsEmpty.
  ///
  /// In ko, this message translates to:
  /// **'받은 신청이 없어요.'**
  String get chatRequestsEmpty;

  /// No description provided for @chatRoomsEmpty.
  ///
  /// In ko, this message translates to:
  /// **'아직 대화가 없어요.\n달빛가든에서 마음에 드는 사람에게 말을 걸어보세요.'**
  String get chatRoomsEmpty;

  /// No description provided for @chatRoomsStart.
  ///
  /// In ko, this message translates to:
  /// **'대화를 시작해보세요.'**
  String get chatRoomsStart;

  /// No description provided for @chatRoomsOngoing.
  ///
  /// In ko, this message translates to:
  /// **'대화 중'**
  String get chatRoomsOngoing;

  /// No description provided for @commonAccept.
  ///
  /// In ko, this message translates to:
  /// **'수락'**
  String get commonAccept;

  /// No description provided for @commonReject.
  ///
  /// In ko, this message translates to:
  /// **'거절'**
  String get commonReject;

  /// No description provided for @timeJustNow.
  ///
  /// In ko, this message translates to:
  /// **'방금'**
  String get timeJustNow;

  /// No description provided for @timeMinutesAgo.
  ///
  /// In ko, this message translates to:
  /// **'{minutes}분 전'**
  String timeMinutesAgo(int minutes);

  /// No description provided for @timeHoursAgo.
  ///
  /// In ko, this message translates to:
  /// **'{hours}시간 전'**
  String timeHoursAgo(int hours);

  /// No description provided for @timeDaysAgo.
  ///
  /// In ko, this message translates to:
  /// **'{days}일 전'**
  String timeDaysAgo(int days);

  /// No description provided for @ageYears.
  ///
  /// In ko, this message translates to:
  /// **'{age}세'**
  String ageYears(int age);

  /// No description provided for @chatLoadFailed.
  ///
  /// In ko, this message translates to:
  /// **'대화를 불러오지 못했어요.'**
  String get chatLoadFailed;

  /// No description provided for @chatSlogan.
  ///
  /// In ko, this message translates to:
  /// **'작은 배려, 아름다운 대화'**
  String get chatSlogan;

  /// No description provided for @chatGifNotReady.
  ///
  /// In ko, this message translates to:
  /// **'GIF 검색은 아직 준비 중이에요.'**
  String get chatGifNotReady;

  /// No description provided for @chatLeaveConfirm.
  ///
  /// In ko, this message translates to:
  /// **'대화방을 나가면 대화 내용이 모두 사라지고 되돌릴 수 없어요. 나갈까요?'**
  String get chatLeaveConfirm;

  /// No description provided for @chatInputHint.
  ///
  /// In ko, this message translates to:
  /// **'메시지를 입력해 주세요'**
  String get chatInputHint;

  /// No description provided for @chatMenuProfile.
  ///
  /// In ko, this message translates to:
  /// **'프로필 보기'**
  String get chatMenuProfile;

  /// No description provided for @chatMenuFriendRequest.
  ///
  /// In ko, this message translates to:
  /// **'친구 신청'**
  String get chatMenuFriendRequest;

  /// No description provided for @chatMenuReport.
  ///
  /// In ko, this message translates to:
  /// **'신고하기'**
  String get chatMenuReport;

  /// No description provided for @chatMenuBlock.
  ///
  /// In ko, this message translates to:
  /// **'차단하기'**
  String get chatMenuBlock;

  /// No description provided for @chatMenuLeave.
  ///
  /// In ko, this message translates to:
  /// **'대화방 나가기'**
  String get chatMenuLeave;

  /// No description provided for @chatTranslatePass.
  ///
  /// In ko, this message translates to:
  /// **'번역'**
  String get chatTranslatePass;

  /// No description provided for @chatTranslateUnlimited.
  ///
  /// In ko, this message translates to:
  /// **'무제한'**
  String get chatTranslateUnlimited;

  /// No description provided for @chatDateToday.
  ///
  /// In ko, this message translates to:
  /// **'오늘'**
  String get chatDateToday;

  /// No description provided for @chatDateYesterday.
  ///
  /// In ko, this message translates to:
  /// **'어제'**
  String get chatDateYesterday;

  /// No description provided for @translateNotReady.
  ///
  /// In ko, this message translates to:
  /// **'준비 중'**
  String get translateNotReady;

  /// count는 서버가 준 남은 무료 자리 수
  ///
  /// In ko, this message translates to:
  /// **'무료 {count}회'**
  String translateFreeLeft(int count);

  /// No description provided for @translateHours.
  ///
  /// In ko, this message translates to:
  /// **'{hours}시간'**
  String translateHours(int hours);

  /// No description provided for @translateCommentExhausted.
  ///
  /// In ko, this message translates to:
  /// **'무료 번역을 모두 사용했어요. 번역 기능을 계속 사용하시려면 자동 번역 패스를 이용해 주세요.'**
  String get translateCommentExhausted;

  /// No description provided for @translateRoomExhausted.
  ///
  /// In ko, this message translates to:
  /// **'무료 번역을 모두 사용했어요.\n프라임 멤버십 구독 시 모든 대화에서 자동 번역을 이용할 수 있어요.'**
  String get translateRoomExhausted;

  /// No description provided for @translateProviderNotReady.
  ///
  /// In ko, this message translates to:
  /// **'번역 기능은 아직 준비 중이에요.'**
  String get translateProviderNotReady;

  /// No description provided for @voiceQuotaExhausted.
  ///
  /// In ko, this message translates to:
  /// **'무료 음성 메시지를 모두 사용했어요.\n프라임 멤버십 구독 시 음성 메시지를 계속 이용할 수 있어요.'**
  String get voiceQuotaExhausted;

  /// No description provided for @chatFriendRequestSent.
  ///
  /// In ko, this message translates to:
  /// **'친구 요청을 보냈어요. 상대가 수락하면 친구가 돼요.'**
  String get chatFriendRequestSent;

  /// No description provided for @chatFriendAccepted.
  ///
  /// In ko, this message translates to:
  /// **'{nickname}님과 친구가 됐어요.'**
  String chatFriendAccepted(String nickname);

  /// No description provided for @chatReportDone.
  ///
  /// In ko, this message translates to:
  /// **'신고가 접수됐어요. 대화가 종료됩니다.'**
  String get chatReportDone;

  /// No description provided for @chatBlockDone.
  ///
  /// In ko, this message translates to:
  /// **'{nickname}님을 차단했어요.'**
  String chatBlockDone(String nickname);

  /// No description provided for @friendsTitle.
  ///
  /// In ko, this message translates to:
  /// **'친구'**
  String get friendsTitle;

  /// No description provided for @friendsTabList.
  ///
  /// In ko, this message translates to:
  /// **'친구 목록'**
  String get friendsTabList;

  /// No description provided for @friendsRequestsEmpty.
  ///
  /// In ko, this message translates to:
  /// **'받은 친구 신청이 없어요.'**
  String get friendsRequestsEmpty;

  /// 친구 카드의 마지막 접속 표시. time에는 "1시간 전" 같은 문구가 들어간다
  ///
  /// In ko, this message translates to:
  /// **'{time} 접속'**
  String friendsLastSeen(String time);

  /// No description provided for @friendsNeverSeen.
  ///
  /// In ko, this message translates to:
  /// **'접속 기록 없음'**
  String get friendsNeverSeen;

  /// No description provided for @friendsOnlineNowLabel.
  ///
  /// In ko, this message translates to:
  /// **'지금 접속 중 '**
  String get friendsOnlineNowLabel;

  /// No description provided for @friendsOnlineCount.
  ///
  /// In ko, this message translates to:
  /// **'{count}명'**
  String friendsOnlineCount(int count);

  /// No description provided for @friendsRequestsReceived.
  ///
  /// In ko, this message translates to:
  /// **'받은 친구 요청 {count}'**
  String friendsRequestsReceived(int count);

  /// No description provided for @friendsLoadFailed.
  ///
  /// In ko, this message translates to:
  /// **'친구 목록을 불러오지 못했어요.'**
  String get friendsLoadFailed;

  /// [친구 관리] 팝업 — 이 친구를 친구 목록 맨 위에 고정한다(기획 7-1)
  ///
  /// In ko, this message translates to:
  /// **'목록 상단 고정'**
  String get friendMenuPin;

  /// [친구 관리] 팝업 — 이미 고정한 친구일 때 같은 자리에 뜨는 해제 메뉴
  ///
  /// In ko, this message translates to:
  /// **'상단 고정 해제'**
  String get friendMenuUnpin;

  /// No description provided for @friendsEmpty.
  ///
  /// In ko, this message translates to:
  /// **'아직 친구가 없어요.'**
  String get friendsEmpty;

  /// No description provided for @friendsEmptyHint.
  ///
  /// In ko, this message translates to:
  /// **'대화를 나눈 상대에게 채팅창 메뉴에서 친구 요청을 보내보세요.'**
  String get friendsEmptyHint;

  /// No description provided for @friendsAccepted.
  ///
  /// In ko, this message translates to:
  /// **'친구가 되었어요. 이제 언제든 대화할 수 있어요.'**
  String get friendsAccepted;

  /// No description provided for @friendsRejected.
  ///
  /// In ko, this message translates to:
  /// **'요청을 거절했어요.'**
  String get friendsRejected;

  /// No description provided for @friendsRequestSent.
  ///
  /// In ko, this message translates to:
  /// **'친구 요청을 보냈어요.'**
  String get friendsRequestSent;

  /// No description provided for @friendRequestTitle.
  ///
  /// In ko, this message translates to:
  /// **'친구 신청'**
  String get friendRequestTitle;

  /// max는 화면의 입력 한도. 실제 검사는 서버가 한다(app.friend.request-message-max-length)
  ///
  /// In ko, this message translates to:
  /// **'{nickname}님에게 친구 신청과 함께\n메시지를 보내세요. (최대 {max}자)'**
  String friendRequestPrompt(String nickname, int max);

  /// No description provided for @friendRequestHint.
  ///
  /// In ko, this message translates to:
  /// **'메시지를 입력하세요 (선택)'**
  String get friendRequestHint;

  /// No description provided for @friendRequestNotice.
  ///
  /// In ko, this message translates to:
  /// **'상대방이 친구 신청을 수락해야 친구가 될 수 있습니다.'**
  String get friendRequestNotice;

  /// No description provided for @friendRequestIncomingTitle.
  ///
  /// In ko, this message translates to:
  /// **'친구 신청이 도착했어요'**
  String get friendRequestIncomingTitle;

  /// No description provided for @friendRequestIncomingBody.
  ///
  /// In ko, this message translates to:
  /// **'{nickname}님과 한 걸음 더 가까워져 보세요.\n친구가 되면 서로의 최신 포스트를 만나고,\n언제든지 편하게 이야기를 나눌 수 있어요.'**
  String friendRequestIncomingBody(String nickname);

  /// No description provided for @friendsRoomNotFound.
  ///
  /// In ko, this message translates to:
  /// **'대화방을 찾을 수 없어요. 새로고침해 주세요.'**
  String get friendsRoomNotFound;

  /// No description provided for @friendsDeleteConfirm.
  ///
  /// In ko, this message translates to:
  /// **'{nickname}님을 친구에서 삭제할까요?'**
  String friendsDeleteConfirm(String nickname);

  /// No description provided for @friendsDeleteDetail.
  ///
  /// In ko, this message translates to:
  /// **'상시 대화방도 함께 종료돼요.'**
  String get friendsDeleteDetail;

  /// No description provided for @filterAge.
  ///
  /// In ko, this message translates to:
  /// **'나이'**
  String get filterAge;

  /// No description provided for @filterCountry.
  ///
  /// In ko, this message translates to:
  /// **'국가'**
  String get filterCountry;

  /// No description provided for @statusOnline.
  ///
  /// In ko, this message translates to:
  /// **'온라인'**
  String get statusOnline;

  /// No description provided for @statusOffline.
  ///
  /// In ko, this message translates to:
  /// **'오프라인'**
  String get statusOffline;

  /// No description provided for @friendPostTitle.
  ///
  /// In ko, this message translates to:
  /// **'오늘의 포스트'**
  String get friendPostTitle;

  /// No description provided for @friendPostLoadFailed.
  ///
  /// In ko, this message translates to:
  /// **'포스트를 불러오지 못했어요.'**
  String get friendPostLoadFailed;

  /// No description provided for @friendPostMessage.
  ///
  /// In ko, this message translates to:
  /// **'메시지'**
  String get friendPostMessage;

  /// No description provided for @friendPostSendMessage.
  ///
  /// In ko, this message translates to:
  /// **'메시지 보내기'**
  String get friendPostSendMessage;

  /// No description provided for @postInfoMenuProfile.
  ///
  /// In ko, this message translates to:
  /// **'프로필 보기'**
  String get postInfoMenuProfile;

  /// No description provided for @postInfoMenuUnfriend.
  ///
  /// In ko, this message translates to:
  /// **'친구 해제'**
  String get postInfoMenuUnfriend;

  /// No description provided for @postInfoLoadFailed.
  ///
  /// In ko, this message translates to:
  /// **'상대 정보를 불러오지 못했어요.'**
  String get postInfoLoadFailed;

  /// No description provided for @postInfoNoPost.
  ///
  /// In ko, this message translates to:
  /// **'오늘 올린 포스트가 없어요.'**
  String get postInfoNoPost;

  /// No description provided for @postInfoChat.
  ///
  /// In ko, this message translates to:
  /// **'대화하기'**
  String get postInfoChat;

  /// No description provided for @postInfoRequestChat.
  ///
  /// In ko, this message translates to:
  /// **'대화 신청'**
  String get postInfoRequestChat;

  /// No description provided for @postInfoFriendAdd.
  ///
  /// In ko, this message translates to:
  /// **'친구 신청'**
  String get postInfoFriendAdd;

  /// No description provided for @postInfoFriendPending.
  ///
  /// In ko, this message translates to:
  /// **'신청 대기'**
  String get postInfoFriendPending;

  /// No description provided for @postInfoFriendIncoming.
  ///
  /// In ko, this message translates to:
  /// **'친구 수락'**
  String get postInfoFriendIncoming;

  /// No description provided for @postInfoFriendLabel.
  ///
  /// In ko, this message translates to:
  /// **'친구'**
  String get postInfoFriendLabel;

  /// No description provided for @postInfoProfileTitle.
  ///
  /// In ko, this message translates to:
  /// **'{nickname}님의 프로필'**
  String postInfoProfileTitle(String nickname);

  /// No description provided for @postInfoRegions.
  ///
  /// In ko, this message translates to:
  /// **'활동 지역'**
  String get postInfoRegions;

  /// No description provided for @profileTitle.
  ///
  /// In ko, this message translates to:
  /// **'프로필'**
  String get profileTitle;

  /// No description provided for @photoSheetProfileTitle.
  ///
  /// In ko, this message translates to:
  /// **'프로필 사진 변경'**
  String get photoSheetProfileTitle;

  /// No description provided for @photoSheetProfileSubtitle.
  ///
  /// In ko, this message translates to:
  /// **'멋진 사진으로 프로필을 업데이트하고\n더 많은 매치를 만나보세요!'**
  String get photoSheetProfileSubtitle;

  /// No description provided for @photoSheetPostTitle.
  ///
  /// In ko, this message translates to:
  /// **'포스트 사진 등록'**
  String get photoSheetPostTitle;

  /// No description provided for @photoSheetPostSubtitle.
  ///
  /// In ko, this message translates to:
  /// **'오늘 밤의 순간을 남겨보세요.'**
  String get photoSheetPostSubtitle;

  /// No description provided for @photoSourceGallery.
  ///
  /// In ko, this message translates to:
  /// **'앨범에서 선택'**
  String get photoSourceGallery;

  /// No description provided for @photoSourceCamera.
  ///
  /// In ko, this message translates to:
  /// **'카메라 촬영'**
  String get photoSourceCamera;

  /// No description provided for @photoSourceRemove.
  ///
  /// In ko, this message translates to:
  /// **'프로필 사진 제거'**
  String get photoSourceRemove;

  /// No description provided for @photoSourceGalleryPassOnly.
  ///
  /// In ko, this message translates to:
  /// **'앨범 패스가 있어야 이용할 수 있어요'**
  String get photoSourceGalleryPassOnly;

  /// No description provided for @profilePrimeBenefitTranslate.
  ///
  /// In ko, this message translates to:
  /// **'자동 번역 무제한'**
  String get profilePrimeBenefitTranslate;

  /// No description provided for @profileIntro.
  ///
  /// In ko, this message translates to:
  /// **'소개 한마디'**
  String get profileIntro;

  /// No description provided for @profileInterests.
  ///
  /// In ko, this message translates to:
  /// **'관심사'**
  String get profileInterests;

  /// No description provided for @profileLogout.
  ///
  /// In ko, this message translates to:
  /// **'로그아웃'**
  String get profileLogout;

  /// No description provided for @profileCreatePhotoDesc.
  ///
  /// In ko, this message translates to:
  /// **'얼굴 사진과 나를 표현할 사진 한 장씩을 담아 주세요.'**
  String get profileCreatePhotoDesc;

  /// No description provided for @profileCreateIntroDesc.
  ///
  /// In ko, this message translates to:
  /// **'당신에 대해 간단히 소개해 주세요.'**
  String get profileCreateIntroDesc;

  /// No description provided for @profileCreateIntroHint.
  ///
  /// In ko, this message translates to:
  /// **'취미나 관심사, 좋아하는 것 등을 알려 주세요.'**
  String get profileCreateIntroHint;

  /// No description provided for @profileCreateInterestsDesc.
  ///
  /// In ko, this message translates to:
  /// **'내가 좋아하는 것들을 최대 {max}개까지 선택해 주세요.'**
  String profileCreateInterestsDesc(int max);

  /// No description provided for @profileCreateRegionDesc.
  ///
  /// In ko, this message translates to:
  /// **'내가 주로 활동하고 있는 지역을 선택해 주세요.'**
  String get profileCreateRegionDesc;

  /// No description provided for @profileIntroLimit.
  ///
  /// In ko, this message translates to:
  /// **'자기소개 작성은 최대 {max}자까지만 입력할 수 있어요.'**
  String profileIntroLimit(int max);

  /// No description provided for @interestsEditTitle.
  ///
  /// In ko, this message translates to:
  /// **'관심사 등록'**
  String get interestsEditTitle;

  /// No description provided for @interestsEditSubtitle.
  ///
  /// In ko, this message translates to:
  /// **'요즘 어떤 것에 꽂혀 계시나요? 취향을 공유해 보세요!'**
  String get interestsEditSubtitle;

  /// No description provided for @interestsEditSelected.
  ///
  /// In ko, this message translates to:
  /// **'선택된 관심사 ({count}/{max})'**
  String interestsEditSelected(int count, int max);

  /// No description provided for @interestsEditEmpty.
  ///
  /// In ko, this message translates to:
  /// **'관심사를 선택해 주세요.'**
  String get interestsEditEmpty;

  /// No description provided for @interestsEditReset.
  ///
  /// In ko, this message translates to:
  /// **'전체 초기화'**
  String get interestsEditReset;

  /// No description provided for @interestsEditSave.
  ///
  /// In ko, this message translates to:
  /// **'저장하기 ({count}/{max})'**
  String interestsEditSave(int count, int max);

  /// No description provided for @interestsEditLimit.
  ///
  /// In ko, this message translates to:
  /// **'관심사 등록은 {max}개까지만 선택할 수 있습니다.'**
  String interestsEditLimit(int max);

  /// No description provided for @regionsEditTitle.
  ///
  /// In ko, this message translates to:
  /// **'지역 선택'**
  String get regionsEditTitle;

  /// No description provided for @regionsEditSubtitle.
  ///
  /// In ko, this message translates to:
  /// **'국가와 지역을 선택해주세요. (최대 {max}곳)'**
  String regionsEditSubtitle(int max);

  /// No description provided for @regionsEditOfCountry.
  ///
  /// In ko, this message translates to:
  /// **'의 주요 지역'**
  String get regionsEditOfCountry;

  /// No description provided for @regionsEditSelected.
  ///
  /// In ko, this message translates to:
  /// **'선택한 지역'**
  String get regionsEditSelected;

  /// No description provided for @regionsEditApply.
  ///
  /// In ko, this message translates to:
  /// **'적용하기'**
  String get regionsEditApply;

  /// No description provided for @regionsEditLimit.
  ///
  /// In ko, this message translates to:
  /// **'지역 선택은 {max}군데만 선택할 수 있습니다.'**
  String regionsEditLimit(int max);

  /// No description provided for @commonNone.
  ///
  /// In ko, this message translates to:
  /// **'없음'**
  String get commonNone;

  /// No description provided for @storeKindPostBoost.
  ///
  /// In ko, this message translates to:
  /// **'포스트 부스트'**
  String get storeKindPostBoost;

  /// No description provided for @storeKindAlbumPass.
  ///
  /// In ko, this message translates to:
  /// **'포스트 앨범 패스'**
  String get storeKindAlbumPass;

  /// No description provided for @storeKindTranslatePass.
  ///
  /// In ko, this message translates to:
  /// **'자동 번역 패스'**
  String get storeKindTranslatePass;

  /// No description provided for @storeDescPostBoost.
  ///
  /// In ko, this message translates to:
  /// **'다른 사람보다 우선적으로 포스트 사진을 추천해드려요!'**
  String get storeDescPostBoost;

  /// No description provided for @storeDescAlbumPass.
  ///
  /// In ko, this message translates to:
  /// **'여러 장의 사진을 자유롭게 업로드! 시간 제한 없이, 카메라와 갤러리 사진 모두 사용할 수 있어요.'**
  String get storeDescAlbumPass;

  /// No description provided for @storeDescTranslatePass.
  ///
  /// In ko, this message translates to:
  /// **'모든 메시지를 자동으로 번역해 언어 장벽 없이 소통!'**
  String get storeDescTranslatePass;

  /// No description provided for @storeOptionBoost.
  ///
  /// In ko, this message translates to:
  /// **'1시간, {quantity}매'**
  String storeOptionBoost(int quantity);

  /// No description provided for @storeOptionDays.
  ///
  /// In ko, this message translates to:
  /// **'{days}일'**
  String storeOptionDays(int days);

  /// No description provided for @lunaItemBoost.
  ///
  /// In ko, this message translates to:
  /// **'포스트 부스트'**
  String get lunaItemBoost;

  /// No description provided for @lunaItemAlbum.
  ///
  /// In ko, this message translates to:
  /// **'포스트 앨범'**
  String get lunaItemAlbum;

  /// No description provided for @lunaItemTrans.
  ///
  /// In ko, this message translates to:
  /// **'자동 번역'**
  String get lunaItemTrans;

  /// No description provided for @lunaItemCount.
  ///
  /// In ko, this message translates to:
  /// **'{item} {count}개'**
  String lunaItemCount(String item, int count);

  /// No description provided for @lunaItemDays.
  ///
  /// In ko, this message translates to:
  /// **'{item} {days}일'**
  String lunaItemDays(String item, int days);

  /// No description provided for @lunaPurchasedTitle.
  ///
  /// In ko, this message translates to:
  /// **'구매가 완료되었어요!'**
  String get lunaPurchasedTitle;

  /// No description provided for @shopDescBoost.
  ///
  /// In ko, this message translates to:
  /// **'포스트에 추천 마크를 붙이고 1시간 동안 우선 노출해요.\n더 많은 관심과 매칭 기회를 만나 보세요.'**
  String get shopDescBoost;

  /// No description provided for @shopDescAlbum.
  ///
  /// In ko, this message translates to:
  /// **'포스트를 최대 {count}장까지 등록하고, 무지개빛 테두리로\n꾸며 보세요. 모든 포스트를 제한 없이 감상하세요.'**
  String shopDescAlbum(int count);

  /// No description provided for @shopDescTrans.
  ///
  /// In ko, this message translates to:
  /// **'언어 걱정 없이 대화와 댓글을 자동으로 번역해요.\n정해진 기간 동안 편리하게 이용해 보세요.'**
  String get shopDescTrans;

  /// No description provided for @shopTagFirst.
  ///
  /// In ko, this message translates to:
  /// **'부담 없이 이용하기'**
  String get shopTagFirst;

  /// No description provided for @shopTagSecond.
  ///
  /// In ko, this message translates to:
  /// **'가성비 최고!'**
  String get shopTagSecond;

  /// No description provided for @shopUnitCount.
  ///
  /// In ko, this message translates to:
  /// **'개'**
  String get shopUnitCount;

  /// No description provided for @shopUnitDays.
  ///
  /// In ko, this message translates to:
  /// **'일'**
  String get shopUnitDays;

  /// No description provided for @shopPrice.
  ///
  /// In ko, this message translates to:
  /// **'₩{price}'**
  String shopPrice(String price);

  /// No description provided for @shopDiscountPercent.
  ///
  /// In ko, this message translates to:
  /// **'{percent}%'**
  String shopDiscountPercent(int percent);

  /// No description provided for @shopOr.
  ///
  /// In ko, this message translates to:
  /// **'또는'**
  String get shopOr;

  /// No description provided for @shopUseInfo.
  ///
  /// In ko, this message translates to:
  /// **'사용 정보'**
  String get shopUseInfo;

  /// No description provided for @shopBoostUseTitle.
  ///
  /// In ko, this message translates to:
  /// **'포스트 부스트 1개를 사용합니다.'**
  String get shopBoostUseTitle;

  /// No description provided for @shopBoostUseBody.
  ///
  /// In ko, this message translates to:
  /// **'해당 포스트 사진들이 1시간 동안\n더 많은 사람에게 우선 노출됩니다.'**
  String get shopBoostUseBody;

  /// No description provided for @primePurchasedName.
  ///
  /// In ko, this message translates to:
  /// **'프라임 멤버십 {months}개월'**
  String primePurchasedName(int months);

  /// No description provided for @primePurchasedHead.
  ///
  /// In ko, this message translates to:
  /// **'프라임 멤버십 혜택'**
  String get primePurchasedHead;

  /// No description provided for @lunaRemainDays.
  ///
  /// In ko, this message translates to:
  /// **'{days}일'**
  String lunaRemainDays(int days);

  /// No description provided for @lunaRemainMinutes.
  ///
  /// In ko, this message translates to:
  /// **'{minutes}분'**
  String lunaRemainMinutes(int minutes);

  /// No description provided for @lunaBenefitHeadBoost.
  ///
  /// In ko, this message translates to:
  /// **'포스트 부스트 혜택 (1시간)'**
  String get lunaBenefitHeadBoost;

  /// No description provided for @lunaBenefitHeadAlbum.
  ///
  /// In ko, this message translates to:
  /// **'포스트 앨범 혜택'**
  String get lunaBenefitHeadAlbum;

  /// No description provided for @lunaBenefitHeadTrans.
  ///
  /// In ko, this message translates to:
  /// **'자동 번역 혜택'**
  String get lunaBenefitHeadTrans;

  /// No description provided for @lunaBoostBenefit1.
  ///
  /// In ko, this message translates to:
  /// **'포스트 사진 우선 노출'**
  String get lunaBoostBenefit1;

  /// No description provided for @lunaBoostBenefit1Desc.
  ///
  /// In ko, this message translates to:
  /// **'포스트 사진을 1시간 동안 더 많은 사람에게\n우선적으로 노출해요.'**
  String get lunaBoostBenefit1Desc;

  /// No description provided for @lunaBoostBenefit2.
  ///
  /// In ko, this message translates to:
  /// **'포스트 사진에 추천 마크(PICK) 표시'**
  String get lunaBoostBenefit2;

  /// No description provided for @lunaBoostBenefit2Desc.
  ///
  /// In ko, this message translates to:
  /// **'자신의 포스트 사진에 특별한 추천 마크(PICK)\n가 표시되어 더 눈에 띄게 노출돼요.'**
  String get lunaBoostBenefit2Desc;

  /// No description provided for @lunaBoostBenefit3.
  ///
  /// In ko, this message translates to:
  /// **'더 많은 관심과 반응 확보'**
  String get lunaBoostBenefit3;

  /// No description provided for @lunaBoostBenefit3Desc.
  ///
  /// In ko, this message translates to:
  /// **'포스트가 더 많은 사람에게 노출되어, 더 많은\n관심과 반응을 받을 기회가 늘어나요.'**
  String get lunaBoostBenefit3Desc;

  /// No description provided for @lunaAlbumBenefit1.
  ///
  /// In ko, this message translates to:
  /// **'포스트 사진 최대 {count}장 등록'**
  String lunaAlbumBenefit1(int count);

  /// No description provided for @lunaAlbumBenefit1Desc.
  ///
  /// In ko, this message translates to:
  /// **'하나의 포스트에 사진을 최대 {count}장까지 등록해\n더 풍성하게 일상을 공유해 보세요.'**
  String lunaAlbumBenefit1Desc(int count);

  /// No description provided for @lunaAlbumBenefit2.
  ///
  /// In ko, this message translates to:
  /// **'무지개빛 사진 테두리'**
  String get lunaAlbumBenefit2;

  /// No description provided for @lunaAlbumBenefit2Desc.
  ///
  /// In ko, this message translates to:
  /// **'포스트 사진 테두리를 아름다운 무지개빛으로\n꾸며 나만의 포스트를 완성해 보세요.'**
  String get lunaAlbumBenefit2Desc;

  /// No description provided for @lunaAlbumBenefit3.
  ///
  /// In ko, this message translates to:
  /// **'모든 포스트 제한 없이 열람'**
  String get lunaAlbumBenefit3;

  /// No description provided for @lunaAlbumBenefit3Desc.
  ///
  /// In ko, this message translates to:
  /// **'다른 사람들이 올린 모든 포스트를 제한 없이\n열람하고 다양한 일상을 감상할 수 있어요.'**
  String get lunaAlbumBenefit3Desc;

  /// No description provided for @lunaTransBenefit1.
  ///
  /// In ko, this message translates to:
  /// **'대화 자동 번역'**
  String get lunaTransBenefit1;

  /// No description provided for @lunaTransBenefit1Desc.
  ///
  /// In ko, this message translates to:
  /// **'채팅 내용을 원하는 언어로 자동 번역해\n언어가 달라도 편리하게 대화할 수 있어요.'**
  String get lunaTransBenefit1Desc;

  /// No description provided for @lunaTransBenefit2.
  ///
  /// In ko, this message translates to:
  /// **'댓글 자동 번역'**
  String get lunaTransBenefit2;

  /// No description provided for @lunaTransBenefit2Desc.
  ///
  /// In ko, this message translates to:
  /// **'포스트 댓글도 자동으로 번역해\n다른 사람들의 이야기를 쉽게 이해해요.'**
  String get lunaTransBenefit2Desc;

  /// No description provided for @lunaTransBenefit3.
  ///
  /// In ko, this message translates to:
  /// **'언어 걱정 없는 소통'**
  String get lunaTransBenefit3;

  /// No description provided for @lunaTransBenefit3Desc.
  ///
  /// In ko, this message translates to:
  /// **'번역 기능으로 한국어와 일본어 대화를\n더 편리하고 자연스럽게 이어가 보세요.'**
  String get lunaTransBenefit3Desc;

  /// No description provided for @storeLoadFailed.
  ///
  /// In ko, this message translates to:
  /// **'상품을 불러오지 못했어요.'**
  String get storeLoadFailed;

  /// No description provided for @boostStock.
  ///
  /// In ko, this message translates to:
  /// **'보유 {count}매'**
  String boostStock(int count);

  /// No description provided for @passDays.
  ///
  /// In ko, this message translates to:
  /// **'{days}일'**
  String passDays(int days);

  /// No description provided for @primePlanSection.
  ///
  /// In ko, this message translates to:
  /// **'요금제 선택하기'**
  String get primePlanSection;

  /// No description provided for @primeCancelDone.
  ///
  /// In ko, this message translates to:
  /// **'자동 갱신을 해지했어요.'**
  String get primeCancelDone;

  /// No description provided for @commonUnsubscribe.
  ///
  /// In ko, this message translates to:
  /// **'해지'**
  String get commonUnsubscribe;

  /// No description provided for @primeBenefitsSection.
  ///
  /// In ko, this message translates to:
  /// **'PRIME 혜택'**
  String get primeBenefitsSection;

  /// No description provided for @primeSubscriptionNotice.
  ///
  /// In ko, this message translates to:
  /// **'구독 서비스는 동일한 기간, 동일한 가격으로 자동 갱신되며,\n회원님이 언제든 구독을 해지할 수 있습니다.'**
  String get primeSubscriptionNotice;

  /// No description provided for @primeSubInfoSection.
  ///
  /// In ko, this message translates to:
  /// **'구독 정보'**
  String get primeSubInfoSection;

  /// No description provided for @primeProductName.
  ///
  /// In ko, this message translates to:
  /// **'PRIME {months}개월'**
  String primeProductName(int months);

  /// No description provided for @primeInfoPrice.
  ///
  /// In ko, this message translates to:
  /// **'구독 요금'**
  String get primeInfoPrice;

  /// No description provided for @primeInfoStart.
  ///
  /// In ko, this message translates to:
  /// **'구독 시작일'**
  String get primeInfoStart;

  /// No description provided for @primeInfoNextBilling.
  ///
  /// In ko, this message translates to:
  /// **'다음 결제일'**
  String get primeInfoNextBilling;

  /// No description provided for @primeInfoEndDate.
  ///
  /// In ko, this message translates to:
  /// **'이용 종료일'**
  String get primeInfoEndDate;

  /// No description provided for @primeMonthlyPrice.
  ///
  /// In ko, this message translates to:
  /// **'월 {price}원'**
  String primeMonthlyPrice(String price);

  /// No description provided for @primeBuyPrice.
  ///
  /// In ko, this message translates to:
  /// **'₩{price}'**
  String primeBuyPrice(String price);

  /// No description provided for @primeManageNotice.
  ///
  /// In ko, this message translates to:
  /// **'구독을 해지해도 현재 구독 기간까지\nPRIME 혜택을 계속 이용할 수 있습니다.'**
  String get primeManageNotice;

  /// No description provided for @primeCanceledNotice.
  ///
  /// In ko, this message translates to:
  /// **'{date}까지 프라임 멤버십 혜택을 이용할 수 있으며,\n이후에는 자동으로 일반 회원으로 전환됩니다.'**
  String primeCanceledNotice(String date);

  /// No description provided for @primeCancelTitle.
  ///
  /// In ko, this message translates to:
  /// **'프라임 구독을 해지할까요?'**
  String get primeCancelTitle;

  /// No description provided for @primeCancelBody.
  ///
  /// In ko, this message translates to:
  /// **'해지 신청 시 다음 결제일부터\n자동 결제가 진행되지 않으며,\n현재 구독 기간인 {date}까지는\n프라임 혜택을 계속 이용할 수 있습니다.'**
  String primeCancelBody(String date);

  /// No description provided for @primeResumeDone.
  ///
  /// In ko, this message translates to:
  /// **'해지 신청을 취소했어요. 다음 결제일에 자동 갱신돼요.'**
  String get primeResumeDone;

  /// No description provided for @primeBenefitAlbum.
  ///
  /// In ko, this message translates to:
  /// **'포스트 앨범 패스 무제한'**
  String get primeBenefitAlbum;

  /// No description provided for @primeBenefitAlbumDesc.
  ///
  /// In ko, this message translates to:
  /// **'구독 기간 동안 포스트 앨범을 제한 없이\n이용할 수 있어요.'**
  String get primeBenefitAlbumDesc;

  /// No description provided for @primeBenefitBoost.
  ///
  /// In ko, this message translates to:
  /// **'매달 포스트 부스트 {count}개'**
  String primeBenefitBoost(int count);

  /// No description provided for @primeBenefitBoostDesc.
  ///
  /// In ko, this message translates to:
  /// **'포스트를 1시간 동안 더 많은 사람에게\n우선적으로 노출해요.'**
  String get primeBenefitBoostDesc;

  /// No description provided for @primeBenefitChat.
  ///
  /// In ko, this message translates to:
  /// **'대화 신청 및 음성 메시지 무제한'**
  String get primeBenefitChat;

  /// No description provided for @primeBenefitChatDesc.
  ///
  /// In ko, this message translates to:
  /// **'마음에 드는 상대에게 제한 없이 대화를 신청해요.'**
  String get primeBenefitChatDesc;

  /// No description provided for @primeBenefitTranslate.
  ///
  /// In ko, this message translates to:
  /// **'자동 번역 무제한'**
  String get primeBenefitTranslate;

  /// No description provided for @primeBenefitTranslateDesc.
  ///
  /// In ko, this message translates to:
  /// **'채팅과 댓글을 편리하게 번역해 소통해요.'**
  String get primeBenefitTranslateDesc;

  /// No description provided for @primeBenefitNoAds.
  ///
  /// In ko, this message translates to:
  /// **'광고 제거'**
  String get primeBenefitNoAds;

  /// No description provided for @primeBenefitNoAdsDesc.
  ///
  /// In ko, this message translates to:
  /// **'앱 이용 중 표시되는 광고가 제거돼요.'**
  String get primeBenefitNoAdsDesc;

  /// No description provided for @navPost.
  ///
  /// In ko, this message translates to:
  /// **'포스트'**
  String get navPost;

  /// No description provided for @navGarden.
  ///
  /// In ko, this message translates to:
  /// **'달빛가든'**
  String get navGarden;

  /// No description provided for @navChat.
  ///
  /// In ko, this message translates to:
  /// **'대화방'**
  String get navChat;

  /// No description provided for @navFriend.
  ///
  /// In ko, this message translates to:
  /// **'친구'**
  String get navFriend;

  /// No description provided for @navProfile.
  ///
  /// In ko, this message translates to:
  /// **'프로필'**
  String get navProfile;

  /// No description provided for @blockConfirmSuffix.
  ///
  /// In ko, this message translates to:
  /// **'님을 차단하시겠습니까?'**
  String get blockConfirmSuffix;

  /// No description provided for @blockDescription.
  ///
  /// In ko, this message translates to:
  /// **'차단하면 상대방과의 채팅이 중단되고,\n상대방은 더 이상 나에게 메시지를 보낼 수 없습니다.'**
  String get blockDescription;

  /// No description provided for @blockEffectChat.
  ///
  /// In ko, this message translates to:
  /// **'채팅 차단'**
  String get blockEffectChat;

  /// No description provided for @blockEffectChatDesc.
  ///
  /// In ko, this message translates to:
  /// **'상대방과의 채팅이 중단되며,\n더 이상 메시지를 주고받을 수 없습니다.'**
  String get blockEffectChatDesc;

  /// No description provided for @blockEffectProfile.
  ///
  /// In ko, this message translates to:
  /// **'프로필 비공개'**
  String get blockEffectProfile;

  /// No description provided for @blockEffectProfileDesc.
  ///
  /// In ko, this message translates to:
  /// **'상대방이 내 프로필과 소식을\n볼 수 없게 됩니다.'**
  String get blockEffectProfileDesc;

  /// No description provided for @blockAction.
  ///
  /// In ko, this message translates to:
  /// **'차단하기'**
  String get blockAction;

  /// No description provided for @reportSelectReason.
  ///
  /// In ko, this message translates to:
  /// **'신고 이유를 선택해주세요.'**
  String get reportSelectReason;

  /// No description provided for @reportPrivacyNotice.
  ///
  /// In ko, this message translates to:
  /// **'공유해 주신 내용은 안전을 위해\n철저히 비밀로 유지됩니다.'**
  String get reportPrivacyNotice;

  /// No description provided for @reportDetailHint.
  ///
  /// In ko, this message translates to:
  /// **'어떤 점이 문제였는지 알려주세요.'**
  String get reportDetailHint;

  /// No description provided for @reportWarning.
  ///
  /// In ko, this message translates to:
  /// **'신고하면 {nickname}님과의 대화가 종료되고 친구 관계도 해제돼요.'**
  String reportWarning(String nickname);

  /// No description provided for @reportAction.
  ///
  /// In ko, this message translates to:
  /// **'신고하기'**
  String get reportAction;

  /// No description provided for @reportReasonIllegalAd.
  ///
  /// In ko, this message translates to:
  /// **'불법 광고 및 홍보'**
  String get reportReasonIllegalAd;

  /// No description provided for @reportReasonRomanceScam.
  ///
  /// In ko, this message translates to:
  /// **'로맨스 스캠 (연애 사기)'**
  String get reportReasonRomanceScam;

  /// No description provided for @reportReasonSexualDeepfake.
  ///
  /// In ko, this message translates to:
  /// **'허위 합성/편집한 성인물'**
  String get reportReasonSexualDeepfake;

  /// No description provided for @reportReasonAbusive.
  ///
  /// In ko, this message translates to:
  /// **'욕설 및 비매너'**
  String get reportReasonAbusive;

  /// No description provided for @reportReasonCoercion.
  ///
  /// In ko, this message translates to:
  /// **'강요 및 협박'**
  String get reportReasonCoercion;

  /// No description provided for @reportReasonPrivacyLeak.
  ///
  /// In ko, this message translates to:
  /// **'개인정보 유출'**
  String get reportReasonPrivacyLeak;

  /// No description provided for @reportReasonOther.
  ///
  /// In ko, this message translates to:
  /// **'기타'**
  String get reportReasonOther;

  /// No description provided for @interestGroupHobby.
  ///
  /// In ko, this message translates to:
  /// **'취미'**
  String get interestGroupHobby;

  /// No description provided for @interestGroupLifestyle.
  ///
  /// In ko, this message translates to:
  /// **'라이프스타일'**
  String get interestGroupLifestyle;

  /// No description provided for @interestGroupCulture.
  ///
  /// In ko, this message translates to:
  /// **'문화/엔터테인먼트'**
  String get interestGroupCulture;

  /// No description provided for @interestGroupSports.
  ///
  /// In ko, this message translates to:
  /// **'스포츠'**
  String get interestGroupSports;

  /// No description provided for @interestTravel.
  ///
  /// In ko, this message translates to:
  /// **'여행'**
  String get interestTravel;

  /// No description provided for @interestPhoto.
  ///
  /// In ko, this message translates to:
  /// **'사진'**
  String get interestPhoto;

  /// No description provided for @interestArt.
  ///
  /// In ko, this message translates to:
  /// **'그림/미술'**
  String get interestArt;

  /// No description provided for @interestReading.
  ///
  /// In ko, this message translates to:
  /// **'독서'**
  String get interestReading;

  /// No description provided for @interestMusic.
  ///
  /// In ko, this message translates to:
  /// **'음악'**
  String get interestMusic;

  /// No description provided for @interestMovie.
  ///
  /// In ko, this message translates to:
  /// **'영화'**
  String get interestMovie;

  /// No description provided for @interestDrama.
  ///
  /// In ko, this message translates to:
  /// **'드라마'**
  String get interestDrama;

  /// No description provided for @interestGame.
  ///
  /// In ko, this message translates to:
  /// **'게임'**
  String get interestGame;

  /// No description provided for @interestWorkout.
  ///
  /// In ko, this message translates to:
  /// **'운동'**
  String get interestWorkout;

  /// No description provided for @interestCooking.
  ///
  /// In ko, this message translates to:
  /// **'요리'**
  String get interestCooking;

  /// No description provided for @interestCafe.
  ///
  /// In ko, this message translates to:
  /// **'카페 탐방'**
  String get interestCafe;

  /// No description provided for @interestPet.
  ///
  /// In ko, this message translates to:
  /// **'반려동물'**
  String get interestPet;

  /// No description provided for @interestCamping.
  ///
  /// In ko, this message translates to:
  /// **'자연/캠핑'**
  String get interestCamping;

  /// No description provided for @interestExhibition.
  ///
  /// In ko, this message translates to:
  /// **'공연/전시'**
  String get interestExhibition;

  /// No description provided for @interestSinging.
  ///
  /// In ko, this message translates to:
  /// **'노래/악기'**
  String get interestSinging;

  /// No description provided for @interestSelfDev.
  ///
  /// In ko, this message translates to:
  /// **'자기계발'**
  String get interestSelfDev;

  /// No description provided for @interestFinance.
  ///
  /// In ko, this message translates to:
  /// **'재테크'**
  String get interestFinance;

  /// No description provided for @interestIt.
  ///
  /// In ko, this message translates to:
  /// **'IT/기술'**
  String get interestIt;

  /// No description provided for @interestFashion.
  ///
  /// In ko, this message translates to:
  /// **'패션'**
  String get interestFashion;

  /// No description provided for @interestBeauty.
  ///
  /// In ko, this message translates to:
  /// **'뷰티'**
  String get interestBeauty;

  /// No description provided for @interestWellbeing.
  ///
  /// In ko, this message translates to:
  /// **'건강/웰빙'**
  String get interestWellbeing;

  /// No description provided for @interestMinimal.
  ///
  /// In ko, this message translates to:
  /// **'정리/미니멀'**
  String get interestMinimal;

  /// No description provided for @interestSustainable.
  ///
  /// In ko, this message translates to:
  /// **'지속가능성'**
  String get interestSustainable;

  /// No description provided for @interestKpop.
  ///
  /// In ko, this message translates to:
  /// **'K-POP'**
  String get interestKpop;

  /// No description provided for @interestJpop.
  ///
  /// In ko, this message translates to:
  /// **'J-POP'**
  String get interestJpop;

  /// No description provided for @interestAnime.
  ///
  /// In ko, this message translates to:
  /// **'애니메이션'**
  String get interestAnime;

  /// No description provided for @interestWebtoon.
  ///
  /// In ko, this message translates to:
  /// **'웹툰/만화'**
  String get interestWebtoon;

  /// No description provided for @interestMusical.
  ///
  /// In ko, this message translates to:
  /// **'뮤지컬/연극'**
  String get interestMusical;

  /// No description provided for @interestFestival.
  ///
  /// In ko, this message translates to:
  /// **'페스티벌'**
  String get interestFestival;

  /// No description provided for @interestSoccer.
  ///
  /// In ko, this message translates to:
  /// **'축구'**
  String get interestSoccer;

  /// No description provided for @interestBaseball.
  ///
  /// In ko, this message translates to:
  /// **'야구'**
  String get interestBaseball;

  /// No description provided for @interestBasketball.
  ///
  /// In ko, this message translates to:
  /// **'농구'**
  String get interestBasketball;

  /// No description provided for @interestGolf.
  ///
  /// In ko, this message translates to:
  /// **'골프'**
  String get interestGolf;

  /// No description provided for @interestTennis.
  ///
  /// In ko, this message translates to:
  /// **'테니스'**
  String get interestTennis;

  /// No description provided for @interestSwimming.
  ///
  /// In ko, this message translates to:
  /// **'수영'**
  String get interestSwimming;

  /// No description provided for @interestClimbing.
  ///
  /// In ko, this message translates to:
  /// **'등산/클라이밍'**
  String get interestClimbing;

  /// No description provided for @interestCycling.
  ///
  /// In ko, this message translates to:
  /// **'자전거'**
  String get interestCycling;

  /// No description provided for @cityKrSeoul.
  ///
  /// In ko, this message translates to:
  /// **'서울'**
  String get cityKrSeoul;

  /// No description provided for @cityKrBusan.
  ///
  /// In ko, this message translates to:
  /// **'부산'**
  String get cityKrBusan;

  /// No description provided for @cityKrDaegu.
  ///
  /// In ko, this message translates to:
  /// **'대구'**
  String get cityKrDaegu;

  /// No description provided for @cityKrIncheon.
  ///
  /// In ko, this message translates to:
  /// **'인천'**
  String get cityKrIncheon;

  /// No description provided for @cityKrGwangju.
  ///
  /// In ko, this message translates to:
  /// **'광주'**
  String get cityKrGwangju;

  /// No description provided for @cityKrDaejeon.
  ///
  /// In ko, this message translates to:
  /// **'대전'**
  String get cityKrDaejeon;

  /// No description provided for @cityKrUlsan.
  ///
  /// In ko, this message translates to:
  /// **'울산'**
  String get cityKrUlsan;

  /// No description provided for @cityKrSejong.
  ///
  /// In ko, this message translates to:
  /// **'세종'**
  String get cityKrSejong;

  /// No description provided for @cityKrSuwon.
  ///
  /// In ko, this message translates to:
  /// **'수원'**
  String get cityKrSuwon;

  /// No description provided for @cityKrGoyang.
  ///
  /// In ko, this message translates to:
  /// **'고양'**
  String get cityKrGoyang;

  /// No description provided for @cityKrSeongnam.
  ///
  /// In ko, this message translates to:
  /// **'성남'**
  String get cityKrSeongnam;

  /// No description provided for @cityJpTokyo.
  ///
  /// In ko, this message translates to:
  /// **'도쿄'**
  String get cityJpTokyo;

  /// No description provided for @cityJpOsaka.
  ///
  /// In ko, this message translates to:
  /// **'오사카'**
  String get cityJpOsaka;

  /// No description provided for @cityJpKyoto.
  ///
  /// In ko, this message translates to:
  /// **'교토'**
  String get cityJpKyoto;

  /// No description provided for @cityJpNagoya.
  ///
  /// In ko, this message translates to:
  /// **'나고야'**
  String get cityJpNagoya;

  /// No description provided for @cityJpYokohama.
  ///
  /// In ko, this message translates to:
  /// **'요코하마'**
  String get cityJpYokohama;

  /// No description provided for @cityJpFukuoka.
  ///
  /// In ko, this message translates to:
  /// **'후쿠오카'**
  String get cityJpFukuoka;

  /// No description provided for @cityJpSapporo.
  ///
  /// In ko, this message translates to:
  /// **'삿포로'**
  String get cityJpSapporo;

  /// No description provided for @cityJpKobe.
  ///
  /// In ko, this message translates to:
  /// **'고베'**
  String get cityJpKobe;

  /// No description provided for @cityJpSendai.
  ///
  /// In ko, this message translates to:
  /// **'센다이'**
  String get cityJpSendai;

  /// No description provided for @errorUserNotFound.
  ///
  /// In ko, this message translates to:
  /// **'사용자를 찾을 수 없어요.'**
  String get errorUserNotFound;

  /// No description provided for @errorProviderDisabled.
  ///
  /// In ko, this message translates to:
  /// **'지금은 이 방법으로 로그인할 수 없어요.'**
  String get errorProviderDisabled;

  /// No description provided for @errorNicknameInvalid.
  ///
  /// In ko, this message translates to:
  /// **'사용할 수 없는 닉네임이에요.'**
  String get errorNicknameInvalid;

  /// No description provided for @errorNicknameDuplicate.
  ///
  /// In ko, this message translates to:
  /// **'이미 사용 중인 닉네임이에요.'**
  String get errorNicknameDuplicate;

  /// No description provided for @errorNicknameFormat.
  ///
  /// In ko, this message translates to:
  /// **'닉네임은 특수문자·이모지 없이 10자 이내여야 해요.'**
  String get errorNicknameFormat;

  /// No description provided for @errorAgeRestricted.
  ///
  /// In ko, this message translates to:
  /// **'만 18세 이상만 가입할 수 있어요.'**
  String get errorAgeRestricted;

  /// No description provided for @errorPostPhotoRequired.
  ///
  /// In ko, this message translates to:
  /// **'포스트 사진을 등록해 주세요.'**
  String get errorPostPhotoRequired;

  /// No description provided for @errorPostPhotoNotFound.
  ///
  /// In ko, this message translates to:
  /// **'사진을 찾을 수 없어요.'**
  String get errorPostPhotoNotFound;

  /// No description provided for @errorPostPhotoNotMine.
  ///
  /// In ko, this message translates to:
  /// **'내 사진만 삭제할 수 있어요.'**
  String get errorPostPhotoNotMine;

  /// No description provided for @errorPostPhotoLimit.
  ///
  /// In ko, this message translates to:
  /// **'사진은 최대 {count}장까지 등록할 수 있어요. 기존 사진을 먼저 삭제해 주세요.'**
  String errorPostPhotoLimit(int count);

  /// No description provided for @errorPostPhotoLocked.
  ///
  /// In ko, this message translates to:
  /// **'잠긴 사진이에요. 포스트 앨범 패스를 이용하면 다시 쓸 수 있어요.'**
  String get errorPostPhotoLocked;

  /// No description provided for @errorPostReplaceLimit.
  ///
  /// In ko, this message translates to:
  /// **'오늘의 사진 교체 횟수({count}회)를 모두 썼어요. 내일 다시 이용해 주세요.'**
  String errorPostReplaceLimit(int count);

  /// No description provided for @errorPostReplaceFreeLimit.
  ///
  /// In ko, this message translates to:
  /// **'사진은 하루 {count}번까지 교체할 수 있어요. 내일 다시 이용해 주세요.'**
  String errorPostReplaceFreeLimit(int count);

  /// No description provided for @errorPostNotPublishedToday.
  ///
  /// In ko, this message translates to:
  /// **'오늘 등록된 포스트가 없어요.'**
  String get errorPostNotPublishedToday;

  /// No description provided for @errorGardenTargetBlocked.
  ///
  /// In ko, this message translates to:
  /// **'지금은 이 사용자에게 댓글을 남길 수 없어요.'**
  String get errorGardenTargetBlocked;

  /// No description provided for @errorCommentTooLong.
  ///
  /// In ko, this message translates to:
  /// **'댓글은 {count}자까지 입력할 수 있어요.'**
  String errorCommentTooLong(int count);

  /// No description provided for @errorCommentDepthExceeded.
  ///
  /// In ko, this message translates to:
  /// **'답글은 {count}단계까지만 달 수 있어요.'**
  String errorCommentDepthExceeded(int count);

  /// No description provided for @errorCommentParentNotFound.
  ///
  /// In ko, this message translates to:
  /// **'답글을 달 댓글을 찾을 수 없어요.'**
  String get errorCommentParentNotFound;

  /// No description provided for @errorCommentImageKeyInvalid.
  ///
  /// In ko, this message translates to:
  /// **'첨부한 사진이 올바르지 않아요. 다시 선택해 주세요.'**
  String get errorCommentImageKeyInvalid;

  /// No description provided for @errorCommentReplyNotAllowed.
  ///
  /// In ko, this message translates to:
  /// **'답글은 글쓴이와 댓글을 단 사람이 번갈아 주고받을 수 있어요.'**
  String get errorCommentReplyNotAllowed;

  /// No description provided for @errorCommentAlreadyReplied.
  ///
  /// In ko, this message translates to:
  /// **'이 댓글에는 이미 답글이 있어요. 댓글 하나에 답글은 하나씩만 달 수 있어요.'**
  String get errorCommentAlreadyReplied;

  /// No description provided for @errorCommentOwnPost.
  ///
  /// In ko, this message translates to:
  /// **'내 포스트에는 댓글을 달 수 없어요. 받은 댓글을 눌러 답글을 남겨 보세요.'**
  String get errorCommentOwnPost;

  /// No description provided for @errorDailyQuestionNotReady.
  ///
  /// In ko, this message translates to:
  /// **'오늘의 질문이 아직 준비되지 않았어요.'**
  String get errorDailyQuestionNotReady;

  /// No description provided for @errorDailyAnswerNotFound.
  ///
  /// In ko, this message translates to:
  /// **'한마디를 찾을 수 없어요.'**
  String get errorDailyAnswerNotFound;

  /// No description provided for @errorDailyAnswerAlready.
  ///
  /// In ko, this message translates to:
  /// **'오늘은 이미 한마디를 남겼어요.'**
  String get errorDailyAnswerAlready;

  /// No description provided for @errorDailyAnswerTooLong.
  ///
  /// In ko, this message translates to:
  /// **'{count}자까지 입력할 수 있어요.'**
  String errorDailyAnswerTooLong(int count);

  /// No description provided for @errorDailyAnswerImageKeyInvalid.
  ///
  /// In ko, this message translates to:
  /// **'첨부한 사진이 올바르지 않아요. 다시 선택해 주세요.'**
  String get errorDailyAnswerImageKeyInvalid;

  /// No description provided for @errorDailyAnswerSelfLike.
  ///
  /// In ko, this message translates to:
  /// **'내 한마디에는 좋아요를 누를 수 없어요.'**
  String get errorDailyAnswerSelfLike;

  /// No description provided for @errorDailyAnswerSelfComment.
  ///
  /// In ko, this message translates to:
  /// **'내 한마디에는 먼저 댓글을 달 수 없어요. 다른 사람의 댓글에 답글로 이야기해 보세요.'**
  String get errorDailyAnswerSelfComment;

  /// No description provided for @errorTranslateQuotaExceeded.
  ///
  /// In ko, this message translates to:
  /// **'무료 번역을 모두 사용했어요. 자동 번역 패스를 이용해 보세요.'**
  String get errorTranslateQuotaExceeded;

  /// No description provided for @errorTranslateTargetRequired.
  ///
  /// In ko, this message translates to:
  /// **'번역할 상대를 지정해 주세요.'**
  String get errorTranslateTargetRequired;

  /// No description provided for @errorChatSelf.
  ///
  /// In ko, this message translates to:
  /// **'자신에게는 대화를 신청할 수 없어요.'**
  String get errorChatSelf;

  /// No description provided for @errorChatTargetBlocked.
  ///
  /// In ko, this message translates to:
  /// **'지금은 이 사용자에게 대화를 신청할 수 없어요.'**
  String get errorChatTargetBlocked;

  /// No description provided for @errorChatRequestPending.
  ///
  /// In ko, this message translates to:
  /// **'이미 대화를 신청했어요. 상대의 응답을 기다려 주세요.'**
  String get errorChatRequestPending;

  /// No description provided for @errorChatRequestFreeExhausted.
  ///
  /// In ko, this message translates to:
  /// **'오늘의 무료 대화 신청을 모두 사용했어요. 프라임 멤버십 회원은 대화 신청을 제한 없이 자유롭게 이용할 수 있어요.'**
  String get errorChatRequestFreeExhausted;

  /// 거절 후 재신청 차단. hours는 서버 설정값(app.chat.rejection-cooldown-hours)
  ///
  /// In ko, this message translates to:
  /// **'거절된 상대예요. {hours}시간 뒤에 다시 신청할 수 있어요.'**
  String errorChatRequestRejectedCooldown(int hours);

  /// No description provided for @errorChatRequestNotFound.
  ///
  /// In ko, this message translates to:
  /// **'신청을 찾을 수 없어요.'**
  String get errorChatRequestNotFound;

  /// No description provided for @errorChatRequestAlreadyHandled.
  ///
  /// In ko, this message translates to:
  /// **'이미 처리된 신청이에요.'**
  String get errorChatRequestAlreadyHandled;

  /// No description provided for @errorChatAcceptNotReceiver.
  ///
  /// In ko, this message translates to:
  /// **'내가 받은 신청만 수락할 수 있어요.'**
  String get errorChatAcceptNotReceiver;

  /// No description provided for @errorChatRejectNotReceiver.
  ///
  /// In ko, this message translates to:
  /// **'내가 받은 신청만 거절할 수 있어요.'**
  String get errorChatRejectNotReceiver;

  /// No description provided for @errorRoomAlreadyActive.
  ///
  /// In ko, this message translates to:
  /// **'이미 진행 중인 대화가 있어요.'**
  String get errorRoomAlreadyActive;

  /// No description provided for @errorChatRoomNotFound.
  ///
  /// In ko, this message translates to:
  /// **'대화방을 찾을 수 없어요.'**
  String get errorChatRoomNotFound;

  /// No description provided for @errorChatRoomClosed.
  ///
  /// In ko, this message translates to:
  /// **'종료된 대화방이에요.'**
  String get errorChatRoomClosed;

  /// No description provided for @errorChatNotMember.
  ///
  /// In ko, this message translates to:
  /// **'참여 중인 대화방이 아니에요.'**
  String get errorChatNotMember;

  /// No description provided for @errorFriendSelf.
  ///
  /// In ko, this message translates to:
  /// **'자신에게는 친구 요청을 보낼 수 없어요.'**
  String get errorFriendSelf;

  /// No description provided for @errorFriendTargetBlocked.
  ///
  /// In ko, this message translates to:
  /// **'지금은 이 사용자에게 친구 요청을 보낼 수 없어요.'**
  String get errorFriendTargetBlocked;

  /// No description provided for @errorFriendAlready.
  ///
  /// In ko, this message translates to:
  /// **'이미 친구예요.'**
  String get errorFriendAlready;

  /// No description provided for @errorFriendNotYet.
  ///
  /// In ko, this message translates to:
  /// **'아직 친구가 아니에요.'**
  String get errorFriendNotYet;

  /// No description provided for @errorFriendNotMine.
  ///
  /// In ko, this message translates to:
  /// **'내 친구 관계가 아니에요.'**
  String get errorFriendNotMine;

  /// No description provided for @errorFriendRequestPending.
  ///
  /// In ko, this message translates to:
  /// **'이미 친구 요청이 오갔어요. 응답을 기다려 주세요.'**
  String get errorFriendRequestPending;

  /// No description provided for @errorFriendRequestAlreadyAccepted.
  ///
  /// In ko, this message translates to:
  /// **'이미 친구가 된 요청이에요.'**
  String get errorFriendRequestAlreadyAccepted;

  /// No description provided for @errorFriendRequestNotFound.
  ///
  /// In ko, this message translates to:
  /// **'친구 요청을 찾을 수 없어요.'**
  String get errorFriendRequestNotFound;

  /// No description provided for @errorFriendAcceptNotReceiver.
  ///
  /// In ko, this message translates to:
  /// **'내가 받은 요청만 수락할 수 있어요.'**
  String get errorFriendAcceptNotReceiver;

  /// No description provided for @errorFriendRejectNotReceiver.
  ///
  /// In ko, this message translates to:
  /// **'내가 받은 요청만 거절할 수 있어요.'**
  String get errorFriendRejectNotReceiver;

  /// No description provided for @errorFriendCancelNotSender.
  ///
  /// In ko, this message translates to:
  /// **'내가 보낸 요청만 취소할 수 있어요.'**
  String get errorFriendCancelNotSender;

  /// 기획서 7-1 안내 메시지 그대로(숫자 없음). 한도 100은 서버 app.friend.max-count
  ///
  /// In ko, this message translates to:
  /// **'친구 목록이 가득 차서 더 이상 추가할 수 없습니다.'**
  String get errorFriendLimitExceeded;

  /// No description provided for @errorFriendNoTodayPost.
  ///
  /// In ko, this message translates to:
  /// **'친구가 아직 오늘의 포스트를 공유하지 않았어요.'**
  String get errorFriendNoTodayPost;

  /// No description provided for @errorStoreProductNotFound.
  ///
  /// In ko, this message translates to:
  /// **'존재하지 않는 상품이에요.'**
  String get errorStoreProductNotFound;

  /// No description provided for @errorStoreProductInvalid.
  ///
  /// In ko, this message translates to:
  /// **'상품 구성이 잘못됐어요.'**
  String get errorStoreProductInvalid;

  /// No description provided for @errorStoreBoostNone.
  ///
  /// In ko, this message translates to:
  /// **'보유한 부스트가 없어요.'**
  String get errorStoreBoostNone;

  /// No description provided for @errorStoreBoostAlreadyActive.
  ///
  /// In ko, this message translates to:
  /// **'이미 사용 중인 부스트예요.'**
  String get errorStoreBoostAlreadyActive;

  /// No description provided for @errorStoreAlreadySubscribed.
  ///
  /// In ko, this message translates to:
  /// **'이미 프라임을 구독 중이에요.'**
  String get errorStoreAlreadySubscribed;

  /// No description provided for @errorStoreNotSubscribed.
  ///
  /// In ko, this message translates to:
  /// **'구독 중이 아니에요.'**
  String get errorStoreNotSubscribed;

  /// No description provided for @errorStoreAlreadyCanceled.
  ///
  /// In ko, this message translates to:
  /// **'이미 자동 갱신을 해지했어요.'**
  String get errorStoreAlreadyCanceled;

  /// No description provided for @errorStoreNotCanceled.
  ///
  /// In ko, this message translates to:
  /// **'해지 신청한 구독이 아니에요.'**
  String get errorStoreNotCanceled;

  /// No description provided for @errorStoreAlreadyOwned.
  ///
  /// In ko, this message translates to:
  /// **'이미 보유 중인 상품이에요.'**
  String get errorStoreAlreadyOwned;

  /// No description provided for @errorStoreReceiptInvalid.
  ///
  /// In ko, this message translates to:
  /// **'결제 정보를 확인할 수 없어요.'**
  String get errorStoreReceiptInvalid;

  /// No description provided for @errorStorePurchaseFailed.
  ///
  /// In ko, this message translates to:
  /// **'지금은 결제를 처리할 수 없어요.'**
  String get errorStorePurchaseFailed;

  /// No description provided for @errorModerationSelf.
  ///
  /// In ko, this message translates to:
  /// **'자기 자신은 대상이 될 수 없어요.'**
  String get errorModerationSelf;

  /// No description provided for @errorTargetBlockedOrReported.
  ///
  /// In ko, this message translates to:
  /// **'지금은 이 사용자를 볼 수 없어요.'**
  String get errorTargetBlockedOrReported;

  /// No description provided for @errorNetworkTimeout.
  ///
  /// In ko, this message translates to:
  /// **'서버 응답이 늦어요. 잠시 후 다시 시도해 주세요.'**
  String get errorNetworkTimeout;

  /// No description provided for @errorNetworkUnreachable.
  ///
  /// In ko, this message translates to:
  /// **'서버에 연결할 수 없어요. 네트워크를 확인해 주세요.'**
  String get errorNetworkUnreachable;

  /// No description provided for @errorNetworkUnknown.
  ///
  /// In ko, this message translates to:
  /// **'통신 중 문제가 발생했어요.'**
  String get errorNetworkUnknown;

  /// No description provided for @errorSocketDisconnected.
  ///
  /// In ko, this message translates to:
  /// **'연결이 끊겼어요. 잠시 후 다시 보내주세요.'**
  String get errorSocketDisconnected;

  /// No description provided for @errorSocketSendTimeout.
  ///
  /// In ko, this message translates to:
  /// **'메시지를 보내지 못했어요. 다시 시도해 주세요.'**
  String get errorSocketSendTimeout;

  /// No description provided for @errorUnknown.
  ///
  /// In ko, this message translates to:
  /// **'요청을 처리하지 못했어요.'**
  String get errorUnknown;

  /// No description provided for @regionLabelFormat.
  ///
  /// In ko, this message translates to:
  /// **'{country}, {city}'**
  String regionLabelFormat(String country, String city);

  /// No description provided for @voiceStop.
  ///
  /// In ko, this message translates to:
  /// **'녹음 정지'**
  String get voiceStop;

  /// No description provided for @voicePlay.
  ///
  /// In ko, this message translates to:
  /// **'미리 듣기'**
  String get voicePlay;

  /// No description provided for @voiceDelete.
  ///
  /// In ko, this message translates to:
  /// **'녹음 삭제'**
  String get voiceDelete;

  /// No description provided for @voiceSend.
  ///
  /// In ko, this message translates to:
  /// **'메시지 올리기'**
  String get voiceSend;

  /// No description provided for @voiceRecord.
  ///
  /// In ko, this message translates to:
  /// **'음성 메시지'**
  String get voiceRecord;

  /// No description provided for @voicePermissionDenied.
  ///
  /// In ko, this message translates to:
  /// **'마이크 권한이 필요해요. 설정에서 허용해 주세요.'**
  String get voicePermissionDenied;

  /// No description provided for @errorChatVoiceKeyRequired.
  ///
  /// In ko, this message translates to:
  /// **'음성 파일이 업로드되지 않았어요.'**
  String get errorChatVoiceKeyRequired;

  /// No description provided for @errorChatVoiceKeyInvalid.
  ///
  /// In ko, this message translates to:
  /// **'잘못된 음성 파일이에요.'**
  String get errorChatVoiceKeyInvalid;

  /// No description provided for @errorChatVoiceTooLong.
  ///
  /// In ko, this message translates to:
  /// **'음성 메시지는 최대 {seconds}초까지예요.'**
  String errorChatVoiceTooLong(String seconds);

  /// No description provided for @chatRoomsVoicePreview.
  ///
  /// In ko, this message translates to:
  /// **'음성 메시지'**
  String get chatRoomsVoicePreview;
}

class _L10nDelegate extends LocalizationsDelegate<L10n> {
  const _L10nDelegate();

  @override
  Future<L10n> load(Locale locale) {
    return SynchronousFuture<L10n>(lookupL10n(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ja', 'ko'].contains(locale.languageCode);

  @override
  bool shouldReload(_L10nDelegate old) => false;
}

L10n lookupL10n(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ja':
      return L10nJa();
    case 'ko':
      return L10nKo();
  }

  throw FlutterError(
    'L10n.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}

// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class L10nJa extends L10n {
  L10nJa([String locale = 'ja']) : super(locale);

  @override
  String get appTitle => '月あかりトーク';

  @override
  String get commonSave => '保存する';

  @override
  String get commonCancel => 'キャンセル';

  @override
  String get commonConfirm => '確認';

  @override
  String get commonDelete => '削除';

  @override
  String get commonRetry => '再試行';

  @override
  String get commonBack => '戻る';

  @override
  String get commonClose => '閉じる';

  @override
  String get loginTagline => '夜だけ開くチャットの時間';

  @override
  String get loginProviderUnavailable => 'このログイン方法はまだ準備中です。別の方法でログインしてください。';

  @override
  String get loginChooseMethod => 'ログイン方法を選択してください';

  @override
  String get onboardingHeaderTitle => 'プロフィール';

  @override
  String get onboardingHeaderDesc => 'あなたらしさが伝わる\nプロフィールを作りましょう。';

  @override
  String get onboardingGenderQuestion => '性別を選択してください';

  @override
  String get onboardingGenderNote => '登録した性別は変更できません';

  @override
  String get onboardingBirthQuestion => '生年月日を入力してください';

  @override
  String get onboardingBirthNote => '登録した生年月日は変更できません';

  @override
  String get onboardingBirthInvalid => '生年月日を正しく入力してください';

  @override
  String get onboardingResidenceQuestion => 'お住まいの地域を選択してください';

  @override
  String get onboardingResidenceNote => '登録したプロフィールは後から編集できます';

  @override
  String get onboardingResidenceCountry => '居住国';

  @override
  String get onboardingResidenceRegion => '居住地域';

  @override
  String get onboardingResidenceDetail => '詳細地域';

  @override
  String get onboardingResidencePick => '選択してください';

  @override
  String get onboardingResidenceDetailSoon => '詳細地域は準備中です';

  @override
  String onboardingInterestQuestion(int max) {
    return '興味・関心を$max個まで選んでください';
  }

  @override
  String get onboardingInterestRequired => '興味・関心を1個以上選んでください';

  @override
  String get onboardingTermsTagline => '一日の終わりに、\n写真で分かち合う小さな日常';

  @override
  String get onboardingTermsAll => '規約にすべて同意';

  @override
  String get onboardingTermsService => '利用規約への同意（必須）';

  @override
  String get onboardingTermsPrivacy => '個人情報の収集・利用への同意（必須）';

  @override
  String get onboardingTermsMarketing => '広告情報の受信への同意（任意）';

  @override
  String get onboardingTermsMarketingDesc => 'キャンペーンや新しい特典のお知らせをお送りします。';

  @override
  String get onboardingTermsNotice =>
      '月あかりトークはユーザーの個人情報保護を最優先に考えています。サービスに必要な最小限の情報のみを収集し、すべての情報は厳格なセキュリティ基準に従って管理します。';

  @override
  String get onboardingTermsNext => '次へ';

  @override
  String get onboardingTermsRequired => '必須の規約に同意してください';

  @override
  String get onboardingTermsDetailSoon => '規約の内容は準備中です';

  @override
  String get onboardingNicknameQuestion => 'ニックネームを決めてください';

  @override
  String get onboardingNicknameSub => '相手に表示される名前を入力してください';

  @override
  String get onboardingNicknameHint => 'ニックネームを入力';

  @override
  String get onboardingNicknameGuideLength => '2文字以上10文字以内で入力してください';

  @override
  String get onboardingNicknameGuideChars => '特殊文字や絵文字は使えません';

  @override
  String get onboardingNicknameGuideEdit => '登録したニックネームは後で変更できます';

  @override
  String get onboardingIntroQuestion => '簡単な自己紹介を書いてください';

  @override
  String onboardingIntroHint(int max) {
    return '自己紹介を入力してください（最大$max文字）';
  }

  @override
  String get onboardingIntroExamples =>
      '普段楽しんでいる趣味や関心事は何ですか？\n休日はたいてい何をしていますか？\n最近ハマっていることは何ですか？\nどんな友だちと仲良くなりたいですか？';

  @override
  String get onboardingIntroGuidePrivacy => '個人情報保護のため、連絡先や\nSNSの情報は書かないでください';

  @override
  String get onboardingIntroGuideEdit => '登録した自己紹介は後で変更できます';

  @override
  String get onboardingPhotoQuestion => 'プロフィール写真を登録してください';

  @override
  String get onboardingPhotoSub => '写真を登録するとマッチング率がぐっと上がります！';

  @override
  String get onboardingPhotoGuideFace => '顔がよく見える写真がおすすめです！';

  @override
  String get onboardingPhotoGuideEdit => '登録した写真は後で変更できます';

  @override
  String get onboardingPhotoSheetTitle => 'プロフィール写真を追加';

  @override
  String get onboardingPhotoAlbum => 'アルバムから選ぶ';

  @override
  String get onboardingPhotoAlbumDesc => '保存した写真から選びます。';

  @override
  String get onboardingPhotoCamera => '今すぐ撮影する';

  @override
  String get onboardingPhotoCameraDesc => 'カメラですぐに撮影します。';

  @override
  String get onboardingPhotoEditTitle => '写真を編集';

  @override
  String get onboardingPhotoEditDrag => 'ドラッグして移動';

  @override
  String get onboardingPhotoEditPinch => '2本の指で\n拡大・縮小';

  @override
  String get onboardingPhotoLoadFailed => '写真を読み込めませんでした';

  @override
  String get birthYearTitle => '生年設定';

  @override
  String get genderMale => '男性';

  @override
  String get genderFemale => '女性';

  @override
  String get countryKorea => '韓国';

  @override
  String get countryJapan => '日本';

  @override
  String get commonEdit => '編集';

  @override
  String get commonEmptyValue => '—';

  @override
  String get homeTitle => '今日のポスト';

  @override
  String get homeSubtitle => '今日の日常を写真でシェアしてみましょう。';

  @override
  String get homeTodayMoon => '今日の月';

  @override
  String get homeMoonCrescent => '三日月';

  @override
  String get homeLoadFailed => 'ポストを読み込めませんでした。';

  @override
  String get homePullToRefresh => '下に引いて更新してください。';

  @override
  String homeEmptyGreeting(String nickname) {
    return '$nicknameさん';
  }

  @override
  String get homeEmptyHint => '月明かりの下の今をポストしてみましょう。\n新しい会話のきっかけになるかもしれません。';

  @override
  String get homeAlbumPass => 'ポストアルバムパス';

  @override
  String homeAlbumPassRemaining(int days) {
    return '残り$days日';
  }

  @override
  String homeAlbumPassMaxPhotos(int count) {
    return '最大$count枚まで登録可能';
  }

  @override
  String get homeMainPhoto => 'TOP';

  @override
  String get homeSetMainPhoto => 'TOP';

  @override
  String get homeMainPhotoSet => 'TOP写真に設定しました。';

  @override
  String get homeDeletePhotoConfirm => 'この写真を削除しますか?';

  @override
  String get homeSharePostConfirm => 'きれいに仕上がったポストを共有してみましょうか?';

  @override
  String get homeBoost => 'ブースト';

  @override
  String get homeBoostActive => 'ブースト使用中';

  @override
  String homeBoostStock(int count) {
    return '保有$count枚';
  }

  @override
  String get homeShare => 'ポストを共有する';

  @override
  String get homeShareAgain => '再シェア';

  @override
  String get homeShared => 'ポストを共有しました 🌙';

  @override
  String get homeBuy => '購入';

  @override
  String get homeBoostReady => '使用可';

  @override
  String homeBoostRemaining(int minutes) {
    return '$minutes分';
  }

  @override
  String homePassRemainingDays(int days) {
    return '$days日';
  }

  @override
  String get homePick => 'PICK';

  @override
  String get commonAll => 'すべて';

  @override
  String get commonSend => '送信';

  @override
  String get commonOnline => 'オンライン';

  @override
  String ageDecade(int decade) {
    return '$decade代';
  }

  @override
  String get gardenTitle => '月光ガーデン';

  @override
  String get gardenSubtitle => '月明かりの下、私たちの一日を分かち合う場所';

  @override
  String get gardenLoadFailed => 'フィードを読み込めませんでした。';

  @override
  String get gardenEmptyTitle => '今は表示できるポストがありません。';

  @override
  String get gardenEmptyDetail => 'フィルターを変えるか、しばらくしてからご確認ください。';

  @override
  String gardenChatRequestTitle(String nickname) {
    return '$nicknameさんに会話をリクエスト';
  }

  @override
  String get gardenChatRequestHint => '最初のあいさつを送ってみましょう';

  @override
  String get gardenChatRequestSent => '会話をリクエストしました。相手の返事をお待ちください。';

  @override
  String get gardenChatRequestShort => '会話リクエスト';

  @override
  String gardenChatRequestPrompt(String nickname) {
    return '$nicknameさんに会話をリクエストしてみましょう。\n相手が承認すると会話を始められます。';
  }

  @override
  String gardenChatRequestFree(int count) {
    return '会話リクエスト（無料$count回）';
  }

  @override
  String gardenChatRequestFreeNotice(int count) {
    return '1日$count回まで無料でリクエストできます。';
  }

  @override
  String get gardenChatRequestResetNotice => '無料回数は毎日18時にリセットされます。✨';

  @override
  String get gardenChatRequestPrimeNotice => 'プライムなら会話リクエスト無制限！';

  @override
  String get gardenChatRequestUnlimited => '会話リクエストを無制限に送れます。';

  @override
  String get gardenChatRequestSentTitle => '会話をリクエストしました！✨';

  @override
  String get gardenChatRequestWhere =>
      '相手の返事は下のメニュー「チャットルーム > 受け取ったリクエスト」で確認できます。';

  @override
  String gardenPhotoLockedTitle(int count) {
    return '写真があと$count枚あります';
  }

  @override
  String get gardenPhotoLockedBody => '今日の自分のポストをシェアすると、相手の写真をすべて見られます。';

  @override
  String get gardenPhotoLockedAction => '自分のポストを登録';

  @override
  String get dailyTitle => '月のひとこと';

  @override
  String get dailyTodayQuestion => '今日の質問';

  @override
  String get dailyRemaining => '残り時間';

  @override
  String get dailyJoin => '参加する';

  @override
  String get dailySortLatest => '新着';

  @override
  String get dailySortPopular => '人気';

  @override
  String get dailyMine => '私の回答';

  @override
  String get dailyMineEmpty => 'まだ自分のひとことがありません。今日の質問に答えてみましょう。';

  @override
  String get dailyWriteTitle => '私の回答を登録';

  @override
  String get dailyWriteHint => 'ここにあなたの話を\n自由に残してください。';

  @override
  String get dailyWriteImage => '写真を追加（任意）';

  @override
  String get dailyWriteSubmit => '登録する';

  @override
  String get dailyEmpty => 'まだひとことがありません。最初に答えてみましょう。';

  @override
  String get dailyLoadFailed => 'ひとことを読み込めませんでした。';

  @override
  String get dailyDetailTitle => '自分のひとこと';

  @override
  String get dailyWriteEmpty => '回答を入力してください。';

  @override
  String get dailyWriteUploading => '写真をアップロード中です。少々お待ちください。';

  @override
  String get dailyViewOriginal => '原文を見る';

  @override
  String get dailyCommentHint => 'メッセージを入力してください';

  @override
  String get dailyCommentPhotoTitle => '写真 1/1';

  @override
  String get dailyCommentPhotoAttached => '写真が添付されました。';

  @override
  String get dailyCommentSend => '送信';

  @override
  String get dailyLike => 'いいね';

  @override
  String get dailyPhotoSheetTitle => 'ひとこと写真の登録';

  @override
  String get dailyPhotoSheetSubtitle => '今日の質問に合う写真を1枚残してみましょう。';

  @override
  String commentsTitle(String nickname) {
    return '$nicknameさんのポスト';
  }

  @override
  String get commentsSection => 'コメント';

  @override
  String get commentsHint => 'あたたかいコメントを残してみましょう 😊';

  @override
  String get commentsHintOwnPost => 'コメントをタップして返信';

  @override
  String commentsCount(int count) {
    return 'コメント $count';
  }

  @override
  String get commentsSend => '登録';

  @override
  String get commentsMore => 'その他';

  @override
  String get commentsEmpty => '最初のコメントを残してみましょう。';

  @override
  String get commentsLoadFailed => 'コメントを読み込めませんでした。';

  @override
  String get commentsReply => '返信';

  @override
  String commentsReplyingTo(String name) {
    return '$nameさんに返信中';
  }

  @override
  String get commentsCancelReply => '返信をやめる';

  @override
  String get commentsAttachImage => '写真を添付';

  @override
  String get commentsImageAttached => '写真1枚を添付しました';

  @override
  String get commentsRemoveImage => '添付写真を削除';

  @override
  String get commentsImageViewer => '添付写真';

  @override
  String get chatRoomsTitle => 'チャットルーム';

  @override
  String get chatRoomsSubtitle => '心が通じ合う人と話してみましょう。';

  @override
  String get chatTabFriend => '友だち';

  @override
  String get chatTabReceived => '受け取ったリクエスト';

  @override
  String get chatTabChats => 'トーク';

  @override
  String get chatRequestsEmpty => '受け取ったリクエストはありません。';

  @override
  String get chatRoomsEmpty => 'まだ会話がありません。\n月光ガーデンで気になる人に話しかけてみましょう。';

  @override
  String get chatRoomsStart => '会話を始めてみましょう。';

  @override
  String get chatRoomsOngoing => '会話中';

  @override
  String get commonAccept => '承認';

  @override
  String get commonReject => '拒否';

  @override
  String get timeJustNow => 'たった今';

  @override
  String timeMinutesAgo(int minutes) {
    return '$minutes分前';
  }

  @override
  String timeHoursAgo(int hours) {
    return '$hours時間前';
  }

  @override
  String timeDaysAgo(int days) {
    return '$days日前';
  }

  @override
  String ageYears(int age) {
    return '$age歳';
  }

  @override
  String get chatLoadFailed => '会話を読み込めませんでした。';

  @override
  String get chatSlogan => '小さな気づかい、すてきな会話';

  @override
  String get chatGifNotReady => 'GIF検索はまだ準備中です。';

  @override
  String get chatLeaveConfirm => 'チャットルームを出ると会話内容がすべて消え、元に戻せません。退出しますか？';

  @override
  String get chatInputHint => 'メッセージを入力してください';

  @override
  String get chatMenuProfile => 'プロフィールを見る';

  @override
  String get chatMenuFriendRequest => '友達申請';

  @override
  String get chatMenuReport => '通報する';

  @override
  String get chatMenuBlock => 'ブロックする';

  @override
  String get chatMenuLeave => 'チャットルームを出る';

  @override
  String get chatTranslatePass => '翻訳';

  @override
  String get chatTranslateUnlimited => '無制限';

  @override
  String get chatDateToday => '今日';

  @override
  String get chatDateYesterday => '昨日';

  @override
  String get translateNotReady => '準備中';

  @override
  String translateFreeLeft(int count) {
    return '無料$count回';
  }

  @override
  String translateHours(int hours) {
    return '$hours時間';
  }

  @override
  String get translateCommentExhausted =>
      '無料翻訳をすべて使いました。続けて使うには自動翻訳パスをご利用ください。';

  @override
  String get translateRoomExhausted =>
      '無料翻訳をすべて使いました。\nプライムメンバーシップならすべての会話で自動翻訳を使えます。';

  @override
  String get translateProviderNotReady => '翻訳機能はまだ準備中です。';

  @override
  String get voiceQuotaExhausted =>
      '無料の音声メッセージをすべて使いました。\nプライムメンバーシップなら音声メッセージを使い続けられます。';

  @override
  String get chatFriendRequestSent => '友だちリクエストを送りました。相手が承認すると友だちになります。';

  @override
  String chatFriendAccepted(String nickname) {
    return '$nicknameさんと友だちになりました。';
  }

  @override
  String get chatReportDone => '通報を受け付けました。会話は終了します。';

  @override
  String chatBlockDone(String nickname) {
    return '$nicknameさんをブロックしました。';
  }

  @override
  String get friendsTitle => '友だち';

  @override
  String get friendsTabList => '友だちリスト';

  @override
  String get friendsRequestsEmpty => '受け取った友だちリクエストはありません。';

  @override
  String friendsLastSeen(String time) {
    return '$timeにオンライン';
  }

  @override
  String get friendsNeverSeen => '接続履歴なし';

  @override
  String get friendsOnlineNowLabel => '現在オンライン ';

  @override
  String friendsOnlineCount(int count) {
    return '$count人';
  }

  @override
  String friendsRequestsReceived(int count) {
    return '受け取った友だちリクエスト $count';
  }

  @override
  String get friendsLoadFailed => '友だちリストを読み込めませんでした。';

  @override
  String get friendMenuPin => 'リストの上に固定';

  @override
  String get friendMenuUnpin => '固定を解除';

  @override
  String get friendsEmpty => 'まだ友だちがいません。';

  @override
  String get friendsEmptyHint => '会話した相手に、チャット画面のメニューから友だちリクエストを送ってみましょう。';

  @override
  String get friendsAccepted => '友だちになりました。これからはいつでも会話できます。';

  @override
  String get friendsRejected => 'リクエストを拒否しました。';

  @override
  String get friendsRequestSent => '友だちリクエストを送りました。';

  @override
  String get friendRequestTitle => '友だちリクエスト';

  @override
  String friendRequestPrompt(String nickname, int max) {
    return '$nicknameさんへのリクエストに\nメッセージを添えましょう。（最大$max文字）';
  }

  @override
  String get friendRequestHint => 'メッセージを入力（任意）';

  @override
  String get friendRequestNotice => '相手が承認すると友だちになります。';

  @override
  String get friendRequestIncomingTitle => '友だちリクエストが届きました';

  @override
  String friendRequestIncomingBody(String nickname) {
    return '$nicknameさんともう一歩近づいてみませんか。\n友だちになると最新のポストを見られて、\nいつでも気軽に話せます。';
  }

  @override
  String get friendsRoomNotFound => 'チャットルームが見つかりません。更新してください。';

  @override
  String friendsDeleteConfirm(String nickname) {
    return '$nicknameさんを友だちから削除しますか？';
  }

  @override
  String get friendsDeleteDetail => '常時チャットルームも一緒に終了します。';

  @override
  String get filterAge => '年齢';

  @override
  String get filterCountry => '国';

  @override
  String get statusOnline => 'オンライン';

  @override
  String get statusOffline => 'オフライン';

  @override
  String get friendPostTitle => '今日のポスト';

  @override
  String get friendPostLoadFailed => 'ポストを読み込めませんでした。';

  @override
  String get friendPostMessage => 'メッセージ';

  @override
  String get friendPostSendMessage => 'メッセージを送る';

  @override
  String get postInfoMenuProfile => 'プロフィールを見る';

  @override
  String get postInfoMenuUnfriend => '友達を解除';

  @override
  String get postInfoLoadFailed => '相手の情報を読み込めませんでした。';

  @override
  String get postInfoNoPost => '今日のポストはまだありません。';

  @override
  String get postInfoChat => 'トークする';

  @override
  String get postInfoRequestChat => 'トーク申請';

  @override
  String get postInfoFriendAdd => '友達申請';

  @override
  String get postInfoFriendPending => '申請中';

  @override
  String get postInfoFriendIncoming => '友達承認';

  @override
  String get postInfoFriendLabel => '友達';

  @override
  String postInfoProfileTitle(String nickname) {
    return '$nicknameさんのプロフィール';
  }

  @override
  String get postInfoRegions => '活動エリア';

  @override
  String get profileTitle => 'プロフィール';

  @override
  String get photoSheetProfileTitle => 'プロフィール写真の変更';

  @override
  String get photoSheetProfileSubtitle =>
      'すてきな写真でプロフィールを更新して\nもっと多くの出会いを見つけましょう!';

  @override
  String get photoSheetPostTitle => 'ポスト写真の登録';

  @override
  String get photoSheetPostSubtitle => '今夜の瞬間を残してみましょう。';

  @override
  String get photoSourceGallery => 'アルバムから選択';

  @override
  String get photoSourceCamera => 'カメラで撮影';

  @override
  String get photoSourceRemove => 'プロフィール写真を削除';

  @override
  String get photoSourceGalleryPassOnly => 'アルバムパスが必要です';

  @override
  String get profilePrimeBenefitTranslate => '自動翻訳無制限';

  @override
  String get profileIntro => 'ひとこと紹介';

  @override
  String get profileInterests => '興味・関心';

  @override
  String get profileLogout => 'ログアウト';

  @override
  String get profileCreatePhotoDesc => '顔写真と、あなたらしい写真を1枚ずつ載せてください。';

  @override
  String get profileCreateIntroDesc => 'あなたについて簡単に紹介してください。';

  @override
  String get profileCreateIntroHint => '趣味や興味、好きなことなどを教えてください。';

  @override
  String profileCreateInterestsDesc(int max) {
    return '好きなことを最大$max個まで選んでください。';
  }

  @override
  String get profileCreateRegionDesc => '主に活動している地域を選んでください。';

  @override
  String profileIntroLimit(int max) {
    return '自己紹介は最大$max文字までしか入力できません。';
  }

  @override
  String get interestsEditTitle => '興味・関心の登録';

  @override
  String get interestsEditSubtitle => '最近ハマっているものはありますか？好みをシェアしましょう！';

  @override
  String interestsEditSelected(int count, int max) {
    return '選択中の興味・関心 ($count/$max)';
  }

  @override
  String get interestsEditEmpty => '興味・関心を選択してください。';

  @override
  String get interestsEditReset => 'すべてリセット';

  @override
  String interestsEditSave(int count, int max) {
    return '保存する ($count/$max)';
  }

  @override
  String interestsEditLimit(int max) {
    return '興味・関心の登録は$max個までしか選択できません。';
  }

  @override
  String get regionsEditTitle => '地域の選択';

  @override
  String regionsEditSubtitle(int max) {
    return '国と地域を選択してください。（最大$maxか所）';
  }

  @override
  String get regionsEditOfCountry => 'の主要地域';

  @override
  String get regionsEditSelected => '選択した地域';

  @override
  String get regionsEditApply => '適用する';

  @override
  String regionsEditLimit(int max) {
    return '地域は$maxか所までしか選択できません。';
  }

  @override
  String get commonNone => 'なし';

  @override
  String get storeKindPostBoost => 'ポストブースト';

  @override
  String get storeKindAlbumPass => 'ポストアルバムパス';

  @override
  String get storeKindTranslatePass => '自動翻訳パス';

  @override
  String get storeDescPostBoost => '他の人より優先してポスト写真をおすすめします！';

  @override
  String get storeDescAlbumPass =>
      '複数の写真を自由にアップロード！時間制限なしで、カメラとギャラリーの写真どちらも使えます。';

  @override
  String get storeDescTranslatePass => 'すべてのメッセージを自動翻訳して、言葉の壁なくやりとり！';

  @override
  String storeOptionBoost(int quantity) {
    return '1時間、$quantity枚';
  }

  @override
  String storeOptionDays(int days) {
    return '$days日';
  }

  @override
  String get lunaItemBoost => '投稿ブースト';

  @override
  String get lunaItemAlbum => '投稿アルバム';

  @override
  String get lunaItemTrans => '自動翻訳';

  @override
  String lunaItemCount(String item, int count) {
    return '$item $count個';
  }

  @override
  String lunaItemDays(String item, int days) {
    return '$item $days日';
  }

  @override
  String get lunaPurchasedTitle => '購入が完了しました！';

  @override
  String get shopDescBoost => 'ポストにPICKマークを付けて1時間優先表示。\nもっと多くの関心と出会いのチャンスを。';

  @override
  String shopDescAlbum(int count) {
    return 'ポスト写真を最大$count枚まで登録して虹色フレームに。\nすべてのポストを制限なく楽しめます。';
  }

  @override
  String get shopDescTrans => '言葉を気にせず、トークとコメントを自動翻訳。\n決まった期間のあいだ手軽に使えます。';

  @override
  String get shopTagFirst => '気軽に使ってみる';

  @override
  String get shopTagSecond => 'いちばんお得！';

  @override
  String get shopUnitCount => '個';

  @override
  String get shopUnitDays => '日';

  @override
  String shopPrice(String price) {
    return '₩$price';
  }

  @override
  String shopDiscountPercent(int percent) {
    return '$percent%';
  }

  @override
  String get shopOr => 'または';

  @override
  String get shopUseInfo => '利用情報';

  @override
  String get shopBoostUseTitle => 'ポストブーストを1個使います。';

  @override
  String get shopBoostUseBody => 'ポスト写真が1時間、\nより多くの人に優先表示されます。';

  @override
  String primePurchasedName(int months) {
    return 'プライムメンバーシップ $monthsか月';
  }

  @override
  String get primePurchasedHead => 'プライムメンバーシップ特典';

  @override
  String lunaRemainDays(int days) {
    return '$days日';
  }

  @override
  String lunaRemainMinutes(int minutes) {
    return '$minutes分';
  }

  @override
  String get lunaBenefitHeadBoost => '投稿ブースト特典（1時間）';

  @override
  String get lunaBenefitHeadAlbum => '投稿アルバム特典';

  @override
  String get lunaBenefitHeadTrans => '自動翻訳特典';

  @override
  String get lunaBoostBenefit1 => 'ポスト写真を優先表示';

  @override
  String get lunaBoostBenefit1Desc => 'ポスト写真を1時間、より多くの人に\n優先的に表示します。';

  @override
  String get lunaBoostBenefit2 => 'ポスト写真におすすめマーク（PICK）';

  @override
  String get lunaBoostBenefit2Desc =>
      '自分のポスト写真に特別なおすすめマーク\n（PICK）が付いて、もっと目立ちます。';

  @override
  String get lunaBoostBenefit3 => 'もっと多くの関心と反応を';

  @override
  String get lunaBoostBenefit3Desc => 'ポストがより多くの人に表示され、\n関心と反応を集めるチャンスが増えます。';

  @override
  String lunaAlbumBenefit1(int count) {
    return 'ポスト写真を最大$count枚登録';
  }

  @override
  String lunaAlbumBenefit1Desc(int count) {
    return 'ひとつのポストに写真を最大$count枚まで登録して\n日常をもっと豊かにシェアしましょう。';
  }

  @override
  String get lunaAlbumBenefit2 => '虹色の写真フレーム';

  @override
  String get lunaAlbumBenefit2Desc =>
      'ポスト写真のフレームを美しい虹色で飾って\n自分だけのポストを完成させましょう。';

  @override
  String get lunaAlbumBenefit3 => 'すべてのポストを制限なく閲覧';

  @override
  String get lunaAlbumBenefit3Desc =>
      'みんなが投稿したすべてのポストを制限なく\n閲覧して、いろいろな日常を楽しめます。';

  @override
  String get lunaTransBenefit1 => 'トークを自動翻訳';

  @override
  String get lunaTransBenefit1Desc => 'チャットを好きな言語に自動翻訳して\n言葉が違っても気軽に話せます。';

  @override
  String get lunaTransBenefit2 => 'コメントを自動翻訳';

  @override
  String get lunaTransBenefit2Desc => 'ポストのコメントも自動で翻訳して\nみんなの話をかんたんに理解できます。';

  @override
  String get lunaTransBenefit3 => '言葉の心配がないやり取り';

  @override
  String get lunaTransBenefit3Desc => '翻訳機能で韓国語と日本語の会話を\nもっと手軽に、自然に続けましょう。';

  @override
  String get storeLoadFailed => '商品を読み込めませんでした。';

  @override
  String boostStock(int count) {
    return '保有$count枚';
  }

  @override
  String passDays(int days) {
    return '$days日';
  }

  @override
  String get primePlanSection => 'プランを選ぶ';

  @override
  String get primeCancelDone => '自動更新を解約しました。';

  @override
  String get commonUnsubscribe => '解約';

  @override
  String get primeBenefitsSection => 'PRIME特典';

  @override
  String get primeSubscriptionNotice => '定期購読は同じ期間・同じ価格で自動更新され、\nいつでも解約できます。';

  @override
  String get primeSubInfoSection => '購読情報';

  @override
  String primeProductName(int months) {
    return 'PRIME $monthsか月';
  }

  @override
  String get primeInfoPrice => '購読料金';

  @override
  String get primeInfoStart => '購読開始日';

  @override
  String get primeInfoNextBilling => '次回決済日';

  @override
  String get primeInfoEndDate => '利用終了日';

  @override
  String primeMonthlyPrice(String price) {
    return '月額 ₩$price';
  }

  @override
  String primeBuyPrice(String price) {
    return '₩$price';
  }

  @override
  String get primeManageNotice => '解約しても現在の購読期間が終わるまで\nPRIME特典を引き続きご利用いただけます。';

  @override
  String primeCanceledNotice(String date) {
    return '$dateまでプライム特典をご利用いただけます。\n以降は自動的に一般会員に切り替わります。';
  }

  @override
  String get primeCancelTitle => 'プライムを解約しますか？';

  @override
  String primeCancelBody(String date) {
    return '解約すると次回決済日から\n自動決済は行われません。\n現在の購読期間（$date）までは\nプライム特典をご利用いただけます。';
  }

  @override
  String get primeResumeDone => '解約申請を取り消しました。次回決済日に自動更新されます。';

  @override
  String get primeBenefitAlbum => 'ポストアルバムパス無制限';

  @override
  String get primeBenefitAlbumDesc => '購読期間中、ポストアルバムを\n制限なくご利用いただけます。';

  @override
  String primeBenefitBoost(int count) {
    return '毎月ポストブースト$count個';
  }

  @override
  String get primeBenefitBoostDesc => 'ポストを1時間、より多くの人に\n優先的に表示します。';

  @override
  String get primeBenefitChat => '会話リクエスト・ボイスメッセージ無制限';

  @override
  String get primeBenefitChatDesc => '気になる相手に何度でも会話をリクエスト。';

  @override
  String get primeBenefitTranslate => '自動翻訳無制限';

  @override
  String get primeBenefitTranslateDesc => 'チャットもコメントも自動翻訳で楽々。';

  @override
  String get primeBenefitNoAds => '広告非表示';

  @override
  String get primeBenefitNoAdsDesc => 'アプリ内の広告が表示されません。';

  @override
  String get navPost => 'ポスト';

  @override
  String get navGarden => '月光ガーデン';

  @override
  String get navChat => 'チャット';

  @override
  String get navFriend => '友だち';

  @override
  String get navProfile => 'プロフィール';

  @override
  String get blockConfirmSuffix => 'さんをブロックしますか？';

  @override
  String get blockDescription =>
      'ブロックすると相手とのチャットが停止し、\n相手はこれ以上あなたにメッセージを送れなくなります。';

  @override
  String get blockEffectChat => 'チャットのブロック';

  @override
  String get blockEffectChatDesc => '相手とのチャットが停止し、\nこれ以上メッセージのやりとりができなくなります。';

  @override
  String get blockEffectProfile => 'プロフィールの非公開';

  @override
  String get blockEffectProfileDesc => '相手はあなたのプロフィールと投稿を\n見られなくなります。';

  @override
  String get blockAction => 'ブロックする';

  @override
  String get reportSelectReason => '通報の理由を選んでください。';

  @override
  String get reportPrivacyNotice => 'お知らせいただいた内容は、安全のため\n厳重に秘密として扱われます。';

  @override
  String get reportDetailHint => 'どのような点が問題だったか教えてください。';

  @override
  String reportWarning(String nickname) {
    return '通報すると$nicknameさんとの会話が終了し、友だち関係も解除されます。';
  }

  @override
  String get reportAction => '通報する';

  @override
  String get reportReasonIllegalAd => '違法な広告・宣伝';

  @override
  String get reportReasonRomanceScam => 'ロマンス詐欺';

  @override
  String get reportReasonSexualDeepfake => '偽造・加工された性的コンテンツ';

  @override
  String get reportReasonAbusive => '暴言・マナー違反';

  @override
  String get reportReasonCoercion => '強要・脅迫';

  @override
  String get reportReasonPrivacyLeak => '個人情報の流出';

  @override
  String get reportReasonOther => 'その他';

  @override
  String get interestGroupHobby => '趣味';

  @override
  String get interestGroupLifestyle => 'ライフスタイル';

  @override
  String get interestGroupCulture => 'カルチャー・エンタメ';

  @override
  String get interestGroupSports => 'スポーツ';

  @override
  String get interestTravel => '旅行';

  @override
  String get interestPhoto => '写真';

  @override
  String get interestArt => '絵・アート';

  @override
  String get interestReading => '読書';

  @override
  String get interestMusic => '音楽';

  @override
  String get interestMovie => '映画';

  @override
  String get interestDrama => 'ドラマ';

  @override
  String get interestGame => 'ゲーム';

  @override
  String get interestWorkout => '運動';

  @override
  String get interestCooking => '料理';

  @override
  String get interestCafe => 'カフェめぐり';

  @override
  String get interestPet => 'ペット';

  @override
  String get interestCamping => '自然・キャンプ';

  @override
  String get interestExhibition => 'ライブ・展示';

  @override
  String get interestSinging => '歌・楽器';

  @override
  String get interestSelfDev => '自己啓発';

  @override
  String get interestFinance => '資産運用';

  @override
  String get interestIt => 'IT・テクノロジー';

  @override
  String get interestFashion => 'ファッション';

  @override
  String get interestBeauty => 'ビューティー';

  @override
  String get interestWellbeing => '健康・ウェルビーイング';

  @override
  String get interestMinimal => '整理・ミニマル';

  @override
  String get interestSustainable => 'サステナビリティ';

  @override
  String get interestKpop => 'K-POP';

  @override
  String get interestJpop => 'J-POP';

  @override
  String get interestAnime => 'アニメ';

  @override
  String get interestWebtoon => 'ウェブトゥーン・漫画';

  @override
  String get interestMusical => 'ミュージカル・演劇';

  @override
  String get interestFestival => 'フェス';

  @override
  String get interestSoccer => 'サッカー';

  @override
  String get interestBaseball => '野球';

  @override
  String get interestBasketball => 'バスケットボール';

  @override
  String get interestGolf => 'ゴルフ';

  @override
  String get interestTennis => 'テニス';

  @override
  String get interestSwimming => '水泳';

  @override
  String get interestClimbing => '登山・クライミング';

  @override
  String get interestCycling => '自転車';

  @override
  String get cityKrSeoul => 'ソウル';

  @override
  String get cityKrBusan => '釜山';

  @override
  String get cityKrDaegu => '大邱';

  @override
  String get cityKrIncheon => '仁川';

  @override
  String get cityKrGwangju => '光州';

  @override
  String get cityKrDaejeon => '大田';

  @override
  String get cityKrUlsan => '蔚山';

  @override
  String get cityKrSejong => '世宗';

  @override
  String get cityKrSuwon => '水原';

  @override
  String get cityKrGoyang => '高陽';

  @override
  String get cityKrSeongnam => '城南';

  @override
  String get cityJpTokyo => '東京';

  @override
  String get cityJpOsaka => '大阪';

  @override
  String get cityJpKyoto => '京都';

  @override
  String get cityJpNagoya => '名古屋';

  @override
  String get cityJpYokohama => '横浜';

  @override
  String get cityJpFukuoka => '福岡';

  @override
  String get cityJpSapporo => '札幌';

  @override
  String get cityJpKobe => '神戸';

  @override
  String get cityJpSendai => '仙台';

  @override
  String get errorUserNotFound => 'ユーザーが見つかりません。';

  @override
  String get errorProviderDisabled => '現在この方法ではログインできません。';

  @override
  String get errorNicknameInvalid => '使用できないニックネームです。';

  @override
  String get errorNicknameDuplicate => 'すでに使われているニックネームです。';

  @override
  String get errorNicknameFormat => 'ニックネームは記号・絵文字なしの10文字以内で入力してください。';

  @override
  String get errorAgeRestricted => '18歳以上のみ登録できます。';

  @override
  String get errorPostPhotoRequired => 'ポスト写真を登録してください。';

  @override
  String get errorPostPhotoNotFound => '写真が見つかりません。';

  @override
  String get errorPostPhotoNotMine => '自分の写真のみ削除できます。';

  @override
  String errorPostPhotoLimit(int count) {
    return '写真は最大$count枚まで登録できます。先に既存の写真を削除してください。';
  }

  @override
  String get errorPostPhotoLocked => 'ロックされた写真です。ポストアルバムパスを利用すると再び使えます。';

  @override
  String errorPostReplaceLimit(int count) {
    return '今日の写真の入れ替え回数（$count回）をすべて使いました。明日またご利用ください。';
  }

  @override
  String errorPostReplaceFreeLimit(int count) {
    return '写真は1日$count回まで入れ替えできます。明日またご利用ください。';
  }

  @override
  String get errorPostNotPublishedToday => '今日登録されたポストがありません。';

  @override
  String get errorGardenTargetBlocked => '今はこのユーザーにコメントを残せません。';

  @override
  String errorCommentTooLong(int count) {
    return 'コメントは$count文字まで入力できます。';
  }

  @override
  String errorCommentDepthExceeded(int count) {
    return '返信は$count段階までです。';
  }

  @override
  String get errorCommentParentNotFound => '返信するコメントが見つかりません。';

  @override
  String get errorCommentImageKeyInvalid => '添付した写真が正しくありません。選び直してください。';

  @override
  String get errorCommentReplyNotAllowed => '返信は投稿者とコメントした人が交互にやり取りできます。';

  @override
  String get errorCommentAlreadyReplied =>
      'このコメントにはもう返信があります。返信は1つのコメントに1つまでです。';

  @override
  String get errorCommentOwnPost => '自分のポストにはコメントできません。届いたコメントをタップして返信してみましょう。';

  @override
  String get errorDailyQuestionNotReady => '今日の質問はまだ準備中です。';

  @override
  String get errorDailyAnswerNotFound => 'ひとことが見つかりません。';

  @override
  String get errorDailyAnswerAlready => '今日はすでにひとことを残しました。';

  @override
  String errorDailyAnswerTooLong(int count) {
    return '$count文字まで入力できます。';
  }

  @override
  String get errorDailyAnswerImageKeyInvalid => '添付した写真が正しくありません。選び直してください。';

  @override
  String get errorDailyAnswerSelfLike => '自分のひとことには「いいね」できません。';

  @override
  String get errorDailyAnswerSelfComment =>
      '自分のひとことには先にコメントできません。ほかの人のコメントに返信してみましょう。';

  @override
  String get errorTranslateQuotaExceeded => '無料翻訳をすべて使いました。自動翻訳パスをご利用ください。';

  @override
  String get errorTranslateTargetRequired => '翻訳する相手を指定してください。';

  @override
  String get errorChatSelf => '自分自身には会話を申し込めません。';

  @override
  String get errorChatTargetBlocked => '今はこのユーザーに会話を申し込めません。';

  @override
  String get errorChatRequestPending => 'すでに会話を申し込んでいます。相手の返事をお待ちください。';

  @override
  String get errorChatRequestFreeExhausted =>
      '今日の無料会話リクエストをすべて使いました。プライムメンバーシップ会員は会話リクエストを制限なく自由にご利用いただけます。';

  @override
  String errorChatRequestRejectedCooldown(int hours) {
    return '断られた相手です。$hours時間後にもう一度リクエストできます。';
  }

  @override
  String get errorChatRequestNotFound => '申し込みが見つかりません。';

  @override
  String get errorChatRequestAlreadyHandled => 'すでに処理された申し込みです。';

  @override
  String get errorChatAcceptNotReceiver => '自分が受け取った申し込みのみ承認できます。';

  @override
  String get errorChatRejectNotReceiver => '自分が受け取った申し込みのみ辞退できます。';

  @override
  String get errorRoomAlreadyActive => 'すでに進行中の会話があります。';

  @override
  String get errorChatRoomNotFound => 'チャットルームが見つかりません。';

  @override
  String get errorChatRoomClosed => '終了したチャットルームです。';

  @override
  String get errorChatNotMember => '参加中のチャットルームではありません。';

  @override
  String get errorFriendSelf => '自分自身には友だち申請を送れません。';

  @override
  String get errorFriendTargetBlocked => '今はこのユーザーに友だち申請を送れません。';

  @override
  String get errorFriendAlready => 'すでに友だちです。';

  @override
  String get errorFriendNotYet => 'まだ友だちではありません。';

  @override
  String get errorFriendNotMine => '自分の友だち関係ではありません。';

  @override
  String get errorFriendRequestPending => 'すでに友だち申請をやりとりしています。返事をお待ちください。';

  @override
  String get errorFriendRequestAlreadyAccepted => 'すでに友だちになった申請です。';

  @override
  String get errorFriendRequestNotFound => '友だち申請が見つかりません。';

  @override
  String get errorFriendAcceptNotReceiver => '自分が受け取った申請のみ承認できます。';

  @override
  String get errorFriendRejectNotReceiver => '自分が受け取った申請のみ辞退できます。';

  @override
  String get errorFriendCancelNotSender => '自分が送った申請のみ取り消せます。';

  @override
  String get errorFriendLimitExceeded => '友だちリストがいっぱいのため、これ以上追加できません。';

  @override
  String get errorFriendNoTodayPost => '友だちはまだ今日のポストを共有していません。';

  @override
  String get errorStoreProductNotFound => '存在しない商品です。';

  @override
  String get errorStoreProductInvalid => '商品の構成が正しくありません。';

  @override
  String get errorStoreBoostNone => '保有しているブーストがありません。';

  @override
  String get errorStoreBoostAlreadyActive => 'すでに使用中のブーストです。';

  @override
  String get errorStoreAlreadySubscribed => 'すでにPrimeを購読中です。';

  @override
  String get errorStoreNotSubscribed => '購読中ではありません。';

  @override
  String get errorStoreAlreadyCanceled => 'すでに自動更新を解約しています。';

  @override
  String get errorStoreNotCanceled => '解約申請中の購読ではありません。';

  @override
  String get errorStoreAlreadyOwned => 'すでに保有中の商品です。';

  @override
  String get errorStoreReceiptInvalid => '決済情報を確認できません。';

  @override
  String get errorStorePurchaseFailed => '現在、決済を処理できません。';

  @override
  String get errorModerationSelf => '自分自身は対象にできません。';

  @override
  String get errorTargetBlockedOrReported => '今はこのユーザーを表示できません。';

  @override
  String get errorNetworkTimeout => 'サーバーの応答が遅れています。しばらくしてからもう一度お試しください。';

  @override
  String get errorNetworkUnreachable => 'サーバーに接続できません。ネットワークをご確認ください。';

  @override
  String get errorNetworkUnknown => '通信中に問題が発生しました。';

  @override
  String get errorSocketDisconnected => '接続が切れました。しばらくしてからもう一度送信してください。';

  @override
  String get errorSocketSendTimeout => 'メッセージを送信できませんでした。もう一度お試しください。';

  @override
  String get errorUnknown => 'リクエストを処理できませんでした。';

  @override
  String regionLabelFormat(String country, String city) {
    return '$country、$city';
  }

  @override
  String get voiceStop => '録音停止';

  @override
  String get voicePlay => '試聴';

  @override
  String get voiceDelete => '録音を削除';

  @override
  String get voiceSend => 'メッセージを送る';

  @override
  String get voiceRecord => '音声メッセージ';

  @override
  String get voicePermissionDenied => 'マイクの許可が必要です。設定から許可してください。';

  @override
  String get errorChatVoiceKeyRequired => '音声ファイルがアップロードされていません。';

  @override
  String get errorChatVoiceKeyInvalid => '無効な音声ファイルです。';

  @override
  String errorChatVoiceTooLong(String seconds) {
    return '音声メッセージは最大$seconds秒までです。';
  }

  @override
  String get chatRoomsVoicePreview => '音声メッセージ';
}

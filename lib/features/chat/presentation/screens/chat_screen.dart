import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/error/api_exception.dart';
import '../../../../core/error/error_messages.dart';
import '../../../../core/providers.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/confirm_dialog.dart';
import '../../../../shared/widgets/design_canvas.dart';
import '../../../../shared/widgets/person_face.dart';
import '../../../../shared/widgets/photo_source_sheet.dart';
import '../../../../shared/widgets/translate_pass_button.dart';
import '../../../auth/presentation/providers/session_provider.dart';
import '../../../../core/network/packet.dart';
import '../../../friend/presentation/providers/friend_provider.dart';
import '../../../friend/presentation/widgets/friend_request_dialog.dart';
import '../../../garden/data/models/translate_access.dart';
import '../../../moderation/presentation/widgets/block_dialog.dart';
import '../../../moderation/presentation/widgets/report_dialog.dart';
import '../../../postinfo/data/models/post_info.dart';
import '../../../postinfo/presentation/providers/post_info_provider.dart';
import '../../../postinfo/presentation/screens/profile_view_screen.dart';
import '../../../store/data/models/store_models.dart';
import '../../../store/presentation/screens/pass_screen.dart';
import '../../data/models/chat_models.dart';
import '../providers/chat_provider.dart';
import '../providers/voice_player.dart';
import '../providers/voice_recorder.dart';
import '../widgets/chat_art.dart';
import '../widgets/photo_message.dart';
import '../widgets/voice_message.dart';

/// 채팅창 — 기획서 261011 **5장**, 시안 `Scene_Chat`(2026-10-25).
///
/// 히스토리는 REST로 읽고, 이후 메시지는 WebSocket으로 실시간 송수신한다.
/// 소켓 화면이라 공통 갱신 방침("낡았으면 1분마다 다시 읽기")의 예외다.
///
/// 위에서부터 머리(뒤로·사진·이름 나이 국기·[⋯]) → 안내 줄(문구 · [번역 | …]) →
/// 메시지 → 입력줄([사진] · 칸([GIF]) · [음성]/[보내기]). 시안은 **밝은 바탕**이다 — 앱의 다른 화면과 달리.
class ChatScreen extends ConsumerStatefulWidget {
  const ChatScreen({super.key, required this.room});

  final ChatRoomSummary room;

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final _controller = TextEditingController();
  final _scrollController = ScrollController();

  /// 음성 전송 중. 올리기 버튼을 두 번 눌러 같은 녹음이 두 번 가는 걸 막는다.
  bool _sendingVoice = false;

  /// 보내기 전의 사진(한 장). 글 없이 사진만 보내도 된다(수정사항 12-24).
  ({Uint8List bytes, int width, int height})? _photo;
  bool _sendingPhoto = false;

  /// 이 방에서 번역이 되는가(기획 5장 — "대화방 5개까지, 삭제 전까지 계속").
  ///
  /// **방에 들어올 때 한 번** 자리를 잡는다. 이미 연 방이면 자리를 더 쓰지 않는다.
  TranslateAccess? _translate;

  /// 이미 친구인가 — 들어올 때는 방 종류(FRIEND)로, 채팅창 안에서 친구가 되면 그 자리에서 true.
  /// 친구가 되면 [⋯]의 [친구 신청]을 숨긴다(방 종류는 서버가 FRIEND로 바꾸지만 [widget.room]은 들어올 때 값이다).
  late bool _isFriend = widget.room.type == 'FRIEND';

  /// 지난 프레임의 키보드 높이. 키보드가 올라오면 목록이 줄어 마지막 메시지가 가려지므로 아래로 내린다.
  double _keyboard = 0;

  @override
  void initState() {
    super.initState();
    _openTranslate();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // 눌렀을 때 **바뀌어 나오는** 그림은 미리 읽어 둔다 — 처음 바꿔 그릴 때 읽느라 늦지 않게.
    // (그래도 바뀌는 한 프레임은 빌 수 있어 [▶]↔[Ⅱ]는 `gaplessPlayback`도 켰다)
    for (final asset in const [
      ChatArt.play,
      ChatArt.pause,
      ChatArt.sendOn,
      ChatArt.sendOff,
      ChatArt.delete,
      ChatArt.photoRemove,
    ]) {
      precacheImage(AssetImage(asset), context);
    }
  }

  Future<void> _openTranslate() async {
    try {
      final access = await ref
          .read(gardenApiProvider)
          .openRoomTranslate(widget.room.roomId);
      if (!mounted) return;
      setState(() => _translate = access);

      // 다 썼으면 기획서가 정해 둔 문구를 띄운다.
      // 공급자가 아직 없을 때는 "다 썼다"가 아니다 — 자리도 안 깎였다.
      if (!access.granted && !access.unlimited && access.providerReady) {
        _notice(L10n.of(context).translateRoomExhausted);
      }
    } on ApiException {
      // 번역은 곁가지다 — 실패해도 대화는 그대로 한다.
      if (mounted) setState(() => _translate = TranslateAccess.unavailable);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _notice(String text) {
    ConfirmDialog.notice(context, text);
  }

  /// [음성] — 녹음 시작. 권한이 없으면 안내만 하고 아무것도 바꾸지 않는다.
  Future<void> _startRecording() async {
    // 듣고 있던 게 있으면 멈춘다. 녹음과 재생이 겹치면 마이크에 그 소리가 섞인다.
    await ref.read(voicePlayerProvider.notifier).stop();
    final ok = await ref.read(voiceRecorderProvider.notifier).start();
    if (!mounted || ok) return;
    _notice(L10n.of(context).voicePermissionDenied);
  }

  /// [녹음 삭제] — 파일을 지우고 기본 입력줄로 돌아간다.
  Future<void> _discardVoice() async {
    await ref.read(voicePlayerProvider.notifier).stop();
    await ref.read(voiceRecorderProvider.notifier).discard();
  }

  /// 녹음본의 [보내기] — 녹음 파일을 올리고 메시지로 보낸다.
  Future<void> _sendVoice() async {
    final myId = ref.read(sessionProvider).profile?.id;
    if (myId == null) return;

    final recorder = ref.read(voiceRecorderProvider.notifier);
    final take = ref.read(voiceRecorderProvider);
    final bytes = await recorder.readBytes();
    if (!mounted) return;
    if (bytes == null || bytes.isEmpty) {
      // 파일이 사라졌거나 길이가 0. 남은 상태만 정리하고 끝낸다.
      await recorder.discard();
      return;
    }

    setState(() => _sendingVoice = true);
    // 재생 중이던 미리듣기를 멈춰야 보낸 뒤 상태가 깨끗해진다.
    await ref.read(voicePlayerProvider.notifier).stop();
    final error = await ref
        .read(chatMessagesProvider(widget.room.roomId).notifier)
        .sendVoice(
          bytes: bytes,
          durationMs: take.elapsed.inMilliseconds,
          myUserId: myId,
        );
    if (!mounted) return;
    setState(() => _sendingVoice = false);

    if (error != null) {
      // 실패해도 녹음은 남겨 둔다 — 다시 누르면 그대로 재전송할 수 있다.
      _notice(errorMessage(L10n.of(context), error));
      return;
    }
    await recorder.discard();
    if (!mounted) return;
    _scrollToBottom();
  }

  /// [사진] — 앨범·카메라에서 한 장을 골라 입력줄 위에 올려 둔다. 보내기는 [보내기]가 한다.
  Future<void> _pickPhoto() async {
    if (_sendingPhoto) return;
    FocusScope.of(context).unfocus(); // 함정 #88
    final l10n = L10n.of(context);
    final choice = await PhotoSourceSheet.show(
      context,
      title: l10n.commentsAttachImage,
      subtitle: l10n.chatPhotoSheetSubtitle,
    );
    if (choice == null || !mounted) return;
    final file = await ImagePicker().pickImage(
      source: choice == PhotoSource.camera
          ? ImageSource.camera
          : ImageSource.gallery,
      maxWidth: 1600,
      maxHeight: 1600,
      imageQuality: 85,
    );
    if (file == null) return;
    final bytes = await file.readAsBytes();
    // 찍은 방향(EXIF)까지 반영된 크기 — 화면에 그려지는 그대로다.
    final image = await decodeImageFromList(bytes);
    final photo = (bytes: bytes, width: image.width, height: image.height);
    image.dispose();
    if (!mounted) return;
    setState(() => _photo = photo);
    _scrollToBottom(); // 사진 줄만큼 목록이 줄어 마지막 메시지가 가려진다.
  }

  /// 올려 둔 것을 보낸다 — 사진만 · 글만 · 둘 다(사진 → 글, 메시지 두 개).
  Future<void> _send() async {
    if (_sendingPhoto) return;
    final myId = ref.read(sessionProvider).profile?.id;
    if (myId == null) return;

    final photo = _photo;
    if (photo != null) {
      setState(() => _sendingPhoto = true);
      final error = await ref
          .read(chatMessagesProvider(widget.room.roomId).notifier)
          .sendImage(
            bytes: photo.bytes,
            width: photo.width,
            height: photo.height,
            myUserId: myId,
          );
      if (!mounted) return;
      setState(() {
        _sendingPhoto = false;
        if (error == null) _photo = null; // 실패하면 남겨 둔다 — 다시 누르면 그대로 보낸다.
      });
      if (error != null) {
        _notice(errorMessage(L10n.of(context), error));
        return;
      }
      _scrollToBottom();
    }

    final text = _controller.text.trim();
    if (text.isEmpty) return;

    _controller.clear();
    final error = await ref
        .read(chatMessagesProvider(widget.room.roomId).notifier)
        .send(text, myId);
    if (!mounted) return;
    if (error != null) {
      _controller.text = text; // 사라지지 않게 입력칸에 되돌려 준다
      _notice(errorMessage(L10n.of(context), error));
      return;
    }
    _scrollToBottom();
  }

  /// [GIF] — 🚧 검색 API 키(KLIPY·Tenor)가 아직 없다. 버튼을 죽이지 않고 이유를 말한다
  /// (사용자 결정 2026-10-25: GIF는 되살리고 키는 나중에).
  void _openGif() => _notice(L10n.of(context).chatGifNotReady);

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
      );
    });
  }

  /// [친구 신청] — 기획서 5장 *"친구 신청 안내 팝업 출력"*. 팝업은 [프로필 보기]의 것과 한 벌이다
  /// (5-1 — 한마디는 선택, 100자). 상대가 수락하면 친구가 된다.
  Future<void> _requestFriend() async {
    final l10n = L10n.of(context);
    final info = await _partnerInfo();
    if (info == null || !mounted) return;

    final message = await showFriendRequestDialog(context, info: info);
    if (message == null || !mounted) return;

    final error = await ref
        .read(friendActionsProvider)
        .request(widget.room.partnerId, message: message.isEmpty ? null : message);
    if (!mounted) return;
    _notice(error == null ? l10n.chatFriendRequestSent : errorMessage(l10n, error));
  }

  /// 같은 채팅창에서 상대가 친구 신청을 보냈다 — 기획서 5-1 *"신청자와 수신자가 동일한 곳에서 채팅 중일 경우에는
  /// [받은 친구 신청] 팝업을 채팅창 위에 바로 출력"*.
  ///
  /// 서버는 친구 신청마다 받는 사람에게 `FRIEND_REQ_INCOMING`을 이미 보낸다 — 채팅창은 **보낸 이가 이 방 상대일 때만** 듣는다.
  /// 바깥·뒤로 가기로 닫으면 아무 답도 하지 않는다(거절이 아니다) — 신청은 [친구] › [받은 신청]에 그대로 남는다.
  bool _incomingOpen = false;

  Future<void> _showIncomingFriendRequest(String friendshipId) async {
    if (_incomingOpen) return;
    _incomingOpen = true;
    try {
      // 상대의 한마디는 방금 생겼다 — [프로필 보기]가 열려 있어 들고 있던 옛 정보를 쓰면 빈칸이 된다.
      ref.invalidate(postInfoProvider(widget.room.partnerId));
      final info = await _partnerInfo();
      if (info == null || !mounted) return;

      final accept = await showIncomingFriendRequestDialog(context, info: info);
      if (accept == null || !mounted) return;

      final actions = ref.read(friendActionsProvider);
      final error = accept
          ? await actions.accept(friendshipId)
          : await actions.reject(friendshipId);
      if (!mounted) return;
      final l10n = L10n.of(context);
      if (error != null) {
        _notice(errorMessage(l10n, error));
      } else if (accept) {
        setState(() => _isFriend = true);
        // [프로필 보기]를 열어 둔 채 수락했으면 그 화면의 [친구 신청] 버튼도 사라져야 한다.
        ref.invalidate(postInfoProvider(widget.room.partnerId));
        _notice(l10n.chatFriendAccepted(widget.room.partnerNickname));
      }
    } finally {
      _incomingOpen = false;
    }
  }

  /// 친구 팝업 머리(사진·이름·지역·접속)에 쓸 상대 [포스트 정보]. 못 읽으면 이유를 말하고 null.
  Future<PostInfo?> _partnerInfo() async {
    try {
      return await ref.read(postInfoProvider(widget.room.partnerId).future);
    } on ApiException catch (e) {
      if (mounted) _notice(errorMessage(L10n.of(context), e));
      return null;
    }
  }

  /// 신고·차단은 서버가 대화방을 종료시키므로, 성공하면 화면을 닫고 목록으로 돌아간다.
  Future<void> _report() async {
    final l10n = L10n.of(context);
    final done = await ReportDialog.show(
      context,
      targetUserId: widget.room.partnerId,
    );
    if (done != true || !mounted) return;
    _leaveWith(l10n.chatReportDone);
  }

  /// 화면을 닫고 **목록 위에** 안내를 띄운다. 먼저 띄우면 `pop()`이 안내 창을 닫아 버린다.
  void _leaveWith(String message) {
    final navigator = Navigator.of(context)..pop();
    ConfirmDialog.notice(navigator.context, message);
  }

  Future<void> _block() async {
    final l10n = L10n.of(context);
    final done = await BlockDialog.show(
      context,
      targetUserId: widget.room.partnerId,
    );
    if (done != true || !mounted) return;
    _leaveWith(l10n.chatBlockDone(widget.room.partnerNickname));
  }

  /// [대화방 나가기] — 기획서 5장 *"방 나가기 안내 팝업 출력 및 채팅방 삭제"*.
  /// 되돌릴 수 없으니 한 번 묻는다(예전에는 누르자마자 나갔다).
  Future<void> _leave() async {
    final l10n = L10n.of(context);
    final ok = await ConfirmDialog.show(
      context,
      l10n.chatLeaveConfirm,
      title: l10n.chatMenuLeave,
    );
    if (!ok || !mounted) return;
    final error = await ref
        .read(chatActionsProvider)
        .leave(widget.room.roomId);
    if (!mounted) return;
    if (error != null) {
      _notice(errorMessage(L10n.of(context), error));
      return;
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final s = DesignCanvas.scaleOf(context);
    final messages = ref.watch(chatMessagesProvider(widget.room.roomId));
    final myId = ref.watch(sessionProvider).profile?.id;
    // 신청 수락·[대화하기]로 들어오면 방 정보에 성별이 없다 — 대화 목록이 아는 값을 쓴다.
    final gender =
        widget.room.partnerGender ??
        ref.watch(
          chatRoomsProvider.select(
            (rooms) => rooms.valueOrNull
                ?.where((r) => r.roomId == widget.room.roomId)
                .firstOrNull
                ?.partnerGender,
          ),
        );

    // 새 메시지가 오면 아래로 스크롤.
    ref.listen(chatMessagesProvider(widget.room.roomId), (_, _) {
      _scrollToBottom();
    });
    // 5-1 — 이 방 상대가 보낸 친구 신청은 채팅창 위에 바로 띄운다.
    // 내가 보낸 신청을 상대가 받아 주면 이 방이 친구 방이 된다(`FRIEND_STATE` accepted · roomId = 이 방).
    ref.listen(socketPacketProvider, (_, next) {
      final packet = next.valueOrNull;
      if (packet == null) return;
      if (packet.op == Op.friendReqIncoming &&
          packet.data['fromUserId'] == widget.room.partnerId) {
        final friendshipId = packet.data['friendshipId'] as String?;
        if (friendshipId != null) _showIncomingFriendRequest(friendshipId);
      } else if (packet.op == Op.friendState &&
          packet.data['state'] == 'accepted' &&
          packet.data['roomId'] == widget.room.roomId) {
        setState(() => _isFriend = true);
      }
    });
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    if (keyboard > _keyboard) _scrollToBottom();
    _keyboard = keyboard;

    // 밝은 바탕이라 상태바 글자를 어둡게 — 앱의 다른 화면은 어두운 바탕이다.
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: ChatArt.paper,
        body: DecoratedBox(
          decoration: const BoxDecoration(
            image: DecorationImage(
              image: AssetImage(ChatArt.background),
              fit: BoxFit.cover,
            ),
          ),
          child: Column(
            children: [
              _Header(
                room: widget.room,
                gender: gender,
                onLeave: _leave,
                // 이미 친구면 null — 메뉴에서 [친구 신청]이 빠진다.
                onRequestFriend: _isFriend ? null : _requestFriend,
                onReport: _report,
                onBlock: _block,
              ),
              Image.asset(
                ChatArt.headerShadow,
                width: double.infinity,
                height: ChatArt.headerShadowHeight * s,
                fit: BoxFit.fill,
              ),
              _NoticeRow(translate: _translate),
              Expanded(
                child: messages.when(
                  loading: () => const Center(
                    child: CircularProgressIndicator(color: ChatArt.sloganInk),
                  ),
                  error: (error, _) => Center(
                    child: Text(
                      l10n.chatLoadFailed,
                      style: TextStyle(
                        color: ChatArt.timeInk,
                        fontSize: ChatArt.timeFont * s,
                      ),
                    ),
                  ),
                  data: (list) => ListView(
                    controller: _scrollController,
                    padding: EdgeInsets.only(
                      top: (ChatArt.listTop -
                              ChatArt.noticeTop -
                              ChatArt.infoTransSize.height) *
                          s,
                      bottom: 30 * s,
                    ),
                    children: [
                      // 날짜가 바뀌는 자리마다 구분 글자를 넣는다.
                      // 없으면 어제 밤 대화와 오늘 대화가 한 덩어리로 붙어 보인다.
                      for (var i = 0; i < list.length; i++) ...[
                        if (_startsNewDay(list, i))
                          _DateDivider(date: list[i].createdAt),
                        _MessageRow(
                          message: list[i],
                          mine: list[i].senderId == myId,
                          first: i == 0 || !_sameGroup(list[i - 1], list[i]),
                          last:
                              i == list.length - 1 ||
                              !_sameGroup(list[i], list[i + 1]),
                          avatarUrl: widget.room.partnerPhotoUrl,
                          gender: gender,
                          onAvatar: () =>
                              showProfileView(context, widget.room.partnerId),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              if (_photo case final photo?)
                ChatPhotoStrip(
                  bytes: photo.bytes,
                  sending: _sendingPhoto,
                  onRemove: () => setState(() => _photo = null),
                ),
              _InputBar(
                controller: _controller,
                phase: ref.watch(voiceRecorderProvider).phase,
                sendingVoice: _sendingVoice,
                hasPhoto: _photo != null,
                sendingPhoto: _sendingPhoto,
                onPhoto: _pickPhoto,
                onGif: _openGif,
                onSend: _send,
                onRecord: _startRecording,
                onStopRecording: () =>
                    ref.read(voiceRecorderProvider.notifier).stop(),
                onDiscardVoice: _discardVoice,
                onSendVoice: _sendVoice,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 둥근 사진 + 그 위에 얹는 얇은 틀(`frame_chat_profile` · `frame_chat_commentprofile_`).
class _RingedPhoto extends StatelessWidget {
  const _RingedPhoto({
    required this.url,
    required this.gender,
    required this.ring,
    required this.size,
  });

  final String? url;
  final String? gender;
  final String ring;

  /// 논리 픽셀(배율 적용 후).
  final double size;

  @override
  Widget build(BuildContext context) {
    // 틀 선이 사진 가장자리를 덮도록 사진을 아주 조금 안쪽으로.
    final inset = size * 0.02;
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        children: [
          Positioned.fill(
            left: inset,
            top: inset,
            right: inset,
            bottom: inset,
            child: PersonFace(photoUrl: url, gender: gender),
          ),
          Positioned.fill(
            child: Image.asset(ring, filterQuality: FilterQuality.medium),
          ),
        ],
      ),
    );
  }
}

/// 머리 — 뒤로(`52`) · 사진(`155`) · `미유 24 🇯🇵`(`319`) · [⋯](`967`). 모두 `y 190` 선에 맞춘다.
class _Header extends StatelessWidget {
  const _Header({
    required this.room,
    required this.gender,
    required this.onLeave,
    required this.onRequestFriend,
    required this.onReport,
    required this.onBlock,
  });

  final ChatRoomSummary room;
  final String? gender;
  final VoidCallback onLeave;
  final VoidCallback? onRequestFriend;
  final VoidCallback onReport;
  final VoidCallback onBlock;

  @override
  Widget build(BuildContext context) {
    final s = DesignCanvas.scaleOf(context);
    final top = MediaQuery.paddingOf(context).top;
    const rowTop = ChatArt.headerCenter - ChatArt.profileSize / 2;
    final rowHeight = ChatArt.profileSize * s;
    final flag = ChatArt.flagOf(room.partnerCountry);

    return SizedBox(
      // 시안의 상태바 자리(100) 대신 실제 상태바 높이를 쓴다.
      height:
          top + (ChatArt.headerBottom - ChatArt.statusBarInDesign) * s,
      child: Padding(
        padding: EdgeInsets.only(
          top: top + (rowTop - ChatArt.statusBarInDesign) * s,
        ),
        child: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            height: rowHeight,
            child: Stack(
              children: [
                // 뒤로 — 그림(32×54)이 작아서 누르는 자리를 사진 앞까지 넓힌다.
                Positioned(
                  left: 0,
                  top: 0,
                  bottom: 0,
                  width: (ChatArt.profileLeft - 10) * s,
                  child: Semantics(
                    button: true,
                    label: MaterialLocalizations.of(context).backButtonTooltip,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => Navigator.of(context).maybePop(),
                      child: Padding(
                        padding: EdgeInsets.only(left: ChatArt.backLeft * s),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: ArtImage(
                            ChatArt.back,
                            width: ChatArt.backSize.width,
                            height: ChatArt.backSize.height,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: ChatArt.profileLeft * s,
                  top: 0,
                  child: GestureDetector(
                    onTap: () => showProfileView(context, room.partnerId),
                    child: _RingedPhoto(
                      url: room.partnerPhotoUrl,
                      gender: gender,
                      ring: ChatArt.profileRing,
                      size: ChatArt.profileSize * s,
                    ),
                  ),
                ),
                Positioned(
                  left: ChatArt.nameLeft * s,
                  right: (DesignCanvas.width - ChatArt.viewMoreLeft + 20) * s,
                  top: 0,
                  bottom: 0,
                  child: Row(
                    children: [
                      Flexible(
                        child: Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(
                                text: room.partnerNickname,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              if (room.partnerAge != null)
                                TextSpan(text: ' ${room.partnerAge}'),
                            ],
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: ChatArt.nameInk,
                            fontSize: ChatArt.nameFont * s,
                            fontWeight: FontWeight.w400,
                            height: 1.2,
                          ),
                        ),
                      ),
                      if (flag != null) ...[
                        SizedBox(width: ChatArt.flagGap * s),
                        ArtImage(
                          flag,
                          width: ChatArt.flagSize,
                          height: ChatArt.flagSize,
                        ),
                      ],
                    ],
                  ),
                ),
                Positioned(
                  left: (ChatArt.viewMoreLeft - 30) * s,
                  right: 0,
                  top: 0,
                  bottom: 0,
                  child: _ManageMenu(
                    room: room,
                    onLeave: onLeave,
                    onRequestFriend: onRequestFriend,
                    onReport: onReport,
                    onBlock: onBlock,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// [⋯] 채팅 관리 패널 — 프로필 보기 · 신고하기 · 차단하기 · 친구 신청 · 대화방 나가기.
///
/// 🚧 패널 시안·그림은 아직 안 왔다 — 글자만 있는 흰 메뉴로 자리를 채운다(예전 `Icons.*` 아이콘은 뺐다).
class _ManageMenu extends StatelessWidget {
  const _ManageMenu({
    required this.room,
    required this.onLeave,
    required this.onRequestFriend,
    required this.onReport,
    required this.onBlock,
  });

  final ChatRoomSummary room;
  final VoidCallback onLeave;
  final VoidCallback? onRequestFriend;
  final VoidCallback onReport;
  final VoidCallback onBlock;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final s = DesignCanvas.scaleOf(context);
    PopupMenuItem<String> item(String value, String label) => PopupMenuItem(
      value: value,
      child: Text(
        label,
        style: const TextStyle(color: ChatArt.nameInk, fontSize: 15),
      ),
    );

    return PopupMenuButton<String>(
      color: Colors.white,
      tooltip: '',
      position: PopupMenuPosition.under,
      onSelected: (value) {
        if (value == 'leave') onLeave();
        if (value == 'friend') onRequestFriend?.call();
        if (value == 'report') onReport();
        if (value == 'block') onBlock();
        if (value == 'profile') showProfileView(context, room.partnerId);
      },
      // 순서는 기획서 5장 — 보기 → 신고 → 차단 → 친구 → 나가기.
      itemBuilder: (context) => [
        item('profile', l10n.chatMenuProfile),
        item('report', l10n.chatMenuReport),
        item('block', l10n.chatMenuBlock),
        // 이미 친구면(들어올 때 FRIEND 방 · 채팅창 안에서 친구가 됨) 부르는 쪽이 null을 넘긴다.
        if (onRequestFriend != null) item('friend', l10n.chatMenuFriendRequest),
        item('leave', l10n.chatMenuLeave),
      ],
      child: Padding(
        padding: EdgeInsets.only(left: 30 * s),
        child: Align(
          alignment: Alignment.centerLeft,
          child: ArtImage(
            ChatArt.viewMore,
            width: ChatArt.viewMoreSize.width,
            height: ChatArt.viewMoreSize.height,
          ),
        ),
      ),
    );
  }
}

/// `작은 배려, 아름다운 대화` · [⭐ 번역 | 4일] (`52, 338` · `757, 312`).
class _NoticeRow extends StatelessWidget {
  const _NoticeRow({required this.translate});

  final TranslateAccess? translate;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final s = DesignCanvas.scaleOf(context);
    final state = translate;
    final label = state == null
        ? null
        : TranslatePassButton.labelOf(l10n, state).$1;
    final top = ChatArt.noticeTop - ChatArt.headerBottom - ChatArt.headerShadowHeight;

    return Padding(
      padding: EdgeInsets.only(top: top * s),
      child: SizedBox(
        height: ChatArt.infoTransSize.height * s,
        child: Row(
          children: [
            SizedBox(width: ChatArt.sloganLeft * s),
            Expanded(
              child: Text(
                l10n.chatSlogan,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: ChatArt.sloganInk,
                  fontSize: ChatArt.sloganFont * s,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            // [번역] — 기획서 10-2-3 *"[채팅창] 화면의 [번역 패스] 버튼 클릭 시 [자동 번역 구매] 화면 호출"*.
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => Navigator.of(
                context,
              ).push(PassScreen.route(StoreKind.translatePass)),
              child: SizedBox(
                width: ChatArt.infoTransSize.width * s,
                height: ChatArt.infoTransSize.height * s,
                child: Stack(
                  children: [
                    ArtImage(
                      ChatArt.infoTrans,
                      width: ChatArt.infoTransSize.width,
                      height: ChatArt.infoTransSize.height,
                    ),
                    if (label != null)
                      Positioned(
                        left: ChatArt.infoTransLabel.left * s,
                        width: ChatArt.infoTransLabel.width * s,
                        top: 0,
                        bottom: 0,
                        child: Center(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              label,
                              style: TextStyle(
                                color: ChatArt.infoTransInk,
                                fontSize: 34 * s,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            SizedBox(
              width:
                  (DesignCanvas.width -
                      ChatArt.infoTransLeft -
                      ChatArt.infoTransSize.width) *
                  s,
            ),
          ],
        ),
      ),
    );
  }
}

/// 앞 메시지와 **날짜가 다른가**. 첫 메시지는 언제나 새 날이다.
bool _startsNewDay(List<ChatMessage> list, int i) {
  if (i == 0) return true;
  final a = list[i - 1].createdAt;
  final b = list[i].createdAt;
  return a.year != b.year || a.month != b.month || a.day != b.day;
}

/// 같은 사람이 **같은 분에** 이어 보냈는가 — 얼굴은 첫 줄에만, 시간은 마지막 줄에만 둔다(카카오톡처럼).
bool _sameGroup(ChatMessage a, ChatMessage b) =>
    a.senderId == b.senderId &&
    a.createdAt.difference(b.createdAt).inMinutes == 0 &&
    a.createdAt.minute == b.createdAt.minute;

/// `오늘` / `어제` / `2026. 08. 28.` — 시안에는 없지만(하루치만 그렸다) 날이 바뀌는 자리를 알려야 한다.
/// 시간 글자와 같은 색·크기로 가운데에 조용히 둔다.
class _DateDivider extends StatelessWidget {
  const _DateDivider({required this.date});

  final DateTime date;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final s = DesignCanvas.scaleOf(context);
    final today = DateTime.now();
    final days = DateTime(today.year, today.month, today.day)
        .difference(DateTime(date.year, date.month, date.day))
        .inDays;

    final label = switch (days) {
      0 => l10n.chatDateToday,
      1 => l10n.chatDateYesterday,
      _ => '${date.year}. ${date.month.toString().padLeft(2, '0')}. '
          '${date.day.toString().padLeft(2, '0')}.',
    };

    return Padding(
      padding: EdgeInsets.only(bottom: ChatArt.rowGap * s),
      child: Center(
        child: Text(
          label,
          style: TextStyle(
            color: ChatArt.timeInk,
            fontSize: ChatArt.timeFont * s,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

/// 말풍선 그림을 **9조각으로 늘려** 글 길이에 맞춘다.
///
/// 그림은 1080 캔버스 픽셀로 그려져 있으므로 캔버스를 `s`배로 줄인 채 원본 픽셀 좌표로
/// `drawImageNine`을 부른다 — 모서리·꼬리가 화면 배율대로 줄어든다.
///
/// ⚠️ `DecorationImage(centerSlice:)`는 쓰지 않는다. 배율(`scale: 1/s`)을 걸면 내부에서
/// `원본/배율×배율 == 원본`을 단언하는데, 부동소수 오차로 **깨진다**(실제로 깨졌다).
class _SlicedBubble extends StatefulWidget {
  const _SlicedBubble({
    required this.asset,
    required this.slice,
    required this.padding,
    required this.child,
  });

  final String asset;

  /// 늘어나는 가운데 조각(그림 원본 픽셀).
  final Rect slice;
  final EdgeInsets padding;
  final Widget child;

  @override
  State<_SlicedBubble> createState() => _SlicedBubbleState();
}

class _SlicedBubbleState extends State<_SlicedBubble> {
  ImageStream? _stream;
  ImageInfo? _image;
  late final _listener = ImageStreamListener((info, _) {
    if (mounted) setState(() => _image = info);
  });

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _resolve();
  }

  @override
  void didUpdateWidget(covariant _SlicedBubble oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.asset != widget.asset) _resolve();
  }

  void _resolve() {
    final stream = AssetImage(
      widget.asset,
    ).resolve(createLocalImageConfiguration(context));
    if (stream.key == _stream?.key) return;
    _stream?.removeListener(_listener);
    _stream = stream..addListener(_listener);
  }

  @override
  void dispose() {
    _stream?.removeListener(_listener);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = DesignCanvas.scaleOf(context);
    final size = ChatArt.bubbleSize;
    final slice = widget.slice;
    return CustomPaint(
      painter: _NinePainter(image: _image?.image, slice: slice, scale: s),
      child: ConstrainedBox(
        // 모서리 조각보다 작아지면 9조각이 뭉개진다 — 가장 작은 크기를 지킨다.
        constraints: BoxConstraints(
          minWidth: (size.width - slice.width + 1) * s,
          minHeight: (size.height - slice.height + 1) * s,
        ),
        child: Padding(padding: widget.padding * s, child: widget.child),
      ),
    );
  }
}

class _NinePainter extends CustomPainter {
  _NinePainter({required this.image, required this.slice, required this.scale});

  final ui.Image? image;
  final Rect slice;
  final double scale;

  @override
  void paint(Canvas canvas, Size size) {
    final img = image;
    if (img == null) return;
    canvas
      ..save()
      ..scale(scale);
    canvas.drawImageNine(
      img,
      slice,
      Rect.fromLTWH(0, 0, size.width / scale, size.height / scale),
      Paint()..filterQuality = FilterQuality.medium,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_NinePainter old) =>
      old.image != image || old.slice != slice || old.scale != scale;
}

/// 메시지 한 줄. 상대는 `[얼굴][말풍선] 시간`, 나는 `시간 [말풍선]`.
class _MessageRow extends StatelessWidget {
  const _MessageRow({
    required this.message,
    required this.mine,
    required this.first,
    required this.last,
    required this.onAvatar,
    this.avatarUrl,
    this.gender,
  });

  final ChatMessage message;
  final bool mine;

  /// 이어 보낸 묶음의 첫 줄(얼굴) · 마지막 줄(시간).
  final bool first;
  final bool last;
  final String? avatarUrl;
  final String? gender;
  final VoidCallback onAvatar;

  @override
  Widget build(BuildContext context) {
    final s = DesignCanvas.scaleOf(context);
    final time = TimeOfDay.fromDateTime(message.createdAt).format(context);

    final body = message.isVoice
        ? VoiceBubbleContent(message: message, scale: s)
        : Text(
            message.body,
            style: TextStyle(
              color: ChatArt.messageInk,
              fontSize: ChatArt.messageFont * s,
              height: ChatArt.messageLineHeight,
            ),
          );

    // 사진은 말풍선 틀 없이 그대로 놓는다.
    final Widget bubble = message.isImage
        ? ChatPhoto(message: message, scale: s)
        : _SlicedBubble(
            asset: mine ? ChatArt.myBubble : ChatArt.counterBubble,
            slice: mine ? ChatArt.mySlice : ChatArt.counterSlice,
            padding: message.isVoice
                ? ChatArt.voicePad
                : (mine ? ChatArt.myPad : ChatArt.counterPad),
            child: body,
          );

    final timeText = Padding(
      padding: EdgeInsets.only(bottom: ChatArt.timeLift * s),
      child: Text(
        time,
        style: TextStyle(color: ChatArt.timeInk, fontSize: ChatArt.timeFont * s),
      ),
    );

    final padding = EdgeInsets.only(
      left: ChatArt.sidePad * s,
      right: (DesignCanvas.width - ChatArt.myBubbleRight) * s,
      bottom: (last ? ChatArt.rowGap : ChatArt.groupGap) * s,
    );

    // 시간은 늘 보이고, 말풍선은 남은 폭 안에서 늘어난다(Flexible).
    // 내 말풍선은 왼쪽에 [ChatArt.myReserve]를 더 비워 둔다 — 시안에서 가장 긴 것이 700쯤이다.
    if (mine) {
      return Padding(
        padding: padding,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            SizedBox(width: ChatArt.myReserve * s),
            if (last) ...[timeText, SizedBox(width: ChatArt.timeGap * s)],
            Flexible(child: bubble),
          ],
        ),
      );
    }

    // 상대: 얼굴은 위에 붙고, 말풍선은 조금 아래에서 시작하며, 시간은 말풍선 아랫변에 맞춘다.
    return Padding(
      padding: padding,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (first)
            GestureDetector(
              onTap: onAvatar,
              child: _RingedPhoto(
                url: avatarUrl,
                gender: gender,
                ring: ChatArt.avatarRing,
                size: ChatArt.avatarSize * s,
              ),
            )
          else
            SizedBox(width: ChatArt.avatarSize * s),
          SizedBox(width: ChatArt.avatarToBubble * s),
          Flexible(
            child: Padding(
              padding: EdgeInsets.only(top: (first ? ChatArt.bubbleDrop : 0) * s),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Flexible(child: bubble),
                  if (last) ...[SizedBox(width: ChatArt.timeGap * s), timeText],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 입력줄(`2373`) — 기획서 5장 *"메세지 입력부 구성"*의 세 모습.
///
/// | | 왼쪽 | 칸 | 오른쪽 |
/// |---|---|---|---|
/// | 기본 | [사진] | 입력 · [GIF] | 글이나 사진이 있으면 [보내기], 없으면 [음성] |
/// | 녹음 중 | (빈자리) | 실시간 파형 · 경과 | [정지] |
/// | 녹음 완료 | [녹음 삭제] | 파형 · 길이 · [녹음 재생] | [보내기] |
class _InputBar extends StatelessWidget {
  const _InputBar({
    required this.controller,
    required this.phase,
    required this.sendingVoice,
    required this.hasPhoto,
    required this.sendingPhoto,
    required this.onPhoto,
    required this.onGif,
    required this.onSend,
    required this.onRecord,
    required this.onStopRecording,
    required this.onDiscardVoice,
    required this.onSendVoice,
  });

  final TextEditingController controller;
  final VoiceRecordPhase phase;
  final bool sendingVoice;
  final bool hasPhoto;
  final bool sendingPhoto;
  final VoidCallback onPhoto;
  final VoidCallback onGif;
  final VoidCallback onSend;
  final VoidCallback onRecord;
  final VoidCallback onStopRecording;
  final VoidCallback onDiscardVoice;
  final VoidCallback onSendVoice;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final s = DesignCanvas.scaleOf(context);
    final bottom = MediaQuery.paddingOf(context).bottom;

    Widget round(
      String asset,
      String label,
      VoidCallback? onTap, [
      double size = ChatArt.roundButton,
    ]) => Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: ArtImage(
          asset,
          width: size,
          height: size,
        ),
      ),
    );

    final left = switch (phase) {
      VoiceRecordPhase.idle => round(
        ChatArt.photo,
        l10n.commentsAttachImage,
        onPhoto,
      ),
      // 녹음 중에는 왼쪽 자리를 비운다 — [녹음 삭제]는 정지한 뒤에 생긴다(기획서 5장).
      VoiceRecordPhase.recording => SizedBox(width: ChatArt.roundButton * s),
      VoiceRecordPhase.preview => round(
        ChatArt.delete,
        l10n.voiceDelete,
        sendingVoice ? null : onDiscardVoice,
      ),
    };

    final inside = phase == VoiceRecordPhase.idle
        ? Padding(
            padding: EdgeInsets.only(
              left: ChatArt.inputTextLeft * s,
              right: 15 * s,
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: controller,
                    cursorColor: ChatArt.sloganInk,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => onSend(),
                    style: TextStyle(
                      color: ChatArt.messageInk,
                      fontSize: ChatArt.inputFont * s,
                    ),
                    decoration: InputDecoration(
                      isCollapsed: true,
                      border: InputBorder.none,
                      hintText: l10n.chatInputHint,
                      hintStyle: TextStyle(
                        color: ChatArt.hintInk,
                        fontSize: ChatArt.inputFont * s,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 15 * s),
                round(ChatArt.gif, 'GIF', onGif, ChatArt.gifInside),
              ],
            ),
          )
        : Padding(
            // 녹음 완료면 [녹음 재생](108)이 칸 오른쪽 끝에 붙는다(참고화면).
            padding: EdgeInsets.only(
              left: ChatArt.inputTextLeft * s,
              right: (phase == VoiceRecordPhase.preview ? 7 : 40) * s,
            ),
            child: VoiceRecordInside(scale: s, busy: sendingVoice),
          );

    final right = switch (phase) {
      // 글을 치거나 사진을 올려 두면 [음성]이 [보내기]로 바뀐다(기획서 5장 · 수정사항 12-24).
      VoiceRecordPhase.idle => ValueListenableBuilder<TextEditingValue>(
        valueListenable: controller,
        builder: (context, value, _) => !hasPhoto && value.text.trim().isEmpty
            ? round(ChatArt.record, l10n.voiceRecord, onRecord)
            : round(
                sendingPhoto ? ChatArt.sendOff : ChatArt.sendOn,
                l10n.voiceSend,
                sendingPhoto ? null : onSend,
              ),
      ),
      // 🚧 노란 [정지] 그림은 안 왔다 — 받은 것 중 [멈춤](`button_playstop`)을 같은 자리에 쓴다.
      VoiceRecordPhase.recording => Semantics(
        button: true,
        label: l10n.voiceStop,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onStopRecording,
          child: SizedBox(
            width: ChatArt.roundButton * s,
            height: ChatArt.roundButton * s,
            child: Center(
              child: ArtImage(
                ChatArt.pause,
                width: ChatArt.playSize,
                height: ChatArt.playSize,
              ),
            ),
          ),
        ),
      ),
      VoiceRecordPhase.preview => round(
        sendingVoice ? ChatArt.sendOff : ChatArt.sendOn,
        l10n.voiceSend,
        sendingVoice ? null : onSendVoice,
      ),
    };

    return Padding(
      padding: EdgeInsets.fromLTRB(
        ChatArt.inputLeft * s,
        20 * s,
        ChatArt.inputLeft * s,
        30 * s + bottom,
      ),
      child: Row(
        children: [
          left,
          SizedBox(width: ChatArt.inputGap * s),
          Expanded(
            child: SizedBox(
              height: ChatArt.inputFrameSize.height * s,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Image.asset(ChatArt.inputFrame, fit: BoxFit.fill),
                  ),
                  Positioned.fill(child: inside),
                ],
              ),
            ),
          ),
          SizedBox(width: ChatArt.inputGap * s),
          right,
        ],
      ),
    );
  }
}

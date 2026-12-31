import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/error/api_exception.dart';
import '../core/error/error_messages.dart';
import '../core/network/packet.dart';
import '../core/providers.dart';
import '../features/chat/data/models/chat_models.dart';
import '../features/chat/presentation/providers/chat_provider.dart';
import '../features/chat/presentation/screens/chat_screen.dart';
import '../features/chat/presentation/widgets/chat_request_dialog.dart';
import '../features/friend/presentation/widgets/friend_request_flow.dart';
import '../features/postinfo/presentation/providers/post_info_provider.dart';
import '../l10n/app_localizations.dart';
import '../shared/widgets/confirm_dialog.dart';
import 'open_popups.dart';
import 'push_notifications.dart';

/// 앱을 쓰는 중에 신청이 오면 **[대화 요청 수락]·[친구 수락] 팝업**을 띄운다(기획서 261228 4-3 · 5-1).
///
/// 언제 띄우나(기획 답 2026-12-31 — "채팅 중이나 글 쓰는 중에는 띄우지 않고, 나오면 띄운다"):
/// - **채팅창이 열려 있으면** 나온 뒤에. 단 **지금 채팅 중인 상대의 친구 신청**은 채팅창이 바로 띄우므로 여기서는 버린다.
/// - **글을 쓰는 중**(글 칸에 커서가 있음)이거나 다른 팝업·시트를 쓰는 중이면 그것이 끝난 뒤에.
/// - 앱이 내려가 있을 때 온 것은 돌아오면.
/// - 기다리는 동안 여러 개가 오면 **종류마다 마지막 하나만**, 차례로(대화 → 친구).
///   나머지는 [받은 신청]과 주메뉴 N마크가 알려 준다.
///
/// 푸시를 누르고 들어오면 **그 신청의 팝업**을 띄운다([pushedChatRequestProvider], /server 2026-12-18).
///
/// [대화 수락] = 수락하고 바로 채팅창 · [나가기]·바깥·뒤로 = 창만 닫는다(신청은 목록에 남는다).
/// 친구 쪽은 완료 팝업까지 [runIncomingFriendRequestFlow]가 맡는다.
class RequestPopupHost extends ConsumerStatefulWidget {
  const RequestPopupHost({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<RequestPopupHost> createState() => _RequestPopupHostState();
}

class _RequestPopupHostState extends ConsumerState<RequestPopupHost>
    with WidgetsBindingObserver {
  late final _open = ref.read(openPopupsProvider);

  /// 팝업·채팅창·글 칸 — 셋 중 하나라도 바뀌면 이제 띄워도 되는지 다시 본다.
  late final _blockers = Listenable.merge([
    _open.count,
    _open.chats,
    FocusManager.instance,
  ]);

  /// 아직 못 보여 준 대화 신청 id.
  String? _waitingChat;

  /// 아직 못 보여 준 친구 신청 id.
  String? _waitingFriend;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _blockers.addListener(_later);
    // 푸시를 눌러 앱이 켜졌으면 로그인이 끝나 여기까지 온 지금 띄운다(첫 화면이 그려진 뒤).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _takePushed(ref.read(pushedChatRequestProvider));
    });
  }

  void _takePushed(String? id) {
    if (id == null) return;
    ref.read(pushedChatRequestProvider.notifier).state = null;
    _waitingChat = id;
    // N마크도 지금 목록으로 — 앱이 자는 동안 소켓 알림을 놓쳤을 수 있다.
    ref.invalidate(receivedRequestsProvider);
    _later();
  }

  @override
  void dispose() {
    _blockers.removeListener(_later);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) => _later();

  /// 네비게이터가 움직이는 도중에 불리므로 한 박자 뒤에 띄운다.
  void _later() => scheduleMicrotask(_show);

  bool get _free {
    final life = WidgetsBinding.instance.lifecycleState;
    return mounted &&
        _open.count.value == 0 &&
        _open.chats.value.isEmpty &&
        !_writing &&
        (life == null || life == AppLifecycleState.resumed);
  }

  /// 글 칸에 커서가 있다 — 자판을 내려도 쓰던 글이 남아 있으니 그 화면을 떠날 때까지 기다린다.
  bool get _writing =>
      FocusManager.instance.primaryFocus?.context
          ?.findAncestorWidgetOfExactType<EditableText>() !=
      null;

  Future<void> _show() async {
    if (_busy || (_waitingChat ?? _waitingFriend) == null || !_free) return;
    _busy = true;
    try {
      if (_waitingChat case final id?) {
        _waitingChat = null;
        await _showChat(id);
      } else if (_waitingFriend case final id?) {
        _waitingFriend = null;
        await _showFriend(id);
      }
    } on ApiException catch (e) {
      debugPrint('받은 신청을 못 읽음: $e'); // 팝업은 건너뛴다 — N마크가 남아 있다
    } finally {
      _busy = false;
      if (mounted) _later(); // 기다리던 다른 신청
    }
  }

  Future<void> _showChat(String id) async {
    // 얼굴·지역은 목록에 있다. 기다리는 사이 이미 답했거나 취소된 신청은 여기서 걸러진다.
    // 갓 온 신청은 안 열어 본 것이라 앞쪽에 있다 — 한 번에 받을 수 있는 만큼(100)만 본다.
    final received = await ref
        .read(chatApiProvider)
        .receivedRequests(offset: 0, limit: 100);
    final request = received.items.where((r) => r.id == id).firstOrNull;
    if (request == null || !mounted) return;
    if (!_free) {
      _waitingChat ??= id;
      return;
    }
    if (await showIncomingChatRequest(context, request) == true && mounted) {
      await _accept(request);
    }
  }

  Future<void> _showFriend(String id) async {
    final received = await ref
        .read(friendApiProvider)
        .receivedRequests(offset: 0, limit: 100);
    final request = received.items.where((r) => r.id == id).firstOrNull;
    if (request == null || !mounted) return;
    // 한마디는 방금 생겼다 — 들고 있던 옛 정보를 쓰면 빈칸이 된다.
    ref.invalidate(postInfoProvider(request.requesterId));
    final info = await ref.read(postInfoProvider(request.requesterId).future);
    if (!mounted) return;
    if (!_free) {
      _waitingFriend ??= id;
      return;
    }
    await runIncomingFriendRequestFlow(
      context,
      userId: request.requesterId,
      friendshipId: id,
      info: info,
    );
  }

  Future<void> _accept(ChatRequest request) async {
    final (roomId, error) = await ref
        .read(chatActionsProvider)
        .acceptOpening(request.id);
    if (!mounted) return;
    if (error != null || roomId == null) {
      if (error == null) return;
      ConfirmDialog.notice(context, errorMessage(L10n.of(context), error));
      return;
    }
    unawaited(
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => ChatScreen(
            room: ChatRoomSummary(
              roomId: roomId,
              type: 'MATCH',
              partnerId: request.fromUserId,
              partnerGender: request.partnerGender,
              partnerNickname: request.partnerNickname,
              partnerAge: request.partnerAge,
              partnerCountry: request.partnerCountry,
              partnerPhotoUrl: request.partnerPhotoUrl,
              partnerOnline: request.partnerOnline,
              unreadCount: 0,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(socketPacketProvider, (_, next) {
      final packet = next.valueOrNull;
      switch (packet?.op) {
        case Op.chatReqIncoming:
          _waitingChat = packet!.data['requestId'] as String?;
        case Op.friendReqIncoming:
          // 지금 채팅 중인 상대가 보낸 것은 채팅창이 바로 띄운다(기획서 5-1).
          if (_open.chats.value.contains(packet!.data['fromUserId'])) return;
          _waitingFriend = packet.data['friendshipId'] as String?;
        default:
          return;
      }
      _show();
    });
    // 앱이 내려가 있다가 푸시를 눌러 돌아왔다. (build 중이 아니라 사건 뒤에 불린다)
    ref.listen(pushedChatRequestProvider, (_, id) => _takePushed(id));
    return widget.child;
  }
}

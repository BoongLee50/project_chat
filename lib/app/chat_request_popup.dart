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
import '../l10n/app_localizations.dart';
import '../shared/widgets/confirm_dialog.dart';
import 'open_popups.dart';
import 'push_notifications.dart';

/// 앱을 쓰는 중에 대화 신청이 오면 **[대화 요청 수락] 팝업**을 띄운다(기획서 261215 4-3).
///
/// *"수신자가 앱을 사용 중이면 팝업창 출력 (사용중 확인 조건 논의 필요)"* — 조건이 정해지기 전까지:
/// - **앱이 화면에 떠 있으면** 어느 화면에서든 띄운다(채팅창 포함). 내려가 있을 때 온 것은 돌아오면 띄운다.
/// - 다른 팝업·시트를 쓰는 중이면 **그것이 닫힌 뒤** 띄운다.
/// - 기다리는 동안 여러 개가 오면 **마지막 하나만** — 나머지는 [받은 신청]과 주메뉴 N마크가 알려 준다.
///
/// 푸시를 누르고 들어오면 **그 신청의 팝업**을 띄운다([pushedChatRequestProvider], /server 2026-12-18).
///
/// [대화 수락] = 수락하고 바로 채팅창 · [나가기]·바깥·뒤로 = 창만 닫는다(신청은 목록에 남는다).
class ChatRequestPopupHost extends ConsumerStatefulWidget {
  const ChatRequestPopupHost({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<ChatRequestPopupHost> createState() =>
      _ChatRequestPopupHostState();
}

class _ChatRequestPopupHostState extends ConsumerState<ChatRequestPopupHost>
    with WidgetsBindingObserver {
  late final _popups = ref.read(openPopupsProvider).count;

  /// 아직 못 보여 준 신청 id.
  String? _waiting;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _popups.addListener(_later);
    // 푸시를 눌러 앱이 켜졌으면 로그인이 끝나 여기까지 온 지금 띄운다(첫 화면이 그려진 뒤).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _takePushed(ref.read(pushedChatRequestProvider));
    });
  }

  void _takePushed(String? id) {
    if (id == null) return;
    ref.read(pushedChatRequestProvider.notifier).state = null;
    _waiting = id;
    // N마크도 지금 목록으로 — 앱이 자는 동안 소켓 알림을 놓쳤을 수 있다.
    ref.invalidate(receivedRequestsProvider);
    _later();
  }

  @override
  void dispose() {
    _popups.removeListener(_later);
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
        _popups.value == 0 &&
        (life == null || life == AppLifecycleState.resumed);
  }

  Future<void> _show() async {
    final id = _waiting;
    if (_busy || id == null || !_free) return;
    _busy = true;
    _waiting = null;
    try {
      // 얼굴·지역은 목록에 있다. 기다리는 사이 이미 답했거나 취소된 신청은 여기서 걸러진다.
      // 갓 온 신청은 안 열어 본 것이라 앞쪽에 있다 — 한 번에 받을 수 있는 만큼(100)만 본다.
      final received = await ref
          .read(chatApiProvider)
          .receivedRequests(offset: 0, limit: 100);
      final request = received.items.where((r) => r.id == id).firstOrNull;
      if (request == null || !mounted) return;
      if (!_free) {
        _waiting ??= id;
        return;
      }
      if (await showIncomingChatRequest(context, request) == true && mounted) {
        await _accept(request);
      }
    } on ApiException catch (e) {
      debugPrint('받은 대화 신청을 못 읽음: $e'); // 팝업은 건너뛴다 — N마크가 남아 있다
    } finally {
      _busy = false;
      if (mounted) _later();
    }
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
      if (packet?.op != Op.chatReqIncoming) return;
      _waiting = packet!.data['requestId'] as String?;
      _show();
    });
    // 앱이 내려가 있다가 푸시를 눌러 돌아왔다. (build 중이 아니라 사건 뒤에 불린다)
    ref.listen(pushedChatRequestProvider, (_, id) => _takePushed(id));
    return widget.child;
  }
}

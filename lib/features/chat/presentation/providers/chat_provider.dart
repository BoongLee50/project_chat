import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/api_exception.dart';
import '../../../../core/network/packet.dart';
import '../../../../core/providers.dart';
import '../../../../core/util/paged_list.dart';
import '../../data/models/chat_models.dart';

/// 대화 목록 — 순서와 N은 **서버가 정해서** 20개씩 준다(기획서 261228 6-1). 소켓 이벤트가 오면 자동 갱신된다.
class ChatRoomsController extends PagedListController<ChatRoomSummary> {
  /// 지금 채팅창을 보고 있는 방 — 서버가 읽음을 적기 전에 목록이 먼저 읽혀 와도 N을 켜지 않는다.
  String? _openRoomId;
  bool _disposed = false;

  @override
  Future<PagedList<ChatRoomSummary>> build() {
    _disposed = false;
    ref.onDispose(() => _disposed = true);
    // 방 상태 변화·새 메시지·미확인 수 변경 시 목록을 다시 읽는다.
    ref.listen(socketPacketProvider, (previous, next) {
      final op = next.valueOrNull?.op;
      if (op == Op.chatRecv ||
          op == Op.chatSentAck || // 내가 보낸 것도 시간을 바꾼다.
          op == Op.roomState ||
          op == Op.unreadCount ||
          op == Op.chatReqIncoming ||
          op == Op.friendState || // 친구 수락 → 상시 대화방 생성/삭제
          op == Op.authOk) {
        // AUTH_OK = 재연결 직후. 끊겨 있던 동안 놓친 변화를 여기서 따라잡는다.
        refresh();
      }
    });
    return load();
  }

  @override
  Future<PagedList<ChatRoomSummary>> fetch(int offset, int limit) async =>
      _readOpenRoom(
        await ref.read(chatApiProvider).rooms(offset: offset, limit: limit),
      );

  @override
  String idOf(ChatRoomSummary item) => item.roomId;

  PagedList<ChatRoomSummary> _readOpenRoom(PagedList<ChatRoomSummary> page) =>
      _openRoomId == null
      ? page
      : PagedList(
          items: [
            for (final r in page.items)
              r.roomId == _openRoomId ? r.asRead() : r,
          ],
          total: page.total,
          newIds: [
            for (final id in page.newIds)
              if (id != _openRoomId) id,
          ],
        );

  /// 채팅창이 열렸다. 목록에는 [showOpenRoomRead]가 반영한다.
  void enterRoom(String roomId) => _openRoomId = roomId;

  /// 채팅창이 닫혔다 — 이제부터 이 방에 오는 메시지는 안 읽은 것이다.
  ///
  /// 읽은 방은 "안 읽음" 자리에서 내려가야 하므로 순서를 다시 받는다.
  void leaveRoom(String roomId) {
    if (_openRoomId != roomId) return;
    _openRoomId = null;
    scheduleMicrotask(() {
      if (!_disposed) refresh();
    });
  }

  /// 보고 있는 방의 N을 목록에서 끈다.
  void showOpenRoomRead() {
    final page = state.valueOrNull;
    if (page == null || _openRoomId == null) return;
    state = AsyncValue.data(_readOpenRoom(page));
  }
}

final chatRoomsProvider =
    AsyncNotifierProvider<ChatRoomsController, PagedList<ChatRoomSummary>>(
      ChatRoomsController.new,
    );

/// 내가 받은 대화 신청(대기 중). 새 신청이 소켓으로 오면 자동 갱신된다.
///
/// 재연결 따라잡기는 주메뉴 N(`chat_request_mark.dart`)이 시킨다.
class ReceivedRequestsController extends PagedListController<ChatRequest> {
  @override
  Future<PagedList<ChatRequest>> build() {
    ref.listen(socketPacketProvider, (previous, next) {
      final op = next.valueOrNull?.op;
      if (op == Op.chatReqIncoming || op == Op.roomState) refresh();
    });
    return load();
  }

  @override
  Future<PagedList<ChatRequest>> fetch(int offset, int limit) => ref
      .read(chatApiProvider)
      .receivedRequests(offset: offset, limit: limit);

  @override
  String idOf(ChatRequest item) => item.id;
}

final receivedRequestsProvider =
    AsyncNotifierProvider<ReceivedRequestsController, PagedList<ChatRequest>>(
      ReceivedRequestsController.new,
    );

/// 채팅방 하나의 메시지 목록 — 히스토리(REST) + 실시간 수신(소켓)을 합친다.
///
/// 🚨 **채팅창을 닫으면 함께 사라져야 한다**(autoDispose). 살아 있으면 방에서 나온 뒤에 온 메시지까지
/// 읽음으로 보내 [대화 목록]에 N이 안 켜진다(2026-12-24 전체 확인에서 찾음).
class ChatMessagesController
    extends AutoDisposeFamilyAsyncNotifier<List<ChatMessage>, String> {
  @override
  Future<List<ChatMessage>> build(String roomId) async {
    final socket = ref.read(socketClientProvider);
    final rooms = ref.read(chatRoomsProvider.notifier)..enterRoom(roomId);
    ref.onDispose(() => rooms.leaveRoom(roomId));

    // 방 구독(서버가 읽음 처리도 함께 수행).
    socket.send(Op.roomSubscribe, {'roomId': roomId});

    final sub = ref.listen(socketPacketProvider, (previous, next) {
      final packet = next.valueOrNull;
      if (packet == null) return;
      if (packet.op == Op.chatRecv && packet.data['roomId'] == roomId) {
        _append(ChatMessage.fromJson(packet.data));
        // 화면을 보고 있으므로 즉시 읽음 처리.
        socket.send(Op.chatRead, {'roomId': roomId});
      } else if (packet.op == Op.authOk) {
        // 재연결됨 — 구독을 되살리고 끊긴 사이 온 메시지를 다시 읽어온다.
        socket.send(Op.roomSubscribe, {'roomId': roomId});
        ref.invalidateSelf();
      }
    });
    ref.onDispose(sub.close);

    final messages = await ref.read(chatApiProvider).messages(roomId);
    rooms.showOpenRoomRead();
    return messages;
  }

  void _append(ChatMessage message) {
    final current = state.valueOrNull ?? const <ChatMessage>[];
    if (current.any((m) => m.id == message.id)) return; // 중복 방지
    state = AsyncValue.data([...current, message]);
  }

  /// 메시지 전송 — 소켓으로 보내고, 서버의 CHAT_SENT_ACK를 받아 목록에 반영한다.
  /// 성공하면 null, 실패하면 화면이 문구로 바꿀 예외를 돌려준다.
  Future<ApiException?> send(String body, String myUserId) async {
    final text = body.trim();
    if (text.isEmpty) return null;
    return _keepUntil(
      () => _deliver(ChatMessageType.text, {'body': text}, myUserId),
    );
  }

  /// 음성 메시지 전송 — 파일을 먼저 올리고, 받은 key를 소켓으로 보낸다.
  ///
  /// 업로드(REST)와 전송(소켓)이 나뉘어 있어 중간에 실패하면 파일만 남을 수 있다.
  /// 고아 파일은 메시지가 없으니 화면에 안 나오고, 보관 배치가 정리 대상으로 본다.
  Future<ApiException?> sendVoice({
    required List<int> bytes,
    required int durationMs,
    required String myUserId,
  }) => _keepUntil(() async {
    final String audioKey;
    try {
      audioKey = await ref
          .read(chatApiProvider)
          .uploadVoice(roomId: arg, bytes: bytes);
    } on ApiException catch (e) {
      return e;
    }
    return _deliver(ChatMessageType.voice, {
      'audioKey': audioKey,
      'audioDurationMs': durationMs,
    }, myUserId);
  });

  /// 사진 메시지 전송(수정사항 12-24) — 순서는 [sendVoice]와 같다.
  /// 가로·세로를 함께 보내 받는 쪽이 사진을 받기 전에 자리를 잡게 한다.
  Future<ApiException?> sendImage({
    required List<int> bytes,
    required int width,
    required int height,
    required String myUserId,
  }) => _keepUntil(() async {
    final String imageKey;
    try {
      imageKey = await ref
          .read(chatApiProvider)
          .uploadImage(roomId: arg, bytes: bytes);
    } on ApiException catch (e) {
      return e;
    }
    return _deliver(ChatMessageType.image, {
      'imageKey': imageKey,
      'imageWidth': width,
      'imageHeight': height,
    }, myUserId);
  });

  /// 보내는 중에 채팅창을 닫아도 끝까지 보낸다 — 사진·음성은 올리는 데 시간이 걸린다.
  Future<T> _keepUntil<T>(Future<T> Function() work) async {
    final link = ref.keepAlive();
    try {
      return await work();
    } finally {
      link.close();
    }
  }

  /// 소켓으로 보내고, 서버가 확정한 id·시각으로 목록에 넣는다(낙관적 표시 대신 정확성 우선).
  Future<ApiException?> _deliver(
    ChatMessageType type,
    Map<String, dynamic> data,
    String myUserId,
  ) async {
    final socket = ref.read(socketClientProvider);
    final seq = socket.send(Op.chatSend, {
      'roomId': arg,
      'type': type.wire,
      ...data,
    });
    if (seq == null) {
      unawaited(socket.connect()); // 끊겨 있으면 즉시 재연결 시도
      return const ApiException(
        message: '연결이 끊겼어요. 잠시 후 다시 보내주세요.',
        code: ClientErrorCode.socketDisconnected,
      );
    }

    final Packet reply;
    try {
      reply = await socket.packets
          .firstWhere(
            (p) => p.seq == seq && (p.op == Op.chatSentAck || p.op == Op.error),
          )
          .timeout(
            Duration(seconds: type == ChatMessageType.text ? 5 : 10),
          );
    } on TimeoutException {
      return const ApiException(
        message: '메시지를 보내지 못했어요. 다시 시도해 주세요.',
        code: ClientErrorCode.socketSendTimeout,
      );
    }
    // 서버가 거절했으면(닫힌 방 · 음성 횟수 소진 …) 기다리지 말고 그 이유를 말한다.
    if (reply.op == Op.error) {
      return ApiException(
        message: reply.data['message'] as String? ?? '',
        code: reply.data['code'] as String?,
      );
    }
    _append(
      ChatMessage.fromJson({
        ...reply.data,
        'senderId': myUserId,
        'body': data['body'],
      }),
    );
    return null;
  }
}

final chatMessagesProvider =
    AsyncNotifierProvider.autoDispose.family<
      ChatMessagesController,
      List<ChatMessage>,
      String
    >(ChatMessagesController.new);

/// 대화 신청 보내기 / 수락 / 거절 / 나가기 — 성공하면 null, 실패하면 메시지.
class ChatActions {
  const ChatActions(this._ref);

  final Ref _ref;

  Future<ApiException?> requestChat(String targetUserId, String message) async {
    try {
      await _ref
          .read(chatApiProvider)
          .createRequest(targetUserId: targetUserId, message: message);
      // 무료 횟수가 하나 줄었다 — 다음에 팝업을 열 때 옛 숫자를 보여 주면 안 된다.
      _ref.invalidate(chatRequestQuotaProvider);
      return null;
    } on ApiException catch (e) {
      return e;
    }
  }

  Future<ApiException?> accept(String requestId) async {
    try {
      await _ref.read(chatApiProvider).accept(requestId);
      _ref.invalidate(receivedRequestsProvider);
      await _ref.read(chatRoomsProvider.notifier).refresh();
      return null;
    } on ApiException catch (e) {
      return e;
    }
  }

  /// 수락하고 **새 방의 id**까지 돌려준다.
  ///
  /// 받은 신청 팝업의 `[대화하기]`는 수락에서 끝나지 않고 *"상대방과의 신규 채팅창 호출"*
  /// 까지 한다(기획서 260919 6-2). 목록이 새로 읽히기를 기다렸다가 방을 찾는 대신
  /// 서버가 방금 만든 id를 그대로 쓴다.
  Future<(String?, ApiException?)> acceptOpening(String requestId) async {
    try {
      final roomId = await _ref.read(chatApiProvider).accept(requestId);
      _ref.invalidate(receivedRequestsProvider);
      await _ref.read(chatRoomsProvider.notifier).refresh();
      return (roomId, null);
    } on ApiException catch (e) {
      return (null, e);
    }
  }

  Future<ApiException?> reject(String requestId) async {
    try {
      await _ref.read(chatApiProvider).reject(requestId);
      _ref.invalidate(receivedRequestsProvider);
      return null;
    } on ApiException catch (e) {
      return e;
    }
  }

  Future<ApiException?> leave(String roomId) async {
    try {
      await _ref.read(chatApiProvider).leave(roomId);
      await _ref.read(chatRoomsProvider.notifier).refresh();
      return null;
    } on ApiException catch (e) {
      return e;
    }
  }
}

final chatActionsProvider = Provider<ChatActions>(ChatActions.new);

/// 대화 신청 안내(남은 무료 횟수·루나·글자 수).
///
/// 신청을 보내면 남은 횟수가 줄어드므로 `ChatActions.requestChat`이 무효화한다.
final chatRequestQuotaProvider = FutureProvider<ChatRequestQuota>(
  (ref) => ref.read(chatApiProvider).requestQuota(),
);

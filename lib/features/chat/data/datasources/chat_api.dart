import '../../../../core/network/dio_client.dart';
import '../../../../core/util/jpeg.dart';
import '../../../../core/util/paged_list.dart';
import '../models/chat_models.dart';

/// 대화 신청·대화방 REST 호출. (docs/01 §1.5~1.6)
class ChatApi {
  const ChatApi(this._client);

  final DioClient _client;

  /// 대화 신청 — 하루 무료 3회(프라임 무제한), 다 쓰면 거절(서버 판정). 한마디는 비워도 된다.
  Future<void> createRequest({
    required String targetUserId,
    required String message,
  }) => _client.post(
    '/chat-requests',
    body: {'targetUserId': targetUserId, 'message': message},
  );

  /// 신청 팝업이 열리기 전 안내(남은 무료 횟수·글자 수).
  Future<ChatRequestQuota> requestQuota() async {
    final data = await _client.get('/chat-requests/quota');
    return ChatRequestQuota.fromJson(Map<String, dynamic>.from(data as Map));
  }

  Future<PagedList<ChatRoomSummary>> rooms({
    required int offset,
    required int limit,
  }) => _page('/chat/rooms', offset, limit, ChatRoomSummary.fromJson);

  Future<PagedList<ChatRequest>> receivedRequests({
    required int offset,
    required int limit,
  }) => _page('/chat/rooms/received', offset, limit, ChatRequest.fromJson);

  Future<PagedList<T>> _page<T>(
    String path,
    int offset,
    int limit,
    T Function(Map<String, dynamic>) item,
  ) async {
    final data = await _client.get(
      path,
      query: {'offset': offset, 'limit': limit},
    );
    return PagedList.fromJson(Map<String, dynamic>.from(data as Map), item);
  }

  /// 메시지 히스토리(오래된 → 최신 순으로 내려옴).
  Future<List<ChatMessage>> messages(String roomId, {String? cursor}) async {
    final data = await _client.get(
      '/chat/rooms/$roomId/messages',
      query: {'cursor': ?cursor},
    );
    final map = Map<String, dynamic>.from(data as Map);
    return (map['items'] as List? ?? const [])
        .map((e) => ChatMessage.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<String> accept(String requestId) async {
    final data = await _client.post('/chat/requests/$requestId:accept');
    return (data as Map)['roomId'] as String;
  }

  Future<void> reject(String requestId) =>
      _client.post('/chat/requests/$requestId:reject');

  Future<void> leave(String roomId) => _client.post('/chat/rooms/$roomId:leave');

  /// 친구와의 대화방을 확보한다 — 살아 있으면 그대로, 없으면 서버가 새로 만든다.
  ///
  /// 방은 30일간 대화가 없으면 닫히므로 목록의 `roomId`가 비어 있을 수 있다.
  /// 그때 [대화하기]가 이걸 불러 방을 되살린다.
  Future<String> ensureFriendRoom(String targetUserId) async {
    final data = await _client.post('/chat/rooms:with/$targetUserId');
    return (data as Map)['roomId'] as String;
  }

  /// 음성 파일 업로드 → 스토리지 key 반환.
  ///
  /// 여기서는 파일만 올린다. 메시지는 이 key를 소켓으로 보내야 만들어진다 —
  /// 올려 두고 보내지 않으면 파일만 남고 대화에는 안 나타난다.
  Future<String> uploadVoice({
    required String roomId,
    required List<int> bytes,
    String contentType = 'audio/mp4',
  }) => _upload('/chat/rooms/$roomId/voice:upload-url', bytes, contentType);

  /// 사진 업로드 → 스토리지 key 반환. 쓰는 법은 [uploadVoice]와 같다.
  Future<String> uploadImage({
    required String roomId,
    required List<int> bytes,
  }) => _upload('/chat/rooms/$roomId/image:upload-url', bytes, jpegContentType);

  Future<String> _upload(
    String path,
    List<int> bytes,
    String contentType,
  ) async {
    final issued = await _client.post(
      path,
      query: {'contentType': contentType},
    );
    final map = Map<String, dynamic>.from(issued as Map);

    await _client.putBytes(
      map['uploadUrl'] as String,
      bytes: bytes,
      contentType: contentType,
    );
    return map['storageKey'] as String;
  }
}

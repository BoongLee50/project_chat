import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/auth/data/datasources/auth_api.dart';
import '../features/chat/data/datasources/chat_api.dart';
import '../features/friend/data/datasources/friend_api.dart';
import '../features/moderation/data/datasources/moderation_api.dart';
import '../features/store/data/datasources/store_api.dart';
import '../features/daily/data/datasources/daily_api.dart';
import '../features/garden/data/datasources/garden_api.dart';
import '../features/post/data/datasources/post_api.dart';
import '../features/postinfo/data/datasources/post_info_api.dart';
import '../features/profile/data/datasources/profile_api.dart';
import 'network/dio_client.dart';
import 'network/packet.dart';
import 'network/session_events.dart';
import 'network/socket_client.dart';
import 'storage/token_storage.dart';

/// 앱 전역 인프라 프로바이더(저장소·네트워크·API).

final tokenStorageProvider = Provider<TokenStorage>((ref) => TokenStorage());

/// 다른 기기 로그인 등 세션 사건 — 네트워크 층이 알리고 `SessionController`가 듣는다.
final sessionEventsProvider = Provider<SessionEvents>((ref) {
  final events = SessionEvents();
  ref.onDispose(events.dispose);
  return events;
});

final dioClientProvider = Provider<DioClient>(
  (ref) => DioClient(
    tokenStorage: ref.watch(tokenStorageProvider),
    sessionEvents: ref.watch(sessionEventsProvider),
  ),
);

final authApiProvider = Provider<AuthApi>(
  (ref) => AuthApi(ref.watch(dioClientProvider)),
);

final profileApiProvider = Provider<ProfileApi>(
  (ref) => ProfileApi(ref.watch(dioClientProvider)),
);

final postApiProvider = Provider<PostApi>(
  (ref) => PostApi(ref.watch(dioClientProvider)),
);

final dailyApiProvider = Provider<DailyApi>(
  (ref) => DailyApi(ref.watch(dioClientProvider)),
);

final gardenApiProvider = Provider<GardenApi>(
  (ref) => GardenApi(ref.watch(dioClientProvider)),
);

final chatApiProvider = Provider<ChatApi>(
  (ref) => ChatApi(ref.watch(dioClientProvider)),
);

final friendApiProvider = Provider<FriendApi>(
  (ref) => FriendApi(ref.watch(dioClientProvider)),
);

final postInfoApiProvider = Provider<PostInfoApi>(
  (ref) => PostInfoApi(ref.watch(dioClientProvider)),
);

final storeApiProvider = Provider<StoreApi>(
  (ref) => StoreApi(ref.watch(dioClientProvider)),
);

final moderationApiProvider = Provider<ModerationApi>(
  (ref) => ModerationApi(ref.watch(dioClientProvider)),
);

/// 실시간 소켓. 로그인 후 연결하고 로그아웃 시 끊는다(session_provider).
final socketClientProvider = Provider<SocketClient>((ref) {
  final client = SocketClient(
    tokenStorage: ref.watch(tokenStorageProvider),
    refreshToken: () => ref.read(dioClientProvider).refreshTokens(),
    sessionEvents: ref.watch(sessionEventsProvider),
  );
  ref.onDispose(client.dispose);
  return client;
});

/// 소켓 수신 패킷 스트림 — 화면/프로바이더가 구독해 실시간 갱신에 사용.
final socketPacketProvider = StreamProvider<Packet>(
  (ref) => ref.watch(socketClientProvider).packets,
);

/// 인증이 걸린 이미지 URL(`GET /files?key=`)을 로드할 때 쓸 헤더.
/// `Image.network`는 dio 인터셉터를 타지 않으므로 헤더를 직접 넘겨야 한다.
final authHeadersProvider = FutureProvider<Map<String, String>>((ref) async {
  final token = await ref.watch(tokenStorageProvider).readAccessToken();
  return token == null ? const {} : {'Authorization': 'Bearer $token'};
});

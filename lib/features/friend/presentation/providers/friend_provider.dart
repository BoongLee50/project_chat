import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/api_exception.dart';
import '../../../../core/network/packet.dart';
import '../../../../core/providers.dart';
import '../../../../core/util/freshness.dart';
import '../../../chat/presentation/providers/chat_provider.dart';
import '../../data/models/friend_models.dart';

/// 친구 목록 필터(성별·나이대·국가). 화면 상단 칩과 연결된다.
final friendFilterProvider = StateProvider<FriendFilter>(
  (ref) => const FriendFilter(),
);

/// 20개씩 읽는 목록의 공통 몫(기획서 261228 — "서버에서 20개씩 끊어서").
///
/// 다시 읽을 때는 **이미 읽어 온 만큼** 처음부터 읽는다 — 20개로 되돌리면 아래쪽을 보던 사람의
/// 목록이 갑자기 짧아진다.
abstract class PagedFriendsController<T> extends AsyncNotifier<FriendPage<T>>
    implements RefreshableIfStale {
  static const int pageSize = 20;

  /// 서버가 한 번에 주는 최대(`FriendListRules.MAX_LIMIT`).
  static const int _maxLimit = 100;

  final _freshness = Freshness();
  int _loaded = pageSize;
  bool _loadingMore = false;

  /// 다시 읽을 때마다 오른다 — 그 사이 늦게 온 옛 응답이 새 목록을 덮지 않게.
  int _generation = 0;

  Future<FriendPage<T>> fetch(int offset, int limit);
  String idOf(T item);

  Future<FriendPage<T>> _fromStart() async {
    final page = await fetch(0, _loaded.clamp(pageSize, _maxLimit));
    _freshness.markLoaded();
    return page;
  }

  Future<FriendPage<T>> load() {
    _generation++;
    return _fromStart();
  }

  Future<void> refresh() async {
    final mine = ++_generation;
    final next = await AsyncValue.guard(_fromStart);
    if (mine != _generation) return;
    // 잠깐 끊겨 못 읽었다고 보던 목록을 지우지 않는다.
    if (next.hasError && state.hasValue) return;
    state = next;
  }

  @override
  Future<void> refreshIfStale() async {
    if (_freshness.isStale) await refresh();
  }

  /// 목록 끝이 가까워지면 다음 20개를 잇는다.
  Future<void> loadMore() async {
    final now = state.valueOrNull;
    if (now == null || !now.hasMore || _loadingMore) return;
    _loadingMore = true;
    final mine = _generation;
    try {
      final next = await fetch(now.items.length, pageSize);
      if (mine != _generation) return;
      // 끊어 읽는 사이 순서가 바뀌면 같은 사람이 또 올 수 있다.
      final have = {for (final item in now.items) idOf(item)};
      final items = [
        ...now.items,
        for (final item in next.items)
          if (!have.contains(idOf(item))) item,
      ];
      _loaded = items.length;
      state = AsyncData(
        FriendPage(
          items: items,
          // 새로 온 것이 없는데 "더 있다"면 끝에서 같은 요청을 되풀이한다 — 다음 새로 읽기에서 맞는다.
          total: items.length == now.items.length ? items.length : next.total,
          newIds: next.newIds,
        ),
      );
    } on ApiException {
      // 다음에 끝까지 내리면 다시 부른다.
    } finally {
      _loadingMore = false;
    }
  }
}

/// 친구 목록(ACCEPTED). 필터 변경·친구 관계 변화·재연결 시 다시 읽는다.
///
/// 친구가 포스트를 바꾼 것은 소켓이 알려 주지 않는다 — 탭에 들어올 때 낡았으면 읽는다([refreshIfStale]).
class FriendsController extends PagedFriendsController<Friend> {
  @override
  Future<FriendPage<Friend>> build() {
    ref.watch(friendFilterProvider);
    ref.listen(socketPacketProvider, (previous, next) {
      final op = next.valueOrNull?.op;
      // FRIEND_STATE = 수락/거절/삭제, AUTH_OK = 재연결 직후 따라잡기.
      // PRESENCE_UPDATE는 접속 표시가 목록에 있어 함께 갱신한다.
      if (op == Op.friendState ||
          op == Op.friendReqIncoming ||
          op == Op.presenceUpdate ||
          op == Op.authOk) {
        refresh();
      }
    });
    return load();
  }

  @override
  Future<FriendPage<Friend>> fetch(int offset, int limit) => ref
      .read(friendApiProvider)
      .friends(
        filter: ref.read(friendFilterProvider),
        offset: offset,
        limit: limit,
      );

  @override
  String idOf(Friend item) => item.friendshipId;
}

final friendsProvider =
    AsyncNotifierProvider<FriendsController, FriendPage<Friend>>(
      FriendsController.new,
    );

/// 내가 받은 친구 요청(PENDING).
class FriendRequestsController extends PagedFriendsController<FriendRequest> {
  @override
  Future<FriendPage<FriendRequest>> build() {
    ref.listen(socketPacketProvider, (previous, next) {
      final op = next.valueOrNull?.op;
      if (op == Op.friendReqIncoming ||
          op == Op.friendState ||
          op == Op.authOk) {
        refresh();
      }
    });
    return load();
  }

  @override
  Future<FriendPage<FriendRequest>> fetch(int offset, int limit) => ref
      .read(friendApiProvider)
      .receivedRequests(offset: offset, limit: limit);

  @override
  String idOf(FriendRequest item) => item.id;
}

final friendRequestsProvider =
    AsyncNotifierProvider<FriendRequestsController, FriendPage<FriendRequest>>(
      FriendRequestsController.new,
    );

/// 친구 요청/수락/거절/취소/삭제 — 성공하면 null, 실패하면 사용자에게 보여줄 메시지.
class FriendActions {
  const FriendActions(this._ref);

  final Ref _ref;

  Future<ApiException?> request(String targetUserId, {String? message}) => _run(
    () => _ref.read(friendApiProvider).request(targetUserId, message: message),
    sent: true,
  );

  Future<ApiException?> accept(String friendshipId) async {
    try {
      await _ref.read(friendApiProvider).accept(friendshipId);
      _ref.invalidate(friendRequestsProvider);
      await _ref.read(friendsProvider.notifier).refresh();
      // 상시 대화방이 생겼으니 대화방 목록도 최신화.
      await _ref.read(chatRoomsProvider.notifier).refresh();
      return null;
    } on ApiException catch (e) {
      return e;
    }
  }

  Future<ApiException?> reject(String friendshipId) => _run(
    () => _ref.read(friendApiProvider).reject(friendshipId),
    received: true,
  );

  Future<ApiException?> cancel(String friendshipId) =>
      _run(() => _ref.read(friendApiProvider).cancel(friendshipId), sent: true);

  Future<ApiException?> remove(String friendshipId) async {
    try {
      await _ref.read(friendApiProvider).remove(friendshipId);
      await _ref.read(friendsProvider.notifier).refresh();
      // 상시 대화방이 닫혔으니 대화방 목록도 최신화.
      await _ref.read(chatRoomsProvider.notifier).refresh();
      return null;
    } on ApiException catch (e) {
      return e;
    }
  }

  /// 이 친구의 소식을 봤다 — N을 끈다. 못 알렸으면 N이 남을 뿐이라 조용히 넘긴다.
  Future<void> markSeen(String friendshipId) async {
    try {
      await _ref.read(friendApiProvider).markSeen(friendshipId);
      await _ref.read(friendsProvider.notifier).refresh();
    } on ApiException {
      // 다음에 열 때 다시 알린다.
    }
  }

  /// 목록 상단 고정/해제 — 성공하면 목록을 다시 읽는다(순서가 바뀐다).
  Future<ApiException?> setPinned(String friendshipId, {required bool pinned}) async {
    try {
      await _ref
          .read(friendApiProvider)
          .setPinned(friendshipId, pinned: pinned);
      await _ref.read(friendsProvider.notifier).refresh();
      return null;
    } on ApiException catch (e) {
      return e;
    }
  }

  Future<ApiException?> _run(
    Future<void> Function() action, {
    bool sent = false,
    bool received = false,
  }) async {
    try {
      await action();
      if (received) _ref.invalidate(friendRequestsProvider);
      return null;
    } on ApiException catch (e) {
      return e;
    }
  }
}

final friendActionsProvider = Provider<FriendActions>(FriendActions.new);

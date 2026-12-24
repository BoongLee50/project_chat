import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/friend/data/models/friend_models.dart';
import '../features/friend/presentation/providers/friend_provider.dart';
import 'chat_request_mark.dart' show SeenRequestStore;
import 'main_shell.dart';

/// 하단 주메뉴 [친구]의 **N마크** — 안 읽은 친구 신청이 있는가([대화방]의 N과 같은 방식).
///
/// 기획 답 2026-12-24: *"N마크로하고 친구창에 들어가면 주메뉴의 N마크는 사라진다."*
///
/// - 켜짐: 받은 친구 신청 가운데 **열어 본 적도 없고**(`viewed`) **친구 화면에서 본 적도 없는 것**이 있으면.
///   앱이 꺼져 있을 때 온 신청도 다음에 켜면 목록에 있으므로 똑같이 켜진다.
/// - 꺼짐: [친구] 탭에 들어가면. 그 탭을 보고 있을 때 온 신청은 바로 본 것으로 친다.
///
/// 재연결 따라잡기는 [friendRequestsProvider]가 스스로 한다.
final friendRequestMarkProvider = Provider<bool>((ref) {
  final seen = ref.watch(_seenFriendRequestsProvider);
  if (seen == null) return false; // 저장된 값을 아직 못 읽었다 — 잠깐 켜졌다 꺼지지 않게
  final requests =
      ref.watch(friendRequestsProvider).valueOrNull ?? const <FriendRequest>[];
  return requests.any((r) => !r.viewed && !seen.contains(r.id));
});

/// 본 친구 신청 id를 기기에 적어 두는 곳. 시험에서 갈아끼운다.
final seenFriendRequestStoreProvider = Provider<SeenRequestStore>(
  (ref) => const SeenRequestStore('seen_friend_requests'),
);

final _seenFriendRequestsProvider =
    NotifierProvider<_SeenFriendRequests, Set<String>?>(
      _SeenFriendRequests.new,
    );

/// 친구 화면에서 본 신청 id. 아직 못 읽었으면 `null`.
class _SeenFriendRequests extends Notifier<Set<String>?> {
  /// 신청은 14일이면 지워진다 — 최근 것만 남기면 충분하다.
  static const _keep = 200;

  @override
  Set<String>? build() {
    ref.listen(selectedTabProvider, (_, _) => _markIfInFriends());
    ref.listen(friendRequestsProvider, (_, _) => _markIfInFriends());
    _load();
    return null;
  }

  Future<void> _load() async {
    Set<String> saved;
    try {
      saved = await ref.read(seenFriendRequestStoreProvider).read();
    } catch (e) {
      debugPrint('본 친구 신청 목록을 못 읽음: $e');
      saved = {};
    }
    state = saved;
    _markIfInFriends();
  }

  void _markIfInFriends() {
    final seen = state;
    if (seen == null || ref.read(selectedTabProvider) != MainTab.friend) return;
    final requests =
        ref.read(friendRequestsProvider).valueOrNull ?? const <FriendRequest>[];
    final ids = {for (final r in requests) r.id};
    if (seen.containsAll(ids)) return;
    final all = {...seen.difference(ids), ...ids};
    final next = all.skip(all.length > _keep ? all.length - _keep : 0).toSet();
    state = next;
    ref.read(seenFriendRequestStoreProvider).write(next).catchError((Object e) {
      debugPrint('본 친구 신청 목록을 못 적음: $e');
    });
  }
}

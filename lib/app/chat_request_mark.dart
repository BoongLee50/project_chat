import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../core/network/packet.dart';
import '../core/providers.dart';
import '../features/chat/presentation/providers/chat_provider.dart';
import 'main_shell.dart';

/// 하단 주메뉴 [대화방]의 **N마크** — 아직 대화방에서 못 본 대화 신청이 있는가.
///
/// 기획서 261215 4-3: *"대화 요청을 받은 상대방은 주메뉴창의 [대화방]에 N마크 출력.
/// 이후 대화방 메뉴 호출 시 삭제."*
///
/// - 켜짐: 받은 신청(대기 중) 가운데 **열어 본 적도 없고**(`viewed`) **대화방에 들어와서 본 적도 없는 것**이 있으면.
///   앱이 꺼져 있을 때 온 신청도 다음에 켜면 목록에 있으므로 똑같이 켜진다.
/// - 꺼짐: 대화방 탭에 들어가면. 대화방을 보고 있을 때 온 신청은 바로 본 것으로 친다.
///
/// ⚠️ 셀에 붙는 N(`ChatRequest.viewed`)과 다르다 — 그건 **그 신청을 열어 봐야** 꺼진다.
final chatRequestMarkProvider = Provider<bool>((ref) {
  final seen = ref.watch(_seenRequestsProvider);
  if (seen == null) return false; // 저장된 값을 아직 못 읽었다 — 잠깐 켜졌다 꺼지지 않게
  // 목록은 20개씩 읽지만 `newIds`에는 안 열어 본 신청이 전부 들어 있다.
  final unviewed = ref.watch(receivedRequestsProvider).valueOrNull?.newIds;
  return (unviewed ?? const []).any((id) => !seen.contains(id));
});

/// 본 신청 id를 어디에 두는가. 시험에서 갈아끼운다.
final seenRequestStoreProvider =
    Provider<SeenRequestStore>((ref) => const SeenRequestStore());

/// 앱을 껐다 켜도 이미 본 신청으로 N이 다시 켜지지 않게 기기에 적어 둔다.
class SeenRequestStore {
  const SeenRequestStore([this._key = 'seen_chat_requests']);

  final String _key;
  static const _storage = FlutterSecureStorage();

  Future<Set<String>> read() async {
    final raw = await _storage.read(key: _key);
    return raw == null || raw.isEmpty ? {} : raw.split(',').toSet();
  }

  Future<void> write(Set<String> ids) =>
      _storage.write(key: _key, value: ids.join(','));
}

final _seenRequestsProvider =
    NotifierProvider<_SeenRequests, Set<String>?>(_SeenRequests.new);

/// 대화방에서 본 신청 id. 아직 못 읽었으면 `null`.
class _SeenRequests extends Notifier<Set<String>?> {
  /// 신청은 14일이면 만료된다 — 최근 것만 남기면 충분하다.
  static const _keep = 200;

  @override
  Set<String>? build() {
    ref.listen(selectedTabProvider, (_, _) => _markIfInChat());
    ref.listen(receivedRequestsProvider, (_, _) => _markIfInChat());
    // 재연결 직후 — 끊겨 있던 동안 온 신청을 따라잡는다.
    ref.listen(socketPacketProvider, (_, next) {
      if (next.valueOrNull?.op == Op.authOk) {
        ref.invalidate(receivedRequestsProvider);
      }
    });
    _load();
    return null;
  }

  Future<void> _load() async {
    Set<String> saved;
    try {
      saved = await ref.read(seenRequestStoreProvider).read();
    } catch (e) {
      debugPrint('본 신청 목록을 못 읽음: $e');
      saved = {};
    }
    state = saved;
    _markIfInChat();
  }

  void _markIfInChat() {
    final seen = state;
    if (seen == null || ref.read(selectedTabProvider) != MainTab.chat) return;
    final ids =
        ref.read(receivedRequestsProvider).valueOrNull?.newIds ?? const [];
    if (ids.every(seen.contains)) return;
    final all = {...seen.difference(ids.toSet()), ...ids};
    final next = all.skip(all.length > _keep ? all.length - _keep : 0).toSet();
    state = next;
    ref.read(seenRequestStoreProvider).write(next).catchError((Object e) {
      debugPrint('본 신청 목록을 못 적음: $e');
    });
  }
}

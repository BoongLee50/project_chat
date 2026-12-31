import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../error/api_exception.dart';
import 'freshness.dart';

/// 서버가 20개씩 끊어 주는 목록에서 **지금까지 읽어 온 앞부분**(기획서 261228 6장 · 7장).
class PagedList<T> {
  const PagedList({
    required this.items,
    required this.total,
    required this.newIds,
  });

  const PagedList.empty() : this(items: const [], total: 0, newIds: const []);

  final List<T> items;

  /// 서버에 있는 전체 수.
  final int total;

  /// 전체 가운데 N이 붙은 것의 id — **아직 안 읽어 온 것도 들어 있다**. 탭 숫자는 이 개수다.
  final List<String> newIds;

  bool get hasMore => items.length < total;

  /// 다음 토막을 잇는다.
  PagedList<T> followedBy(PagedList<T> next, String Function(T) idOf) {
    // 끊어 읽는 사이 순서가 바뀌면 같은 것이 또 올 수 있다.
    final have = {for (final item in items) idOf(item)};
    final fresh = [
      for (final item in next.items)
        if (!have.contains(idOf(item))) item,
    ];
    return PagedList(
      items: [...items, ...fresh],
      // 새로 온 것이 없는데 "더 있다"면 끝에서 같은 요청을 되풀이한다 — 다음 새로 읽기에서 맞는다.
      total: fresh.isEmpty ? items.length : next.total,
      newIds: next.newIds,
    );
  }

  factory PagedList.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic>) item,
  ) => PagedList(
    items: [
      for (final e in json['items'] as List? ?? const [])
        item(Map<String, dynamic>.from(e as Map)),
    ],
    total: json['total'] as int? ?? 0,
    newIds: [...(json['newIds'] as List? ?? const []).cast<String>()],
  );
}

/// 20개씩 읽는 목록의 공통 몫 — 대화 목록 · 받은 신청 · 친구 목록 · 받은 친구 신청.
///
/// 다시 읽을 때는 **이미 읽어 온 만큼** 처음부터 읽는다 — 20개로 되돌리면 아래쪽을 보던 사람의
/// 목록이 갑자기 짧아진다.
abstract class PagedListController<T> extends AsyncNotifier<PagedList<T>>
    implements RefreshableIfStale {
  static const int pageSize = 20;

  /// 서버가 한 번에 주는 최대(`FriendListRules`·`ChatListRules`의 `MAX_LIMIT`). 더 읽어 왔으면 나눠 읽는다.
  static const int _maxLimit = 100;

  final _freshness = Freshness();
  int _loaded = pageSize;
  bool _loadingMore = false;
  Future<void>? _refreshing;

  /// 다시 읽을 때마다 오른다 — 그 사이 늦게 온 옛 응답이 새 목록을 덮지 않게.
  int _generation = 0;

  Future<PagedList<T>> fetch(int offset, int limit);
  String idOf(T item);

  Future<PagedList<T>> _fromStart() async {
    final want = _loaded;
    var page = await fetch(0, math.min(want, _maxLimit));
    while (page.items.length < want && page.hasMore) {
      final have = page.items.length;
      page = page.followedBy(
        await fetch(have, math.min(want - have, _maxLimit)),
        idOf,
      );
    }
    _freshness.markLoaded();
    return page;
  }

  /// `build()`에서 처음 읽기.
  Future<PagedList<T>> load() {
    _generation++;
    return _fromStart();
  }

  Future<void> refresh() => _refreshing = _refresh();

  Future<void> _refresh() async {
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
    if (_loadingMore || !(state.valueOrNull?.hasMore ?? false)) return;
    _loadingMore = true;
    try {
      // 새로 읽는 중이면 끝난 뒤에 잇는다 — 겹치면 한쪽이 다른 쪽의 순서나 길이를 되돌린다.
      Future<void>? waited;
      while (waited != _refreshing) {
        waited = _refreshing;
        await waited;
      }
      final now = state.valueOrNull;
      if (now == null || !now.hasMore || state.isLoading) return;
      final mine = _generation;
      // 먼저 늘려 둔다 — 잇는 도중에 새로 읽기가 시작되면 그쪽이 여기까지 읽는다.
      _loaded = now.items.length + pageSize;
      final next = await fetch(now.items.length, pageSize);
      if (mine != _generation) return;
      state = AsyncData((state.valueOrNull ?? now).followedBy(next, idOf));
    } on ApiException {
      // 다음에 끝까지 내리면 다시 부른다.
    } finally {
      _loadingMore = false;
    }
  }
}

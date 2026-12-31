import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/api_exception.dart';
import '../../../../core/providers.dart';
import '../../../../core/util/freshness.dart';
import '../../data/models/feed_item.dart';

/// 현재 적용된 피드 필터(성별/연령대/국가). 바뀌면 피드를 다시 읽는다.
class FeedFilterController extends Notifier<FeedFilter> {
  @override
  FeedFilter build() => const FeedFilter();

  // 드롭다운은 **고른 값을 그대로 적용**한다(토글이 아니다).
  // 셋 다 항상 하나가 선택된 상태이고, null이 "전체"라는 선택이다.
  //
  // 전에는 토글이라 같은 값을 다시 고르면 해제됐고, 이미 "전체"인데 "전체"를 다시
  // 고르면 gender=''·ageDecade=-1 같은 **없는 값**이 됐다. 목록에서 고르는 UI에
  // 토글은 맞지 않는다 — 고른 게 그대로 켜져야 한다.

  void selectGender(String? value) => state = value == null
      ? state.copyWith(clearGender: true)
      : state.copyWith(gender: value);

  void selectAge(int? decade) => state = decade == null
      ? state.copyWith(clearAge: true)
      : state.copyWith(ageDecade: decade);

  void selectCountry(String? value) => state = value == null
      ? state.copyWith(clearCountry: true)
      : state.copyWith(country: value);
}

final feedFilterProvider = NotifierProvider<FeedFilterController, FeedFilter>(
  FeedFilterController.new,
);

/// 피드 목록. 필터가 바뀌면 자동으로 다시 조회된다.
class FeedController extends AsyncNotifier<List<FeedItem>>
    implements RefreshableIfStale {
  String? _nextCursor;

  /// 이만큼 이하로 남으면 다음 쪽을 받는다 — 첫 사진을 미리 받을 세 명이 늘 있게.
  /// 📌 서버는 쪽을 보낼 때 그 10명을 "노출"로 센다. 너무 이르면 못 본 사람까지 세므로 더 키우지 말 것.
  static const _nextPageAt = 4;

  /// 다음 쪽이 없으면(끝) 이만큼 이하로 남았을 때 **처음부터 다시** 받는다(기획 4-1 "다시 반복하여 출력").
  /// 다시 받은 쪽에는 아직 화면에 있는 사람도 들어 있어 그만큼 노출이 헛되이 세어진다 —
  /// 사람이 서넛뿐일 때 크게 부풀지 않게 한 명 남았을 때만.
  static const _restartAt = 1;

  /// 다음 쪽을 받는 중 — 같은 쪽을 두 번 받지 않게.
  bool _loading = false;

  /// 아직 서버에 닿지 않은 스킵. 처음부터 다시 받기 전에 기다린다.
  Future<void> _skipping = Future.value();
  String? _lastSkipped;

  /// 읽는 도중 신고·차단한 사람 — 그 전에 만들어진 응답에 실려 되살아나지 않게 거른다.
  final _removed = <String>{};

  /// 처음부터 읽을 때마다 하나씩 는다.
  int _round = 0;

  /// 피드는 서버가 알려줄 방법이 없어(소켓 이벤트가 없다) 시간으로 끊는다.
  /// 스킵했던 사람이 사진·프로필을 갱신하면 다시 뜨는데, 그걸 보려면 다시 읽어야 한다.
  final _freshness = Freshness();

  @override
  Future<List<FeedItem>> build() async {
    final filter = ref.watch(feedFilterProvider);
    _round++;
    _nextCursor = null; // 옛 순서의 다음 쪽을 새 목록에 붙이지 않게.
    _loading = false;
    _removed.clear();

    final page = await ref
        .read(gardenApiProvider)
        .feed(
          gender: filter.gender,
          ageDecade: filter.ageDecade,
          country: filter.country,
        );
    _nextCursor = page.nextCursor;
    _freshness.markLoaded();
    return [
      for (final e in page.items)
        if (!_removed.contains(e.userId)) e,
    ];
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => build());
  }

  /// 탭에 다시 들어오거나 앱이 복귀했을 때 호출된다.
  /// 방금 읽었으면 아무것도 하지 않는다 — 탭을 오갈 때마다 요청이 나가지 않도록.
  @override
  Future<void> refreshIfStale() async {
    // 다시 받기에 실패해 멈춰 있으면 1분을 기다리지 않는다.
    if (!_freshness.isStale && !state.hasError) return;
    // 조용히 바꾼다 — 로딩 스피너를 띄우면 보고 있던 카드가 사라져 깜빡인다.
    final cursor = _nextCursor;
    final next = await AsyncValue.guard(() => build());
    if (next.hasValue) {
      state = next;
    } else {
      _nextCursor = cursor; // 못 읽었으면 보던 목록을 이어 간다.
    }
  }

  /// 얼마 안 남았으면 뒤에 이어 붙인다 — 다음 쪽이 있으면 그것을, 다 봤으면 처음부터 다시.
  ///
  /// **카드가 빠질 때만** 부른다(넘김·차단). 그래서 볼 사람이 0명이거나 새로 붙은 사람이 없어도
  /// 되풀이해 부르지 않는다.
  void _topUp() {
    final left = state.valueOrNull?.length;
    if (left == null || _loading) return;
    if (left <= (_nextCursor == null ? _restartAt : _nextPageAt)) _loadMore();
  }

  /// 🚨 받는 도중에도 카드는 계속 빠진다. 그래서 **한 번에 하나만** 받고, 붙일 때는 **그때의 목록**에
  /// 붙인다 — 부를 때의 목록에 붙이면 그사이 넘긴 사람이 되살아난다.
  Future<void> _loadMore() async {
    _loading = true;
    final filter = ref.read(feedFilterProvider);
    final round = _round;
    try {
      // 처음부터 다시 정렬할 때는 방금 넘긴 것까지 서버가 알고 있어야 한다.
      if (_nextCursor == null) await _skipping;
      var added = false;
      do {
        // 받는 사이 처음부터 다시 읽었으면(필터·새로고침) 옛 순서의 쪽은 버린다.
        if (round != _round) return;
        final restart = _nextCursor == null;
        final page = await ref
            .read(gardenApiProvider)
            .feed(
              gender: filter.gender,
              ageDecade: filter.ageDecade,
              country: filter.country,
              cursor: _nextCursor,
            );
        if (round != _round) return;
        _nextCursor = page.nextCursor;
        final current = state.valueOrNull ?? const <FeedItem>[];
        final shown = {..._removed, for (final e in current) e.userId};
        final more = page.items.where((e) => shown.add(e.userId)).toList();
        // 방금 넘긴 얼굴이 바로 또 나오지 않게 맨 뒤로(혼자면 어쩔 수 없이 다시 나온다).
        if (restart) {
          final i = more.indexWhere((e) => e.userId == _lastSkipped);
          if (i >= 0) more.add(more.removeAt(i));
        }
        added = more.isNotEmpty;
        if (added) state = AsyncValue.data([...current, ...more]);
        // 쪽의 사람이 모두 내려갔으면 그다음 쪽까지 본다(끝나면 커서가 없어 멈춘다).
      } while (!added && _nextCursor != null);
    } on ApiException catch (e, st) {
      if (round != _round) return;
      // 카드가 남아 있으면 조용히 둔다 — 다음에 넘길 때 다시 받는다.
      // 하나도 없으면 빈 배경에 갇히므로 [다시 시도]가 있는 안내를 띄운다.
      if (state.valueOrNull?.isEmpty ?? false) state = AsyncValue.error(e, st);
    } finally {
      if (round == _round) _loading = false;
    }
  }

  /// 좋아요. **하루 한 번**이라 이미 누른 카드에는 아무것도 하지 않는다(서버도 같은 판정).
  /// 성공하면 해당 카드의 카운트를 낙관적으로 올린다.
  Future<ApiException?> like(FeedItem item) async {
    if (item.likedByMe) return null;
    try {
      await ref.read(gardenApiProvider).like(item.userId);
      final current = state.valueOrNull;
      if (current != null) {
        state = AsyncValue.data([
          for (final e in current)
            if (e.userId == item.userId)
              e.copyWith(likes: e.likes + 1, likedByMe: true)
            else
              e,
        ]);
      }
      return null;
    } on ApiException catch (e) {
      return e;
    }
  }

  /// 댓글창이 목록을 (다시) 읽었다 — 그 카드의 댓글 수를 **지금 보이는 만큼**으로 맞춘다.
  ///
  /// 내가 달아서 늘 수도, 댓글 쓴 사람을 차단해 줄 수도 있다. 서버의 카드 개수도 같은 셈이다
  /// (`CommentService.count` — 나에게 보이는 것만).
  void commentsCounted(String userId, int count) {
    final current = state.valueOrNull;
    if (current == null ||
        !current.any((e) => e.userId == userId && e.comments != count)) {
      return;
    }
    state = AsyncValue.data([
      for (final e in current)
        if (e.userId == userId) e.copyWith(comments: count) else e,
    ]);
  }

  /// 신고·차단한 사람의 카드를 뺀다 — 서버는 다음에 읽을 때부터 빼 주므로 지금 목록에서도 지운다.
  void removeUser(String userId) {
    final current = state.valueOrNull;
    if (current == null) return;
    _removed.add(userId);
    state = AsyncValue.data(current.where((e) => e.userId != userId).toList());
    _topUp();
  }

  /// 스킵 — 목록에서 즉시 제거하고 서버에도 기록한다. 얼마 안 남았으면 이어 받는다.
  Future<ApiException?> skip(FeedItem item) async {
    _lastSkipped = item.userId;
    final current = state.valueOrNull;
    if (current != null) {
      state = AsyncValue.data(
        current.where((e) => e.userId != item.userId).toList(),
      );
    }
    final call = ref.read(gardenApiProvider).skip(item.userId);
    _skipping = Future.wait([_skipping, call.then((_) {}, onError: (_) {})]);
    _topUp();
    try {
      await call;
      return null;
    } on ApiException catch (e) {
      return e;
    }
  }
}

final feedProvider = AsyncNotifierProvider<FeedController, List<FeedItem>>(
  FeedController.new,
);

/// 댓글 목록. 키는 `"<대상종류>:<대상id>"` —
/// 포스트와 달빛 한마디가 **같은 화면**을 쓰므로 id만으로는 구분되지 않는다.
///
/// ⚠️ **autoDispose다** — 시트를 닫으면 버리고 열 때마다 새로 읽는다. 전에는 첫 목록이 캐시에 남아
/// **다시 열어도 그 사이 남이 단 댓글이 안 보였다**(2026-10-04 실기 확인).
final commentsProvider = FutureProvider.autoDispose
    .family<List<Comment>, String>((ref, key) {
      final i = key.indexOf(':');
      final kind = key.substring(0, i);
      final id = key.substring(i + 1);
      return kind == 'dailyAnswer'
          ? ref.read(dailyApiProvider).comments(id)
          : ref.read(gardenApiProvider).comments(id);
    });

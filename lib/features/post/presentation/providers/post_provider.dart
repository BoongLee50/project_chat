import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/api_exception.dart';
import '../../../../core/providers.dart';
import '../../../../core/util/freshness.dart';
import '../../data/models/my_post.dart';

/// 오늘의 포스트 상태(홈 화면).
///
/// 조회는 [AsyncNotifier]가, 등록/삭제/앨범 등록 같은 동작은 메서드가 담당하고
/// 성공하면 서버 상태를 다시 읽어 화면을 갱신한다.
class MyPostController extends AsyncNotifier<MyPost>
    implements RefreshableIfStale {
  /// 받은 좋아요·댓글은 서버가 알려 주지 않는다(소켓 이벤트 없음) — 달빛가든처럼 시간으로 끊는다
  /// (사용자 2026-12-24 "탭 열 때만").
  final _freshness = Freshness();

  /// 읽기를 시작할 때마다 하나씩 는다 — 늦게 온 옛 응답을 가려낸다([refreshIfStale]).
  int _reads = 0;

  @override
  Future<MyPost> build() => _read();

  Future<MyPost> _read() async {
    _reads++;
    final post = await ref.read(postApiProvider).myPost();
    _freshness.markLoaded();
    return post;
  }

  Future<void> refresh() async {
    state = await AsyncValue.guard(_read);
  }

  /// [포스트] 탭에 다시 들어오거나 앱이 복귀했을 때. 방금 읽었으면 아무것도 하지 않는다.
  @override
  Future<void> refreshIfStale() async {
    if (!_freshness.isStale) return;
    final mine = _reads + 1;
    final next = await AsyncValue.guard(_read);
    // 실패하면 보던 것을 둔다. 읽는 사이 사진을 등록·삭제했으면 그쪽이 더 새것이다
    // (사진을 고르고 돌아오는 것도 "앱 복귀"라 실제로 겹친다).
    if (next.hasValue && mine == _reads) state = next;
  }

  /// 촬영/선택한 사진을 업로드하고 목록을 갱신한다.
  /// 실패 시 사용자에게 보여줄 메시지를 반환(성공이면 null).
  Future<ApiException?> addPhoto(List<int> bytes) =>
      _run(() => ref.read(postApiProvider).uploadPhoto(bytes: bytes));

  Future<ApiException?> deletePhoto(String photoId) =>
      _run(() => ref.read(postApiProvider).deletePhoto(photoId));

  /// 대표 사진 지정. 승계 규칙(등록/삭제 시 자동 지정)은 서버가 처리하므로
  /// 여기서는 사용자가 직접 고른 경우만 다룬다.
  Future<ApiException?> setMainPhoto(String photoId) =>
      _run(() => ref.read(postApiProvider).setMainPhoto(photoId));


  /// [포스트 앨범 관리] [등록하기]. 새 사진(바이트)은 먼저 올리고, 앨범 전체를 한 번에 보낸다.
  /// [slots]의 칸은 `String`(남길 기존 사진 id) 또는 `List<int>`(새 사진 바이트) — 순서가 곧 슬롯, 첫 칸이 TOP.
  Future<ApiException?> saveAlbum(List<Object> slots) => _run(() async {
    final api = ref.read(postApiProvider);
    final items = <Map<String, String>>[];
    for (final slot in slots) {
      if (slot is String) {
        items.add({'photoId': slot});
      } else {
        items.add({'storageKey': await api.uploadFile(bytes: slot as List<int>)});
      }
    }
    await api.saveAlbum(items);
  });

  /// 공통 실행기: 동작 수행 → 성공 시 재조회, 실패 시 메시지 반환.
  /// (실패해도 기존 화면 데이터는 유지 — 에러로 화면을 비우지 않는다)
  Future<ApiException?> _run(Future<void> Function() action) async {
    try {
      await action();
      await refresh();
      return null;
    } on ApiException catch (e) {
      return e;
    }
  }
}

final myPostProvider = AsyncNotifierProvider<MyPostController, MyPost>(
  MyPostController.new,
);

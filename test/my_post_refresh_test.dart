import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project_chat/core/error/api_exception.dart';
import 'package:project_chat/core/providers.dart';
import 'package:project_chat/features/post/data/datasources/post_api.dart';
import 'package:project_chat/features/post/data/models/my_post.dart';
import 'package:project_chat/features/post/presentation/providers/post_provider.dart';

MyPost _post(int likes) => MyPost.fromJson({'likes': likes});

class _Api implements PostApi {
  /// 부를 때마다 차례로 꺼내 준다.
  final answers = <Future<MyPost> Function()>[];
  int calls = 0;

  @override
  Future<MyPost> myPost() => answers[calls++]();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// 내 포스트의 좋아요·댓글 수 — 탭에 다시 들어왔을 때 **낡았으면** 조용히 다시 읽는다.
void main() {
  late _Api api;
  late ProviderContainer c;

  Future<MyPost> fail() async => throw const ApiException(message: 'x');
  int? likes() => c.read(myPostProvider).valueOrNull?.likes;

  Future<void> start(List<Future<MyPost> Function()> answers) async {
    api = _Api()..answers.addAll(answers);
    c = ProviderContainer(
      overrides: [postApiProvider.overrideWithValue(api)],
    );
    addTearDown(c.dispose);
    c.listen(myPostProvider, (_, _) {});
    await pumpEventQueue();
  }

  test('방금 읽었으면 다시 묻지 않는다', () async {
    await start([() async => _post(1), () async => _post(2)]);
    await c.read(myPostProvider.notifier).refreshIfStale();
    expect(api.calls, 1);
    expect(likes(), 1);
  });

  test('낡았으면(아직 못 읽었으면) 다시 읽어 바꾼다', () async {
    await start([fail, () async => _post(2)]);
    expect(likes(), isNull);
    await c.read(myPostProvider.notifier).refreshIfStale();
    expect(likes(), 2);
  });

  test('읽는 사이 더 새것이 들어왔으면 늦게 온 옛 응답을 버린다', () async {
    final slow = Completer<MyPost>();
    await start([fail, () => slow.future, () async => _post(5)]);
    final stale = c.read(myPostProvider.notifier).refreshIfStale();
    await c.read(myPostProvider.notifier).refresh(); // 사진 등록·삭제 뒤의 재조회
    slow.complete(_post(3));
    await stale;
    expect(likes(), 5);
  });
}

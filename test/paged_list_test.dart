import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project_chat/core/error/api_exception.dart';
import 'package:project_chat/core/util/paged_list.dart';

/// 서버 흉내 — 요청이 온 **그때의** 순서로 답하되, [hold]가 있으면 붙잡아 둔다.
class _Server {
  List<int> all = [];
  final calls = <String>[];
  Completer<void>? hold;
  bool down = false;

  Future<PagedList<int>> fetch(int offset, int limit) async {
    calls.add('$offset+$limit');
    if (down) throw const ApiException(message: 'x');
    final page = PagedList(
      items: all.skip(offset).take(limit).toList(),
      total: all.length,
      newIds: const [],
    );
    await hold?.future;
    return page;
  }
}

late _Server _server;

class _List extends PagedListController<int> {
  @override
  Future<PagedList<int>> build() => load();
  @override
  Future<PagedList<int>> fetch(int offset, int limit) =>
      _server.fetch(offset, limit);
  @override
  String idOf(int item) => '$item';
}

final _provider = AsyncNotifierProvider<_List, PagedList<int>>(_List.new);

/// 20개씩 읽는 목록 — 대화 목록·받은 신청·친구 두 목록이 함께 쓴다(기획서 261228 6장·7장).
void main() {
  late ProviderContainer c;
  List<int> shown() => c.read(_provider).value!.items;
  _List list() => c.read(_provider.notifier);

  Future<void> start(int count) async {
    _server = _Server()..all = List.generate(count, (i) => i);
    c = ProviderContainer();
    addTearDown(c.dispose);
    c.listen(_provider, (_, _) {});
    await c.read(_provider.future);
  }

  test('20개씩 잇고, 끝나면 더 부르지 않는다', () async {
    await start(45);
    expect(shown(), hasLength(20));
    await list().loadMore();
    await list().loadMore();
    expect(shown(), _server.all);
    await list().loadMore();
    expect(_server.calls, ['0+20', '20+20', '40+20']);
  });

  test('새 메시지로 맨 아래 사람이 맨 위로 와도 읽어 온 만큼 그대로다', () async {
    await start(60);
    await list().loadMore();
    _server.all = [59, for (var i = 0; i < 59; i++) i];
    await list().refresh();
    expect(shown(), _server.all.take(40));
  });

  test('100개 넘게 읽어 왔어도 짧아지지 않는다', () async {
    await start(200);
    while (shown().length < 140) {
      await list().loadMore();
    }
    _server.all = _server.all.reversed.toList();
    _server.calls.clear();
    await list().refresh();
    expect(shown(), _server.all.take(140));
    expect(_server.calls, ['0+100', '100+40']);
  });

  test('새로 읽는 중에 끝까지 내려도 새 순서가 남고 길이도 이어진다', () async {
    await start(60);
    _server.all = [59, for (var i = 0; i < 59; i++) i];
    final gate = _server.hold = Completer<void>();
    final refreshing = list().refresh();
    final more = list().loadMore();
    _server.hold = null;
    gate.complete();
    await Future.wait([refreshing, more]);
    expect(shown(), _server.all.take(40));
  });

  test('다음 20개를 잇는 중에 새 메시지가 와도 마찬가지다', () async {
    await start(60);
    final gate = _server.hold = Completer<void>();
    final more = list().loadMore();
    await pumpEventQueue();
    _server.hold = null;
    _server.all = [59, for (var i = 0; i < 59; i++) i];
    final refreshing = list().refresh();
    gate.complete();
    await Future.wait([refreshing, more]);
    expect(shown(), _server.all.take(40));
  });

  test('잠깐 끊겨도 보던 목록이 남고, 다시 내리면 이어진다', () async {
    await start(45);
    _server.down = true;
    await list().refresh();
    await list().loadMore();
    expect(shown(), hasLength(20));
    _server.down = false;
    await list().loadMore();
    expect(shown(), hasLength(40));
  });
}

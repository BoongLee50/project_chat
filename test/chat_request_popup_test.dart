import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project_chat/app/chat_request_popup.dart';
import 'package:project_chat/app/open_popups.dart';
import 'package:project_chat/app/push_notifications.dart';
import 'package:project_chat/app/theme/app_theme.dart';
import 'package:project_chat/core/error/api_exception.dart';
import 'package:project_chat/core/network/packet.dart';
import 'package:project_chat/core/providers.dart';
import 'package:project_chat/core/util/paged_list.dart';
import 'package:project_chat/features/chat/data/datasources/chat_api.dart';
import 'package:project_chat/features/chat/data/models/chat_models.dart';
import 'package:project_chat/features/chat/presentation/widgets/chat_request_dialog.dart';
import 'package:project_chat/l10n/app_localizations.dart';
import 'package:project_chat/shared/widgets/confirm_dialog.dart';

class _Api implements ChatApi {
  List<ChatRequest> received = [];
  final accepted = <String>[];

  @override
  Future<PagedList<ChatRequest>> receivedRequests({
    required int offset,
    required int limit,
  }) async =>
      PagedList(items: received, total: received.length, newIds: const []);

  @override
  Future<String> accept(String requestId) async {
    accepted.add(requestId);
    throw const ApiException(
      message: 'x',
      code: 'CHAT_REQUEST_ALREADY_HANDLED',
    );
  }

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

ChatRequest _req(String id, String name) => ChatRequest(
  id: id,
  fromUserId: 'u-$id',
  toUserId: 'me',
  message: '안녕~ 반가워요',
  status: 'PENDING',
  partnerNickname: name,
  partnerAge: 27,
  partnerRegion: 'KR_SEOUL',
);

/// 앱을 쓰는 중에 온 대화 신청 — [대화 요청 수락] 팝업(기획서 261215 4-3).
void main() {
  late _Api api;
  late StreamController<Packet> socket;
  late BuildContext host;

  // 글자 폭을 재는 시험이 있어 앱이 쓰는 진짜 글꼴을 올린다.
  setUpAll(() async {
    for (final (family, file) in [
      ('AppKo', 'NotoSansKR'),
      ('AppJa', 'NotoSansJP'),
    ]) {
      final bytes = File('assets/fonts/$file.ttf').readAsBytesSync();
      await (FontLoader(
        family,
      )..addFont(Future.value(ByteData.sublistView(bytes)))).load();
    }
  });

  Future<void> start(
    WidgetTester t, {
    Locale locale = const Locale('ko'),
    double spacing = 0,
  }) async {
    t.view.physicalSize = const Size(1080, 2640);
    t.view.devicePixelRatio = 2.625;
    addTearDown(t.view.reset);
    api = _Api();
    socket = StreamController<Packet>.broadcast();
    addTearDown(socket.close);
    final popups = OpenPopups();
    await t.pumpWidget(
      ProviderScope(
        overrides: [
          chatApiProvider.overrideWithValue(api),
          socketPacketProvider.overrideWith((ref) => socket.stream),
          openPopupsProvider.overrideWithValue(popups),
        ],
        child: MaterialApp(
          locale: locale,
          theme: AppTheme.darkFor(locale.languageCode),
          builder: (context, child) => Theme(
            data: Theme.of(context).copyWith(
              textTheme: Theme.of(context).textTheme.copyWith(
                bodyMedium: Theme.of(
                  context,
                ).textTheme.bodyMedium!.copyWith(letterSpacing: spacing),
              ),
            ),
            child: child!,
          ),
          localizationsDelegates: L10n.localizationsDelegates,
          supportedLocales: L10n.supportedLocales,
          navigatorObservers: [popups],
          home: ChatRequestPopupHost(
            child: Scaffold(
              body: Builder(
                builder: (c) {
                  host = c;
                  return const SizedBox();
                },
              ),
            ),
          ),
        ),
      ),
    );
    await t.pump();
  }

  Future<void> arrive(WidgetTester t, String id) async {
    socket.add(Packet(op: Op.chatReqIncoming, data: {'requestId': id}));
    await t.pumpAndSettle();
  }

  testWidgets('신청이 오면 뜨고, [나가기]는 창만 닫는다', (t) async {
    await start(t);
    api.received = [_req('r1', '지우')];
    await arrive(t, 'r1');
    expect(find.text('대화 요청 수락'), findsOneWidget);
    expect(find.text('지우 27'), findsOneWidget);
    expect(find.text('안녕~ 반가워요'), findsOneWidget);
    await t.tap(find.text('나가기'));
    await t.pumpAndSettle();
    expect(find.text('대화 요청 수락'), findsNothing);
    expect(api.accepted, isEmpty);
  });

  testWidgets('푸시를 누르고 들어오면 그 신청이 뜬다 — 한 번만', (t) async {
    await start(t);
    api.received = [_req('r1', '지우'), _req('r2', '하나')];
    final container = ProviderScope.containerOf(host);
    container.read(pushedChatRequestProvider.notifier).state = 'r2';
    await t.pumpAndSettle();
    expect(find.text('하나 27'), findsOneWidget);
    expect(container.read(pushedChatRequestProvider), isNull);
    await t.tap(find.text('나가기'));
    await t.pumpAndSettle();
    expect(find.text('대화 요청 수락'), findsNothing);
  });

  testWidgets('[대화 수락]은 수락하고, 막히면 이유를 말한다', (t) async {
    await start(t);
    api.received = [_req('r1', '지우')];
    await arrive(t, 'r1');
    await t.tap(find.text('대화 수락'));
    await t.pumpAndSettle();
    expect(api.accepted, ['r1']);
    expect(find.byKey(ConfirmDialog.cardKey), findsOneWidget);
  });

  // 줄일지 재는 글자와 그리는 글자가 다르면(글꼴·자간) "수락하시겠어…"로 잘린다 — 12-17 에뮬에서 겪음.
  testWidgets('이름이 길어도 묻는 말이 잘리지 않는다', (t) async {
    // 시험의 기본 글꼴은 앱 글꼴보다 넓어 어긋남이 안 드러난다 — 자간을 벌려 드러낸다(10글자는 이 자간에서 최소 크기로도 안 들어간다).
    await start(t, spacing: 2);
    for (var n = 1; n <= 9; n++) {
      api.received = [_req('r$n', '가' * n)];
      await arrive(t, 'r$n');
      final body = find.byWidgetPredicate(
        (w) => w is RichText && w.text.toPlainText().contains('?'),
      );
      expect(
        t.renderObject<RenderParagraph>(body).didExceedMaxLines,
        isFalse,
        reason: '이름 $n글자',
      );
      await t.tap(find.text('나가기'));
      await t.pumpAndSettle();
    }
  });

  testWidgets('이미 사라진 신청은 안 뜬다', (t) async {
    await start(t);
    await arrive(t, 'gone');
    expect(find.text('대화 요청 수락'), findsNothing);
  });

  testWidgets('다른 팝업을 쓰는 중이면 닫힌 뒤에, 여럿이면 마지막 하나만', (t) async {
    await start(t);
    unawaited(
      showDialog<void>(context: host, builder: (_) => const Text('딴 팝업')),
    );
    await t.pumpAndSettle();
    api.received = [_req('r1', '지우'), _req('r2', '하늘')];
    await arrive(t, 'r1');
    await arrive(t, 'r2');
    expect(find.text('대화 요청 수락'), findsNothing);
    Navigator.of(host).pop();
    await t.pumpAndSettle();
    expect(find.text('하늘 27'), findsOneWidget);
    await t.tap(find.text('나가기'));
    await t.pumpAndSettle();
    expect(find.text('대화 요청 수락'), findsNothing);
  });

  testWidgets('앱이 내려가 있으면 돌아왔을 때 뜬다', (t) async {
    await start(t);
    api.received = [_req('r1', '지우')];
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await arrive(t, 'r1');
    expect(find.text('대화 요청 수락'), findsNothing);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await t.pumpAndSettle();
    expect(find.text('대화 요청 수락'), findsOneWidget);
  });

  for (final code in ['ko', 'ja']) {
    testWidgets('[발송 확인] 팝업이 넘치지 않고 [확인]으로 닫힌다 — $code', (t) async {
      await start(t, locale: Locale(code));
      final l10n = L10n.of(host);
      unawaited(showChatRequestSent(host));
      await t.pumpAndSettle();
      expect(find.text(l10n.commonConfirm), findsOneWidget);
      expect(t.takeException(), isNull);
      await t.tap(find.text(l10n.commonConfirm));
      await t.pumpAndSettle();
      expect(find.text(l10n.commonConfirm), findsNothing);
    });
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/main_shell.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../core/util/freshness.dart';
import '../../../../core/util/paged_list.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/art_top_bar.dart';
import '../../../../shared/widgets/design_canvas.dart';
import '../../data/models/chat_models.dart';
import '../providers/chat_provider.dart';
import '../widgets/talk_art.dart';
import '../widgets/talk_cell.dart';
import 'chat_screen.dart';
import 'received_request_screen.dart';

/// 대화방 — `[대화 목록]` · `[받은 신청]` 두 탭(기획서 261228 6-1·6-2, 시안 `대화방 화면/`).
///
/// 두 탭은 **같은 카드**([TalkCell])를 쓴다 — *"받은 신청의 화면 구성과 기능은 대화 목록창과 동일"*.
/// 순서와 N은 **서버가 정해서** 20개씩 준다. 탭 숫자 = N이 붙은 **사람 수**(99가 최대).
///
/// - **[대화 목록]** 안 읽음 > 온라인 > 최근 접속. 시간은 마지막 메시지. 카드의 글은 **안 읽은 글만**
///   (사진·음성만 왔으면 N만). 누르면 확인 없이 **바로 채팅창**.
/// - **[받은 신청]** 안 열어 봄 > 온라인 > 최근 접속(프라임 신청은 하루 동안 맨 위). 시간은 **신청한 때**.
///   누르면 [포스트 정보] — 신청 글은 거기서 본다.
/// - 🚨 화살표는 없다 — 시안의 `>`는 잘못 들어간 것이다(사용자 2026-12-31).
class ChatRoomsScreen extends ConsumerStatefulWidget {
  const ChatRoomsScreen({super.key});

  @override
  ConsumerState<ChatRoomsScreen> createState() => _ChatRoomsScreenState();
}

class _ChatRoomsScreenState extends ConsumerState<ChatRoomsScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final s = DesignCanvas.scaleOf(context);
    final rooms = ref.watch(chatRoomsProvider);
    final received = ref.watch(receivedRequestsProvider);

    // 셸이 SafeArea로 상태바만큼 밀어 놨지만, 시안 배경은 **화면 맨 위까지** 올라간다.
    // SafeArea 안에서는 상태바 높이를 알 수 없으므로 화면(View)에서 직접 읽는다(함정 #32).
    final statusBar = MediaQueryData.fromView(View.of(context)).padding.top;

    // 새 메시지·신청은 소켓이 알려 주지만 상대의 접속([ON]·순서)은 아니다 — 들어올 때 낡았으면 읽는다.
    return RefreshOnVisible(
      isVisible: ref.watch(selectedTabProvider) == MainTab.chat,
      onStale: () => Future.wait([
        ref.read(chatRoomsProvider.notifier).refreshIfStale(),
        ref.read(receivedRequestsProvider.notifier).refreshIfStale(),
      ]),
      child: Stack(
        clipBehavior: Clip.none,
        fit: StackFit.expand,
        children: [
          Positioned(
            top: -statusBar,
            left: 0,
            right: 0,
            child: Image.asset(
              TalkArt.background,
              fit: BoxFit.fitWidth,
              alignment: Alignment.topCenter,
            ),
          ),
          Positioned(
            left: TalkArt.subtitleAt.dx * s,
            top:
                DesignCanvas.titleTopInSafeArea(context) +
                (TalkArt.subtitleAt.dy - DesignCanvas.headerTop) * s,
            width: (TalkArt.subtitleRight - TalkArt.subtitleAt.dx) * s,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                L10n.of(context).chatRoomsSubtitle,
                maxLines: 1,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: TalkArt.subtitleFontSize * s,
                  fontWeight: FontWeight.w500,
                  height: 1.0,
                ),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.only(
              top: DesignCanvas.titleTopInSafeArea(context),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 타이틀은 시안에서 x=47, Prime·루나 줄은 오른쪽 끝(1055)까지다.
                Padding(
                  padding: EdgeInsets.only(
                    left: 47 * s,
                    right: DesignCanvas.contentLeft * s,
                  ),
                  child: const ArtTopBar(
                    title: TalkArt.title,
                    titleSize: TalkArt.titleSize,
                  ),
                ),
                SizedBox(height: DesignCanvas.headerToRow * s),
                ArtTabs(
                  index: _tab,
                  onChanged: (i) => setState(() => _tab = i),
                  leftOn: TalkArt.tabListOn,
                  leftOff: TalkArt.tabListOff,
                  rightOn: TalkArt.tabReceiveOn,
                  rightOff: TalkArt.tabReceiveOff,
                  leftCount: rooms.valueOrNull?.newIds.length ?? 0,
                  rightCount: received.valueOrNull?.newIds.length ?? 0,
                ),
                Expanded(
                  child: RefreshIndicator(
                    color: AppColors.moonlight,
                    backgroundColor: AppColors.surface,
                    onRefresh: () => Future.wait([
                      ref.read(chatRoomsProvider.notifier).refresh(),
                      ref.read(receivedRequestsProvider.notifier).refresh(),
                    ]),
                    child: _tab == 0
                        ? _RoomGrid(rooms: rooms)
                        : _RequestGrid(requests: received),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── 목록 ───────────────────────────────────────────────────
class _RoomGrid extends ConsumerWidget {
  const _RoomGrid({required this.rooms});

  final AsyncValue<PagedList<ChatRoomSummary>> rooms;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = L10n.of(context);
    final list = rooms.valueOrNull?.items ?? const <ChatRoomSummary>[];
    if (rooms.isLoading && list.isEmpty) return const CellLoading();
    if (list.isEmpty) {
      return CellEmpty(
        message: rooms.hasError ? l10n.chatLoadFailed : l10n.chatRoomsEmpty,
      );
    }

    return CellGrid(
      key: const PageStorageKey('chat-rooms'),
      onNearEnd: () => ref.read(chatRoomsProvider.notifier).loadMore(),
      itemCount: list.length,
      itemBuilder: (context, i) {
        final room = list[i];
        return TalkCell(
          photoUrl: room.partnerPhotoUrl,
          gender: room.partnerGender,
          nickname: room.partnerNickname,
          age: room.partnerAge,
          online: room.partnerOnline,
          unconfirmed: room.unreadCount > 0,
          at: room.lastMessageAt,
          unreadText: room.unreadText,
          // 🚨 **확인 없이 바로 들어간다**(기획 결정 2026-09-19). 되살리지 말 것.
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => ChatScreen(room: room)),
          ),
        );
      },
    );
  }
}

class _RequestGrid extends ConsumerWidget {
  const _RequestGrid({required this.requests});

  final AsyncValue<PagedList<ChatRequest>> requests;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = L10n.of(context);
    final list = requests.valueOrNull?.items ?? const <ChatRequest>[];
    if (requests.isLoading && list.isEmpty) return const CellLoading();
    if (list.isEmpty) {
      return CellEmpty(
        message: requests.hasError
            ? l10n.chatLoadFailed
            : l10n.chatRequestsEmpty,
      );
    }

    return CellGrid(
      key: const PageStorageKey('chat-requests'),
      onNearEnd: () => ref.read(receivedRequestsProvider.notifier).loadMore(),
      itemCount: list.length,
      itemBuilder: (context, i) {
        final request = list[i];
        return TalkCell(
          photoUrl: request.partnerPhotoUrl,
          gender: request.partnerGender,
          nickname: request.partnerNickname,
          age: request.partnerAge,
          online: request.partnerOnline,
          // 받은 신청의 '미확인'은 **아직 안 열어 본 신청**이다(V26).
          unconfirmed: !request.viewed,
          at: request.createdAt,
          onTap: () async {
            await Navigator.of(context).push(ReceivedRequestScreen.route(request));
            // 열어 본 순간 서버가 '확인함'으로 바꾼다 — 돌아오면 N이 지워진 목록을 다시 읽는다.
            ref.read(receivedRequestsProvider.notifier).refresh();
          },
        );
      },
    );
  }
}

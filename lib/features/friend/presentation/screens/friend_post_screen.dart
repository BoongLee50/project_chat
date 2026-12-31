import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/api_exception.dart';
import '../../../../core/error/error_messages.dart';
import '../../../../core/providers.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/confirm_dialog.dart';
import '../../../../shared/widgets/menu_sheet.dart';
import '../../../chat/data/models/chat_models.dart';
import '../../../chat/presentation/screens/chat_screen.dart';
import '../../../chat/presentation/widgets/talk_art.dart' show RequestDetailArt;
import '../../../moderation/presentation/widgets/block_dialog.dart';
import '../../../moderation/presentation/widgets/report_dialog.dart';
import '../../../postinfo/presentation/providers/post_info_provider.dart';
import '../../data/models/friend_models.dart';
import '../providers/friend_provider.dart';
import '../widgets/friend_art.dart';
import '../widgets/friend_post_view.dart';
import '../widgets/friend_request_dialog.dart';

/// [친구 포스트 정보] — 친구 목록에서 사진을 누르면 뜬다(기획서 261228 7-1). 몸통은 [FriendPostView].
///
/// 글은 친구의 **소개**이고 번역은 무료(scope `PROFILE`). 아래 버튼은 `[💬 대화하기]` · `[친구 관리]`.
/// 고정한 친구는 사진 오른쪽 아래에 핀이 있다.
///
/// `[친구 관리]` 메뉴는 시안처럼 가운데가 아니라 **화면 아래에서 올라온다**(사용자 2026-12-31).
/// 떠 있는 동안 버튼이 보라색으로 차고, 다시 누르면(= 메뉴 바깥) 닫힌다.
///
/// 여는 순간 서버에 "봤다"를 남긴다(V40) — 목록의 N이 꺼진다.
class FriendPostScreen extends ConsumerStatefulWidget {
  const FriendPostScreen({super.key, required this.friend});

  final Friend friend;

  static Route<void> route(Friend friend) => MaterialPageRoute(
    builder: (_) => FriendPostScreen(friend: friend),
    fullscreenDialog: true,
  );

  @override
  ConsumerState<FriendPostScreen> createState() => _FriendPostScreenState();
}

enum _Manage { pin, profile, report, block, unfriend }

class _FriendPostScreenState extends ConsumerState<FriendPostScreen> {
  final _view = GlobalKey<FriendPostViewState>();
  late bool _pinned = widget.friend.pinned;
  bool _busy = false;
  bool _managing = false;

  Friend get _friend => widget.friend;

  @override
  void initState() {
    super.initState();
    // 목록 상태를 바꾸는 일이라 화면을 그리는 도중에는 못 한다.
    Future.microtask(() {
      if (mounted) {
        ref.read(friendActionsProvider).markSeen(_friend.friendshipId);
      }
    });
  }

  void _notice(String message) => ConfirmDialog.notice(context, message);

  /// `[💬 대화하기]` — 채팅창을 연다.
  ///
  /// ⚠️ **방이 없을 수 있다** — 30일간 대화가 없으면 방이 닫힌다(2026-09-06 규칙).
  /// 친구이므로 서버가 새 방을 만들어 준다(`POST /chat/rooms:with/{userId}`).
  Future<void> _openChat() async {
    if (_busy) return;
    final l10n = L10n.of(context);
    final info = ref.read(postInfoProvider(_friend.userId)).valueOrNull;
    var roomId = info?.chatRoomId ?? _friend.roomId;
    if (roomId == null) {
      setState(() => _busy = true);
      try {
        roomId = await ref
            .read(chatApiProvider)
            .ensureFriendRoom(_friend.userId);
      } on ApiException catch (e) {
        if (mounted) _notice(errorMessage(l10n, e));
        return;
      } finally {
        if (mounted) setState(() => _busy = false);
      }
    }
    if (!mounted) return;
    _view.currentState?.keepDarkStatusBar = true;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => ChatScreen(
          room: ChatRoomSummary(
            roomId: roomId!,
            type: 'FRIEND',
            partnerId: _friend.userId,
            partnerGender: _friend.gender,
            partnerNickname: _friend.nickname,
            partnerAge: _friend.age,
            partnerCountry: _friend.country,
            partnerPhotoUrl: _friend.photoUrl,
            partnerOnline: _friend.online,
            unreadCount: 0,
          ),
        ),
      ),
    );
  }

  Future<void> _openManage() async {
    final l10n = L10n.of(context);
    setState(() => _managing = true);
    final choice = await showMenuSheet(context, [
      MenuSheetItem(
        _Manage.pin,
        _pinned ? l10n.friendMenuUnpin : l10n.friendMenuPin,
        art: MenuArt.pin,
      ),
      MenuSheetItem(
        _Manage.profile,
        l10n.postInfoMenuProfile,
        art: MenuArt.profile,
      ),
      MenuSheetItem(_Manage.report, l10n.chatMenuReport, art: MenuArt.report),
      MenuSheetItem(_Manage.block, l10n.chatMenuBlock, art: MenuArt.block),
      MenuSheetItem(
        _Manage.unfriend,
        l10n.postInfoMenuUnfriend,
        art: MenuArt.unfriend,
      ),
    ]);
    if (!mounted) return;
    setState(() => _managing = false);
    if (choice != null) await _onManage(choice);
  }

  Future<void> _onManage(_Manage choice) async {
    final l10n = L10n.of(context);
    final actions = ref.read(friendActionsProvider);
    switch (choice) {
      case _Manage.pin:
        final next = !_pinned;
        final error = await actions.setPinned(
          _friend.friendshipId,
          pinned: next,
        );
        if (!mounted) return;
        if (error != null) return _notice(errorMessage(l10n, error));
        setState(() => _pinned = next);
      case _Manage.profile:
        await _view.currentState?.openProfile();
      case _Manage.report:
        final done = await ReportDialog.show(
          context,
          targetUserId: _friend.userId,
        );
        // 신고하면 친구 관계가 끊기므로 이 화면에 남아 있을 이유가 없다.
        if (done == true && mounted) Navigator.of(context).pop();
      case _Manage.block:
        final done = await BlockDialog.show(
          context,
          targetUserId: _friend.userId,
        );
        if (done == true && mounted) Navigator.of(context).pop();
      case _Manage.unfriend:
        if (!await showUnfriendAsk(context) || !mounted) return;
        final error = await actions.remove(_friend.friendshipId);
        if (!mounted) return;
        if (error != null) return _notice(errorMessage(l10n, error));
        await showUnfriended(context);
        if (mounted) Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) => FriendPostView(
    key: _view,
    person: FriendPerson(
      userId: _friend.userId,
      nickname: _friend.nickname,
      age: _friend.age,
      gender: _friend.gender,
      country: _friend.country,
      region: _friend.region,
      photoUrl: _friend.photoUrl,
    ),
    text: _friend.intro ?? '',
    translate: ref.read(gardenApiProvider).translateProfileText,
    pinned: _pinned,
    left: FriendPostButton(
      RequestDetailArt.accept,
      onTap: _busy ? null : _openChat,
    ),
    right: FriendPostButton(
      _managing ? FriendArt.manageOn : FriendArt.manageOff,
      onTap: _openManage,
    ),
  );
}

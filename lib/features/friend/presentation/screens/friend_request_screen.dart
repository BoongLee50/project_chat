import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/error_messages.dart';
import '../../../../core/providers.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/confirm_dialog.dart';
import '../../../chat/presentation/widgets/talk_art.dart' show RequestDetailArt;
import '../../data/models/friend_models.dart';
import '../providers/friend_provider.dart';
import '../widgets/friend_art.dart';
import '../widgets/friend_post_view.dart';
import '../widgets/friend_request_dialog.dart';

/// [친구 신청 포스트 정보] — 받은 친구 신청을 누르면 뜬다(기획서 261228 7-2). 몸통은 [FriendPostView].
///
/// 글은 신청 한마디이고 번역은 **무료**(scope `REQUEST` — 기획사항 "받은 신청에서 번역은 무조건 공짜").
/// `[✕ 거절]` → [거절 완료] 팝업 → 목록에서 삭제 · `[✓ 수락]` → [수락 완료] 팝업 → 친구가 된다.
///
/// 여는 것만으로 서버가 이 신청을 '확인함'으로 바꾼다(V27) — 목록의 `N`이 꺼진다.
///
/// 돌려주는 값: 수락했으면 `true`(부르는 쪽이 [친구 목록] 탭으로 넘긴다).
class FriendRequestScreen extends ConsumerStatefulWidget {
  const FriendRequestScreen({super.key, required this.request});

  final FriendRequest request;

  static Route<bool> route(FriendRequest request) => MaterialPageRoute(
    builder: (_) => FriendRequestScreen(request: request),
    fullscreenDialog: true,
  );

  @override
  ConsumerState<FriendRequestScreen> createState() =>
      _FriendRequestScreenState();
}

class _FriendRequestScreenState extends ConsumerState<FriendRequestScreen> {
  bool _busy = false;

  FriendRequest get _r => widget.request;

  Future<void> _decide({required bool accept}) async {
    if (_busy) return;
    setState(() => _busy = true);
    final l10n = L10n.of(context);
    final actions = ref.read(friendActionsProvider);
    final error = accept
        ? await actions.accept(_r.id)
        : await actions.reject(_r.id);
    if (!mounted) return;
    if (error != null) {
      setState(() => _busy = false);
      ConfirmDialog.notice(context, errorMessage(l10n, error));
      return;
    }
    // 두 버튼은 흐린 채로 둔다 — 팝업이 닫히면 이 화면도 닫힌다.
    await (accept ? showFriendAccepted : showFriendRejected)(context);
    if (mounted) Navigator.of(context).pop(accept);
  }

  @override
  Widget build(BuildContext context) => FriendPostView(
    person: FriendPerson(
      userId: _r.requesterId,
      nickname: _r.partnerNickname,
      age: _r.partnerAge,
      gender: _r.partnerGender,
      country: _r.partnerCountry,
      photoUrl: _r.partnerPhotoUrl,
    ),
    text: _r.message ?? '',
    translate: ref.read(gardenApiProvider).translateRequestMessage,
    left: FriendPostButton(
      RequestDetailArt.refuse,
      height: RequestDetailArt.refuseSize.height,
      onTap: _busy ? null : () => _decide(accept: false),
    ),
    right: FriendPostButton(
      FriendArt.acceptFriend,
      onTap: _busy ? null : () => _decide(accept: true),
    ),
  );
}

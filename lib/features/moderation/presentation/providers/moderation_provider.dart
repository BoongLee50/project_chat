import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/api_exception.dart';
import '../../../../core/providers.dart';
import '../../../chat/presentation/providers/chat_provider.dart';
import '../../../daily/presentation/providers/daily_provider.dart';
import '../../../friend/presentation/providers/friend_provider.dart';
import '../../../garden/presentation/providers/garden_provider.dart';

/// 신고·차단 — 성공하면 null, 실패하면 사용자에게 보여줄 메시지.
///
/// 둘 다 서버에서 **대기 중인 대화 신청을 닫고, 친구 관계를 끊고, 대화방을 종료**시키므로
/// (02 §1.6), 성공 후에는 그 셋을 모두 다시 읽어 화면을 맞춘다.
///
/// 🚨 **받은 신청을 빠뜨리면 차단한 사람의 카드가 화면에 남는다.** 서버에서 지워졌는데
/// 목록만 낡은 상태라, 눌러도 열리지 않는 카드가 된다.
class ModerationActions {
  const ModerationActions(this._ref);

  final Ref _ref;

  Future<ApiException?> report({
    required String targetUserId,
    required String reason,
    String? detail,
  }) => _run(
    targetUserId,
    () => _ref.read(moderationApiProvider).report(
      targetUserId: targetUserId,
      reason: reason,
      detail: detail,
    ),
  );

  Future<ApiException?> block(String targetUserId) =>
      _run(
        targetUserId,
        () => _ref.read(moderationApiProvider).block(targetUserId),
      );

  Future<ApiException?> _run(
    String targetUserId,
    Future<void> Function() action,
  ) async {
    try {
      await action();
      await _ref.read(chatRoomsProvider.notifier).refresh();
      await _ref.read(friendsProvider.notifier).refresh();
      _ref.invalidate(receivedRequestsProvider);
      // 신고·차단하면 오가던 친구 신청도 지워진다 — 안 읽으면 주메뉴 [친구] N이 남는다.
      _ref.invalidate(friendRequestsProvider);
      // 가든 카드 · 한마디 답글에서도 바로 사라지게([프로필 보기]는 거기서도 열린다).
      if (_ref.exists(feedProvider)) {
        _ref.read(feedProvider.notifier).removeUser(targetUserId);
      }
      _ref.invalidate(dailyListProvider);
      // 열려 있는 댓글창(포스트 · 한마디)에서 그 사람의 댓글과 거기 달린 답글이 바로 사라지게.
      _ref.invalidate(commentsProvider);
      return null;
    } on ApiException catch (e) {
      return e;
    }
  }
}

final moderationActionsProvider =
    Provider<ModerationActions>(ModerationActions.new);

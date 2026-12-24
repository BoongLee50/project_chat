import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/chat/presentation/screens/chat_rooms_screen.dart';
import '../features/friend/presentation/screens/friends_screen.dart';
import '../features/garden/presentation/screens/garden_screen.dart';
import '../features/post/presentation/screens/home_screen.dart';
import '../features/profile/presentation/screens/profile_screen.dart';
import '../l10n/app_localizations.dart';
import '../shared/widgets/confirm_dialog.dart';
import '../shared/widgets/main_bottom_nav.dart';
import 'chat_request_mark.dart';
import 'chat_request_popup.dart';
import 'friend_request_mark.dart';

/// 지금 보이는 탭 번호.
///
/// `IndexedStack`은 탭을 옮겨도 다섯 화면을 전부 살려 두기 때문에, 각 화면이
/// 스스로 "내가 지금 보이나"를 알 수 없다. 낡은 데이터를 다시 읽을 시점을 잡으려면
/// 그걸 알아야 해서 셸이 여기에 적어 둔다. (core/util/freshness.dart)
final selectedTabProvider = StateProvider<int>((ref) => 0);

/// 프로필 탭에 들어오기 **바로 전** 주메뉴 탭(포스트·가든·대화방·친구 중 하나).
///
/// 프로필은 주메뉴가 사라지는 뎁스라(수정사항 20261212) 백키나 `<`를 누르면 여기로 돌아간다.
/// 셸이 탭이 바뀔 때마다 적어 둔다. 프로필 화면은 이렇게 쓴다:
/// `ref.read(selectedTabProvider.notifier).state = ref.read(previousTabProvider);`
final previousTabProvider = StateProvider<int>((ref) => MainTab.post);

/// 탭 번호 — 화면 쪽에서 `selectedTabProvider`와 비교할 때 쓴다.
class MainTab {
  const MainTab._();

  static const int post = 0;
  static const int garden = 1;
  static const int chat = 2;
  static const int friend = 3;
  static const int profile = 4;
}

/// 로그인·온보딩 이후의 메인 셸. 하단 5탭으로 화면을 전환한다.
class MainShell extends ConsumerStatefulWidget {
  const MainShell({super.key, this.initialIndex = 0});

  final int initialIndex;

  @override
  ConsumerState<MainShell> createState() => _MainShellState();
}

class _MainShellState extends ConsumerState<MainShell> {
  late int _index = widget.initialIndex;

  @override
  void initState() {
    super.initState();
    // 첫 프레임 이후에 알린다(build 중 프로바이더 수정 금지).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(selectedTabProvider.notifier).state = _index;
    });
  }

  void _select(int i) {
    setState(() => _index = i);
    ref.read(selectedTabProvider.notifier).state = i;
  }

  /// 백키 (수정사항 20261212).
  /// - 프로필 탭: 바로 전 주메뉴 탭으로.
  /// - 그 밖의 주메뉴 탭: "종료하시겠습니까?" 팝업 → [네]일 때만 앱 종료.
  ///
  /// 위에 다른 화면이나 팝업이 떠 있으면 이 셸까지 오지 않는다(그쪽이 먼저 닫힌다).
  Future<void> _onBack() async {
    if (_index == MainTab.profile) {
      _select(ref.read(previousTabProvider));
      return;
    }
    if (_asking) return;
    _asking = true;
    final ok = await ConfirmDialog.show(
      context,
      L10n.of(context).appExitConfirm,
    );
    _asking = false;
    if (ok) await SystemNavigator.pop();
  }

  /// 종료 팝업이 떠 있는 동안 백키가 한 번 더 들어와 팝업이 겹치지 않게.
  bool _asking = false;

  @override
  Widget build(BuildContext context) {
    // 다른 화면이 탭을 옮길 수 있게 한다 — 달빛가든의 [사진 등록 안내창]이 포스트 탭으로 보낸다.
    // 셸이 자기 _index를 따로 들고 있어서, 프로바이더만 바꿔서는 화면이 안 바뀐다.
    ref.listen<int>(selectedTabProvider, (prev, next) {
      // 프로필로 들어올 때 어디서 왔는지 적어 둔다 — 돌아갈 곳.
      if (next == MainTab.profile && prev != null && prev != MainTab.profile) {
        ref.read(previousTabProvider.notifier).state = prev;
      }
      if (next != _index) setState(() => _index = next);
    });

    // 프로필 탭은 주메뉴가 사라지고 화면 전체가 프로필이다(수정사항 20261212).
    final showNav = _index != MainTab.profile;
    // 주메뉴가 숨어도 계속 지켜본다 — 프로필에서 돌아왔을 때 바로 보이게.
    final chatMark = ref.watch(chatRequestMarkProvider);
    final friendMark = ref.watch(friendRequestMarkProvider);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _onBack();
      },
      // 앱을 쓰는 중에 대화 신청이 오면 [대화 요청 수락] 팝업을 띄운다(기획서 261215 4-3).
      child: ChatRequestPopupHost(
        child: Scaffold(
          body: SafeArea(
            // 주메뉴가 있으면 아래 여백은 주메뉴 쪽 SafeArea가 맡는다.
            bottom: !showNav,
            child: IndexedStack(
              index: _index,
              children: const [
                HomeScreen(),
                GardenScreen(),
                ChatRoomsScreen(),
                FriendsScreen(),
                ProfileScreen(),
              ],
            ),
          ),
          bottomNavigationBar: showNav
              ? SafeArea(
                  top: false,
                  child: MainBottomNav(
                    selected: _index,
                    onTap: _select,
                    chatMark: chatMark,
                    friendMark: friendMark,
                  ),
                )
              : null,
        ),
      ),
    );
  }
}

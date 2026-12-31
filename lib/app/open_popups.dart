import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 지금 떠 있는 팝업·바텀시트·메뉴의 수와 열려 있는 채팅창. 팝업은 루트 네비게이터 하나를 지켜본다(`router.dart`).
///
/// 저절로 뜨는 팝업(`request_popups.dart`)이 사용자가 쓰고 있는 팝업·채팅을 끊지 않게 기다리는 데 쓴다.
final openPopupsProvider = Provider<OpenPopups>((ref) {
  final popups = OpenPopups();
  ref.onDispose(popups.count.dispose);
  ref.onDispose(popups.chats.dispose);
  return popups;
});

class OpenPopups extends NavigatorObserver {
  final count = ValueNotifier<int>(0);
  final _open = <Route<dynamic>>{};

  /// 열려 있는 채팅창의 상대 id — 채팅창이 열릴 때 넣고, **다 사라진 뒤** 뺀다(`ChatScreen`).
  /// 그 위에 [프로필 보기]를 열어도 아직 채팅 중이다.
  final chats = ValueNotifier<List<String>>(const []);

  void enterChat(String partnerId) => chats.value = [...chats.value, partnerId];

  void leaveChat(String partnerId) =>
      chats.value = [...chats.value]..remove(partnerId);

  void _add(Route<dynamic>? route) {
    if (route is PopupRoute && _open.add(route)) count.value = _open.length;
  }

  void _drop(Route<dynamic>? route) {
    if (_open.remove(route)) count.value = _open.length;
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _add(route);

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _drop(route);

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _drop(route);

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    _drop(oldRoute);
    _add(newRoute);
  }
}

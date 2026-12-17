import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 지금 떠 있는 팝업·바텀시트·메뉴의 수. 루트 네비게이터 하나를 지켜본다(`router.dart`).
///
/// 저절로 뜨는 팝업이 사용자가 쓰고 있는 팝업 위에 겹치지 않게 기다리는 데 쓴다.
final openPopupsProvider = Provider<OpenPopups>((ref) {
  final popups = OpenPopups();
  ref.onDispose(popups.count.dispose);
  return popups;
});

class OpenPopups extends NavigatorObserver {
  final count = ValueNotifier<int>(0);
  final _open = <Route<dynamic>>{};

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

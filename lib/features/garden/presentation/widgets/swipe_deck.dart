import 'dart:math' as math;

import 'package:flutter/material.dart';

/// 좌우로 끌어 넘기는 카드 묶음 — 맨 앞 카드가 **손가락을 따라 움직이며 기울고**, 뒤에는 다음 카드가 보인다
/// (`수정사항/20261231` <달빛가든>).
///
/// - 덜 끌고 놓으면 제자리로 돌아오고, 충분히 끌거나 빠르게 튕기면 기울어진 채 날아간다.
/// - [onSwiped]는 **놓는 순간** 부른다. 날아가는 카드는 여기서 따로 들고 있으므로
///   다 날아가기를 기다리지 않고 다음 카드를 바로 또 넘길 수 있다.
/// - 부르는 쪽은 [onSwiped]에서 곧바로 [items]의 맨 앞을 빼야 한다.
class SwipeDeck<T> extends StatefulWidget {
  const SwipeDeck({
    super.key,
    required this.items,
    required this.idOf,
    required this.builder,
    required this.onSwiped,
  });

  final List<T> items;
  final String Function(T item) idOf;
  final Widget Function(BuildContext context, T item) builder;
  final ValueChanged<T> onSwiped;

  @override
  State<SwipeDeck<T>> createState() => _SwipeDeckState<T>();
}

class _SwipeDeckState<T> extends State<SwipeDeck<T>> {
  /// 맨 앞 카드가 얼마나 끌렸나 `(카드 id, 0~1)` — 뒤 카드가 그만큼 앞으로 나온다.
  final _pull = ValueNotifier<(String, double)>(('', 0));

  /// 날아가는 중인 카드들. 앞에 있을수록 나중에 넘긴 것(아래에 깔린다).
  final _leaving = <(String, T)>[];

  /// 사람마다 넘긴 횟수 — 날아가는 사이 같은 사람이 다시 와도(볼 사람이 한둘뿐일 때) **새 카드**가 되게.
  final _turns = <String, int>{};

  String _cardId(T item) {
    final id = widget.idOf(item);
    return '$id#${_turns[id] ?? 0}';
  }

  @override
  void dispose() {
    _pull.dispose();
    super.dispose();
  }

  void _swiped(String cardId, T item) {
    setState(() {
      _leaving.insert(0, (cardId, item));
      _turns.update(widget.idOf(item), (n) => n + 1, ifAbsent: () => 1);
    });
    widget.onSwiped(item);
  }

  @override
  Widget build(BuildContext context) {
    final front = widget.items.firstOrNull;
    final back = widget.items.elementAtOrNull(1);
    Widget card(String id, T item, _Role role) => _SwipeCard(
      key: ValueKey(id),
      id: id,
      role: role,
      frontId: front == null ? '' : _cardId(front),
      pull: _pull,
      onSwiped: () => _swiped(id, item),
      onGone: () => setState(() => _leaving.removeWhere((e) => e.$1 == id)),
      child: widget.builder(context, item),
    );
    return Stack(
      fit: StackFit.expand,
      clipBehavior: Clip.none, // 카드가 상자 밖으로 날아간다.
      children: [
        if (back != null) card(_cardId(back), back, _Role.back),
        if (front != null) card(_cardId(front), front, _Role.front),
        for (final (id, item) in _leaving) card(id, item, _Role.leaving),
      ],
    );
  }
}

enum _Role { back, front, leaving }

class _SwipeCard extends StatefulWidget {
  const _SwipeCard({
    super.key,
    required this.id,
    required this.role,
    required this.frontId,
    required this.pull,
    required this.onSwiped,
    required this.onGone,
    required this.child,
  });

  final String id;
  final _Role role;
  final String frontId;
  final ValueNotifier<(String, double)> pull;
  final VoidCallback onSwiped;
  final VoidCallback onGone;
  final Widget child;

  @override
  State<_SwipeCard> createState() => _SwipeCardState();
}

class _SwipeCardState extends State<_SwipeCard> with TickerProviderStateMixin {
  /// 카드 폭만큼 끌렸을 때의 기울기(16도).
  static const _tilt = 16 * math.pi / 180;

  /// 폭의 이만큼 끌고 놓으면 넘어간다.
  static const _far = 0.3;

  /// 이보다 빠르게 튕기면 조금만 끌어도 넘어간다(초당 논리 픽셀).
  static const _flick = 700.0;

  /// 위아래로는 조금만 따라간다 — 다 따라가면 카드가 필터 줄을 덮는다.
  static const _vertical = 0.3;

  /// 뒤에서 기다리는 카드의 크기. 앞 카드의 외곽선 밖으로 삐져나오지 않을 만큼 작다.
  static const _backScale = 0.94;

  final _offset = ValueNotifier(Offset.zero);
  late final AnimationController _move;
  late final AnimationController _lift;
  var _path = Tween(begin: Offset.zero, end: Offset.zero);
  Curve _curve = Curves.linear;

  /// 위쪽을 잡으면 끄는 쪽으로, 아래쪽을 잡으면 반대로 기운다(종이를 끄는 느낌).
  var _side = 1.0;
  var _grab = Offset.zero;
  var _base = Offset.zero;

  /// 이미 넘겼다. 화면이 다시 그려져 [_Role.leaving]이 되기 전에 들어온 손짓은 받지 않는다 —
  /// 받으면 같은 사람을 두 번 넘긴다.
  var _swiped = false;

  /// 카드 폭 — 끌기 시작할 때 잰다(그리는 도중에는 크기를 물을 수 없다).
  var _width = 1.0;

  @override
  void initState() {
    super.initState();
    _move = AnimationController(vsync: this)..addListener(_onMove);
    _lift = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 180),
      value: widget.role == _Role.back ? 0 : 1,
    );
  }

  @override
  void didUpdateWidget(_SwipeCard old) {
    super.didUpdateWidget(old);
    if (old.role == widget.role) return;
    if (widget.role != _Role.leaving) {
      _swiped = false;
      _move.stop();
      _offset.value = Offset.zero;
    }
    if (old.role == _Role.back && widget.role == _Role.front) {
      _lift.value = _pulled(old.frontId);
      _lift.animateTo(1, curve: Curves.easeOut);
    } else {
      _lift.value = widget.role == _Role.back ? 0 : 1;
    }
  }

  @override
  void dispose() {
    _move.dispose();
    _lift.dispose();
    _offset.dispose();
    super.dispose();
  }

  double _pulled(String frontId) =>
      widget.pull.value.$1 == frontId ? widget.pull.value.$2 : 0;

  void _place(Offset offset) {
    _offset.value = offset;
    if (widget.role == _Role.front) {
      final p = (offset.dx.abs() / (_width * _far)).clamp(0.0, 1.0);
      widget.pull.value = (widget.id, p);
    }
  }

  void _onMove() => _place(_path.transform(_curve.transform(_move.value)));

  TickerFuture _run(Offset to, Duration duration, Curve curve) {
    _path = Tween(begin: _offset.value, end: to);
    _curve = curve;
    _move.duration = duration;
    return _move.forward(from: 0);
  }

  void _start(DragStartDetails d) {
    if (_swiped) return;
    // 돌아오는 중에 다시 잡으면 그 자리에서 이어 끈다.
    _move.stop();
    final size = context.size!;
    _width = size.width;
    if (_offset.value == Offset.zero) {
      _side = d.localPosition.dy < size.height / 2 ? 1 : -1;
    }
    _base = _offset.value;
    _grab = d.localPosition;
  }

  void _update(DragUpdateDetails d) {
    if (_swiped) return;
    final moved = d.localPosition - _grab;
    _place(_base + Offset(moved.dx, moved.dy * _vertical));
  }

  void _end(DragEndDetails d) {
    if (_swiped) return;
    final at = _offset.value;
    final speed = d.velocity.pixelsPerSecond.dx;
    final fast = speed.abs() > _flick;
    final sameWay = speed.sign == at.dx.sign;
    // 되돌리려고 반대로 튕긴 것은 멀리 끌었어도 넘기지 않는다.
    final go = fast ? sameWay : at.dx.abs() > _width * _far;
    if (!go || at.dx == 0) return _back();
    _swiped = true;

    final to = Offset(at.dx.sign * _width * 1.5, at.dy * 1.5);
    final ms = (to.dx - at.dx).abs() / math.max(speed.abs(), 1) * 1000;
    _run(
      to,
      Duration(milliseconds: ms.clamp(160, 280).round()),
      Curves.easeOut,
    ).then((_) {
      if (mounted) widget.onGone();
    });
    widget.onSwiped();
  }

  void _back() {
    if (_offset.value == Offset.zero) return;
    _run(
      Offset.zero,
      const Duration(milliseconds: 280),
      Curves.easeOutBack, // 살짝 지나쳤다 멈춘다.
    );
  }

  @override
  Widget build(BuildContext context) {
    final front = widget.role == _Role.front;
    return IgnorePointer(
      ignoring: !front,
      child: ExcludeSemantics(
        excluding: !front,
        // 가로로 끌 때만 받는다 — 탭(다음 장)·버튼·세로 동작은 카드 안의 것이 그대로 가져간다.
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onHorizontalDragStart: _start,
          onHorizontalDragUpdate: _update,
          onHorizontalDragEnd: _end,
          onHorizontalDragCancel: () {
            if (!_move.isAnimating) _back();
          },
          child: AnimatedBuilder(
            animation: Listenable.merge([_offset, _lift, widget.pull]),
            builder: (_, child) {
              final at = _offset.value;
              final lift = widget.role == _Role.back
                  ? _pulled(widget.frontId)
                  : _lift.value;
              final turn = at == Offset.zero
                  ? 0.0
                  : (at.dx / _width).clamp(-1.2, 1.2) * _tilt * _side;
              return Transform.translate(
                offset: at,
                child: Transform.rotate(
                  angle: turn,
                  child: Transform.scale(
                    scale: _backScale + (1 - _backScale) * lift,
                    child: child,
                  ),
                ),
              );
            },
            child: RepaintBoundary(child: widget.child),
          ),
        ),
      ),
    );
  }
}

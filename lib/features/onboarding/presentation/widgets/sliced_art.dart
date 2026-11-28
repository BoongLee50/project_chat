import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../../../shared/widgets/design_canvas.dart';

/// 그림을 **9조각으로 늘여** 바탕에 깐다 — 글이 늘면 칸이 같이 커지는 상자(STEP 6 자기소개, 2026-11-28).
///
/// 모서리는 화면 배율([DesignCanvas.scaleOf])대로 줄고 가운데([slice], 그림 원본 픽셀)만 늘어난다.
/// `centerSlice` + 배율은 단언에 걸려서(함정 #94) `canvas.scale` 뒤 `drawImageNine`으로 그린다 —
/// 채팅창 말풍선(`chat_screen.dart` `_SlicedBubble`)과 같은 방식.
class SlicedArt extends StatefulWidget {
  const SlicedArt({
    super.key,
    required this.asset,
    required this.slice,
    required this.child,
  });

  final String asset;

  /// 늘어나는 가운데 조각(그림 원본 픽셀).
  final Rect slice;
  final Widget child;

  @override
  State<SlicedArt> createState() => _SlicedArtState();
}

class _SlicedArtState extends State<SlicedArt> {
  ImageStream? _stream;
  ImageInfo? _image;
  late final _listener = ImageStreamListener((info, _) {
    if (mounted) setState(() => _image = info);
  });

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _resolve();
  }

  @override
  void didUpdateWidget(covariant SlicedArt oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.asset != widget.asset) _resolve();
  }

  void _resolve() {
    final stream = AssetImage(
      widget.asset,
    ).resolve(createLocalImageConfiguration(context));
    if (stream.key == _stream?.key) return;
    _stream?.removeListener(_listener);
    _stream = stream..addListener(_listener);
  }

  @override
  void dispose() {
    _stream?.removeListener(_listener);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _NinePainter(
        image: _image?.image,
        slice: widget.slice,
        scale: DesignCanvas.scaleOf(context),
      ),
      child: widget.child,
    );
  }
}

class _NinePainter extends CustomPainter {
  const _NinePainter({
    required this.image,
    required this.slice,
    required this.scale,
  });

  final ui.Image? image;
  final Rect slice;
  final double scale;

  @override
  void paint(Canvas canvas, Size size) {
    final img = image;
    if (img == null || scale <= 0) return;
    canvas.save();
    canvas.scale(scale);
    canvas.drawImageNine(
      img,
      slice,
      Rect.fromLTWH(0, 0, size.width / scale, size.height / scale),
      Paint()..filterQuality = FilterQuality.medium,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_NinePainter old) =>
      old.image != image || old.slice != slice || old.scale != scale;
}

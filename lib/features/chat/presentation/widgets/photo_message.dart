import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/design_canvas.dart';
import '../../../../shared/widgets/image_viewer.dart';
import '../../data/models/chat_models.dart';
import 'chat_art.dart';

/// 대화 속 사진 한 장(수정사항 2026-12-24) — 카카오톡처럼 **말풍선 틀 없이** 둥근 사진만. 누르면 크게 본다.
///
/// 자리는 메시지에 실려 온 가로·세로로 미리 잡는다 — 사진이 늦게 와도 대화가 밀리지 않는다.
class ChatPhoto extends StatelessWidget {
  const ChatPhoto({super.key, required this.message, required this.scale});

  final ChatMessage message;
  final double scale;

  /// 화면에 놓을 크기(1080 캔버스). 비율은 지키되 너무 길쭉하면 잘라 보여 준다(원본은 눌러서).
  static Size sizeOf(int? width, int? height) {
    if (width == null || height == null || width <= 0 || height <= 0) {
      return const Size.square(ChatArt.photoMaxWidth);
    }
    final fit = math.min(
      ChatArt.photoMaxWidth / width,
      ChatArt.photoMaxHeight / height,
    );
    return Size(
      math.max(width * fit, ChatArt.photoMin),
      math.max(height * fit, ChatArt.photoMin),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = sizeOf(message.imageWidth, message.imageHeight) * scale;
    final radius = BorderRadius.circular(ChatArt.photoRadius * scale);
    final url = message.imageUrl;
    return Semantics(
      image: true,
      label: L10n.of(context).chatPhoto,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: ChatArt.photoEmpty,
          borderRadius: radius,
        ),
        // 폭이 모자란 화면에서는 비율을 지키며 줄어든다.
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: size.width),
          child: AspectRatio(
            aspectRatio: size.aspectRatio,
            child: url == null
                ? null
                : TappableImage(url: url, borderRadius: radius),
          ),
        ),
      ),
    );
  }
}

/// 보내기 전의 사진 줄(입력줄 바로 위) — 누르면 크게 보고, ✕로 뺀다. 보내는 중에는 도는 표시.
class ChatPhotoStrip extends StatelessWidget {
  const ChatPhotoStrip({
    super.key,
    required this.bytes,
    required this.sending,
    required this.onRemove,
  });

  final Uint8List bytes;
  final bool sending;
  final VoidCallback onRemove;

  void _preview(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(16),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Image.memory(bytes, fit: BoxFit.contain),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final s = DesignCanvas.scaleOf(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(40 * s, 16 * s, 25 * s, 0),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => _preview(context),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(ChatArt.photoRadius * s),
              child: Image.memory(
                bytes,
                width: 150 * s,
                height: 150 * s,
                fit: BoxFit.cover,
              ),
            ),
          ),
          SizedBox(width: 24 * s),
          Expanded(
            child: Text(
              l10n.dailyCommentPhotoAttached,
              style: TextStyle(
                color: ChatArt.timeInk,
                fontSize: ChatArt.timeFont * s,
              ),
            ),
          ),
          if (sending)
            Padding(
              padding: EdgeInsets.all(28 * s),
              child: SizedBox.square(
                dimension: 40 * s,
                child: const CircularProgressIndicator(
                  strokeWidth: 2,
                  color: ChatArt.sloganInk,
                ),
              ),
            )
          else
            Semantics(
              button: true,
              label: l10n.commentsRemoveImage,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onRemove,
                child: ArtImage(ChatArt.photoRemove, width: 96, height: 96),
              ),
            ),
        ],
      ),
    );
  }
}

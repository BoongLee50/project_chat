import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;

/// 서버에 올리는 사진의 JPEG 품질 — 눈으로는 차이가 없고 PNG의 1/5~1/10 크기다.
const jpegQuality = 88;

/// 올릴 때 함께 보내는 종류 — `PhotoCropScreen`이 돌려주는 바이트가 이것이다.
const jpegContentType = 'image/jpeg';

/// 화면에서 편집한 그림을 JPEG로. 플러터 엔진은 PNG로만 내보낼 수 있어 따로 줄인다.
/// 큰 그림이라 화면이 멈추지 않게 다른 일꾼(isolate)에서 한다.
Future<Uint8List?> encodeJpeg(ui.Image image) async {
  final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
  if (data == null) return null;
  return compute(encodeJpegRgba, (
    width: image.width,
    height: image.height,
    rgba: data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
  ));
}

@visibleForTesting
Uint8List encodeJpegRgba(({int width, int height, Uint8List rgba}) src) =>
    img.encodeJpg(
      img.Image.fromBytes(
        width: src.width,
        height: src.height,
        bytes: src.rgba.buffer,
        bytesOffset: src.rgba.offsetInBytes,
        numChannels: 4,
      ),
      quality: jpegQuality,
    );

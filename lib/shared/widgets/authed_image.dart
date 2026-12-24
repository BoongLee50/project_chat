import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme/app_colors.dart';
import '../../core/network/server_image.dart';
import '../../core/providers.dart';

/// 서버 사진(`GET /files?key=...`) 한 장 — 받기·토큰·폰 저장은 [ServerImageLoader]가 한다.
///
/// [fallback]은 **받지 못했을 때** 보인다(받는 동안은 빈 자리).
class AuthedImage extends ConsumerWidget {
  const AuthedImage({
    super.key,
    required this.url,
    this.fit = BoxFit.cover,
    this.fallback,
  });

  final String url;
  final BoxFit fit;
  final Widget? fallback;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Image(
    image: ServerImage(url, ref.watch(serverImageLoaderProvider)),
    fit: fit,
    errorBuilder: (_, _, _) =>
        fallback ?? const ColoredBox(color: AppColors.surface),
  );
}

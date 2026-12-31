import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/design_canvas.dart';
import '../../../../shared/widgets/popup_parts.dart';

/// [프로필 사진 추가] — 아래에서 올라오는 창
/// (`그래픽 소스\로그인 화면\7. 프로필 사진 등록 화면\2. 로그인_사진 업로드 방식 선택`, 2026-11-28).
///
/// 두 줄: [앨범에서 선택하기] · [지금 촬영하기]. 줄 바탕(942×251)·동그란 아이콘·`>`·닫기 `X`는 그림,
/// 제목·설명은 글자다. 고른 쪽을 [ImageSource]로 돌려준다(닫으면 null).
/// 좌표는 시안(창 윗변 y≈1604)에서 창 윗변 기준으로 옮겼다. 줄 **너비**는 시안 그대로 두고, 글자·아이콘·높이는
/// 다른 팝업과 같게 [popupScale]만큼 줄인다(사용자 2026-12-31).
abstract final class PhotoPickSheet {
  static const _dir = 'assets/images/scene_login/step7';
  static const _chevron = 'assets/images/scene_login/terms/icon_preview.png';

  static const _titleInk = Color(0xFF585960);
  static const _rowInk = Color(0xFF1F2328);
  static const _rowSub = Color(0xFF393E45);

  /// [title]을 주면 창 제목만 바꾼다 — 포스트 [포스트 앨범 사진 추가]·[… 교체]가 같은 창을 쓴다
  /// (`그래픽 소스\포스트 화면\사진 추가 방식 선택 화면`, 2026-12-02 — 두 줄·그림은 같다). 없으면 [프로필 사진 추가].
  static Future<ImageSource?> show(BuildContext context, {String? title}) {
    return showModalBottomSheet<ImageSource>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(80 * DesignCanvas.scaleOf(context)),
        ),
      ),
      builder: (ctx) => _Sheet(title: title),
    );
  }
}

class _Sheet extends StatelessWidget {
  const _Sheet({this.title});

  final String? title;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final s = DesignCanvas.scaleOf(context);
    final k = s * popupScale;
    final safeBottom = MediaQuery.paddingOf(context).bottom;

    return SizedBox(
      // 창 윗변(1604) → 둘째 줄 아랫변(2171+251=2422) + 시안 아래 여백(≈120).
      height: (2422 - 1604 + 120) * k + safeBottom,
      child: Stack(
        children: [
          Positioned(
            left: 95 * s,
            top: 74 * k,
            child: Text(
              title ?? l10n.onboardingPhotoSheetTitle,
              style: TextStyle(
                color: PhotoPickSheet._titleInk,
                fontSize: 72 * k,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          Positioned(
            right: (1080 - 871 - 177) * s,
            top: 20 * k,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => Navigator.of(context).pop(),
              child: ArtImage(
                '${PhotoPickSheet._dir}/button_refusal.png',
                width: 177,
                height: 176,
                scale: k,
              ),
            ),
          ),
          _row(
            context,
            s,
            top: 1860 - 1604,
            icon: '${PhotoPickSheet._dir}/icon_porfile_selectalbum.png',
            iconSize: const Size(165, 166),
            title: l10n.onboardingPhotoAlbum,
            sub: l10n.onboardingPhotoAlbumDesc,
            source: ImageSource.gallery,
          ),
          _row(
            context,
            s,
            top: 2171 - 1604,
            icon: '${PhotoPickSheet._dir}/icon_porfile_selectcamera.png',
            iconSize: const Size(161, 166),
            title: l10n.onboardingPhotoCamera,
            sub: l10n.onboardingPhotoCameraDesc,
            source: ImageSource.camera,
          ),
        ],
      ),
    );
  }

  /// 한 줄 — 바탕(65, 942×251) · 아이콘(116) · 제목/설명(323) · `>`(943).
  Widget _row(
    BuildContext context,
    double s, {
    required double top,
    required String icon,
    required Size iconSize,
    required String title,
    required String sub,
    required ImageSource source,
  }) {
    final k = s * popupScale;
    return Positioned(
      left: 65 * s,
      top: top * k,
      width: 942 * s,
      height: 251 * k,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => Navigator.of(context).pop(source),
        child: Stack(
          children: [
            ArtImage(
              '${PhotoPickSheet._dir}/button_profile_selectphoto.png',
              width: 942,
              height: 251 * popupScale,
              fit: BoxFit.fill,
            ),
            Positioned(
              left: (116 - 65) * k,
              top: 0,
              bottom: 0,
              child: Center(
                child: ArtImage(
                  icon,
                  width: iconSize.width,
                  height: iconSize.height,
                  scale: k,
                ),
              ),
            ),
            Positioned(
              left: (323 - 65) * k,
              right: 110 * s,
              top: 0,
              bottom: 0,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      title,
                      maxLines: 1,
                      style: TextStyle(
                        color: PhotoPickSheet._rowInk,
                        fontSize: 58 * k,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  SizedBox(height: 10 * k),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      sub,
                      maxLines: 1,
                      style: TextStyle(
                        color: PhotoPickSheet._rowSub,
                        fontSize: 44 * k,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              left: (943 - 65) * s,
              top: 0,
              bottom: 0,
              child: Center(
                child: ArtImage(
                  PhotoPickSheet._chevron,
                  width: 40,
                  height: 67,
                  scale: k,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

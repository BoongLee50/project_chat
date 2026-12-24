import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/util/jpeg.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/confirm_dialog.dart';
import '../../../../shared/widgets/design_canvas.dart';

/// [사진 수정하기] — 고른 사진에서 **원하는 부분을 확대·이동해 맞춘 뒤 그 부분만 저장**한다
/// (`그래픽 소스\로그인 화면\7. 프로필 사진 등록 화면\3. 로그인_사진 편집`, 2026-11-28).
///
/// 흔한 "자르기 틀" 방식(사용자 2026-11-28): 틀(2:3, 테두리 그림 `frame_profile_photoediting` + 코드로 그린 3×3 흰 기준선)은 가만히 있고
/// 사진을 한 손가락으로 끌어 옮기고 두 손가락으로 벌려 키운다. 사진은 언제나 **틀을 빈틈없이 덮는다**
/// (그보다 작게 줄거나 틀 밖으로 빠지지 않는다). [완료]를 누르면 틀 안에 보이는 부분만 잘라
/// 2:3 JPEG(가로 최대 1080)로 돌려준다. `<`는 아무것도 돌려주지 않는다(null).
///
/// **얼굴 사진**([face], 프로필 메인의 동그라미 — `프로필 화면. 프로필_얼굴 사진 편집 화면`, 2026-12-07)은 같은 틀 위에
/// 3×3 선 대신 **동그라미 + 십자 안내**(`frame_profile_facephotoediting`, 601×601)를 얹고, 동그라미에 든 부분만
/// **정사각형** JPEG로 잘라 돌려준다(그리는 쪽이 동그랗게 자른다).
///
/// [confirmLeave](프로필 얼굴·프로필 사진 편집, 기획서 261207 8-2·8-4)면 `<`·뒤로를 눌렀을 때
/// 하단 **[사진 등록] 확인 팝업**을 띄운다 — [네]면 지금 틀대로 등록하고, [아니요]면 버리고 나간다
/// (포스트 앨범 [앨범 등록] 팝업과 같은 짜임). 온보딩 STEP 7·포스트 앨범은 기획에 없어 그냥 나간다.
///
/// 화면 높이가 시안(2640)보다 짧으면 **틀이 줄어든다**(위 머리 · 아래 안내·버튼은 그대로) — 스크롤하지 않는다.
class PhotoCropScreen extends StatefulWidget {
  const PhotoCropScreen({
    super.key,
    required this.bytes,
    this.face = false,
    this.confirmLeave = false,
  });

  /// 고른 사진(원본 바이트).
  final Uint8List bytes;

  /// 얼굴 사진(동그라미 안내 · 정사각형 저장)인가.
  final bool face;

  /// 저장하지 않고 나갈 때 [사진 등록] 확인 팝업을 띄우는가(프로필 편집).
  final bool confirmLeave;

  /// 띄우고, 잘라 낸 JPEG([jpegContentType])를 받는다(취소면 null). 예전엔 PNG라 한 장이 1~3MB였다(2026-12-24).
  static Future<Uint8List?> open(
    BuildContext context,
    Uint8List bytes, {
    bool face = false,
    bool confirmLeave = false,
  }) => Navigator.of(context).push<Uint8List>(
    MaterialPageRoute(
      builder: (_) =>
          PhotoCropScreen(bytes: bytes, face: face, confirmLeave: confirmLeave),
      fullscreenDialog: true,
    ),
  );

  /// 얼굴 동그라미의 지름 — 틀 폭에 대한 비율(시안 601 / 1022).
  static const double faceRatio = 601 / 1022;

  @override
  State<PhotoCropScreen> createState() => _PhotoCropScreenState();
}

class _PhotoCropScreenState extends State<PhotoCropScreen> {
  static const _dir = 'assets/images/scene_login/step7';

  /// 틀 비율(시안 1022×1534 = 2:3).
  static const double _aspect = 1022 / 1534;

  /// 사람이 키울 수 있는 최대 배율(틀을 딱 덮는 크기 기준).
  static const double _maxZoom = 5;

  /// 저장 그림의 최대 가로(px) — 미리 보기 큰 칸(1014)보다 조금 크게.
  static const int _outWidth = 1080;

  /// 얼굴 사진의 최대 한 변(px) — 메인 동그라미(398)의 두 배쯤.
  static const int _faceOut = 800;

  static const _titleInk = Color(0xFF585960);
  static const _guideInk = Color(0xFF4F5258);

  ui.Image? _image;
  bool _failed = false;
  bool _saving = false;

  /// 팝업을 거쳐 나가는 중 — 이때는 뒤로를 막지 않는다.
  bool _leaving = false;

  /// `<`·뒤로 — [confirmLeave]면 [사진 등록] 팝업. [네]면 등록하고 닫고, [아니요]면 버리고 닫는다.
  Future<void> _onBack() async {
    if (_saving) return;
    if (!widget.confirmLeave || _image == null) {
      _leave();
      return;
    }
    final l10n = L10n.of(context);
    final ok = await ConfirmDialog.show(
      context,
      l10n.profilePhotoConfirm,
      title: l10n.profilePhotoConfirmTitle,
    );
    if (!mounted) return;
    if (ok) {
      await _register();
      return;
    }
    _leave();
  }

  void _leave() {
    _leaving = true;
    Navigator.of(context).pop();
  }

  /// 틀 크기(논리 px) — 그려 보고 정한다.
  Size _frame = Size.zero;

  /// 사람이 정한 배율(1 = 틀을 딱 덮는 크기)과 사진 왼쪽 위 위치(틀 기준, 0 이하).
  double _zoom = 1;
  Offset _offset = Offset.zero;

  // 제스처 시작 값.
  double _startZoom = 1;
  Offset _startOffset = Offset.zero;
  Offset _startFocal = Offset.zero;

  @override
  void initState() {
    super.initState();
    _decode();
  }

  Future<void> _decode() async {
    try {
      final codec = await ui.instantiateImageCodec(widget.bytes);
      final frame = await codec.getNextFrame();
      if (!mounted) return;
      setState(() => _image = frame.image);
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  @override
  void dispose() {
    _image?.dispose();
    super.dispose();
  }

  /// 틀을 딱 덮는 배율(사진 px → 논리 px).
  double get _coverScale {
    final img = _image!;
    final sx = _frame.width / img.width;
    final sy = _frame.height / img.height;
    return sx > sy ? sx : sy;
  }

  Size get _shown {
    final k = _coverScale * _zoom;
    return Size(_image!.width * k, _image!.height * k);
  }

  /// 사진이 틀을 덮도록 위치를 묶는다.
  Offset _clamp(Offset o) {
    final shown = _shown;
    final minX = _frame.width - shown.width;
    final minY = _frame.height - shown.height;
    return Offset(o.dx.clamp(minX, 0.0), o.dy.clamp(minY, 0.0));
  }

  /// 사진을 처음 가운데에 놓았는가.
  bool _placed = false;

  /// 틀 크기를 받아 둔다 — 사진이 준비된 뒤 처음이면 가운데로, 틀이 바뀌면 다시 덮도록 묶는다.
  /// (그리는 중에 불리므로 setState하지 않는다 — 값만 고친다.)
  void _setFrame(Size frame) {
    final changed = frame != _frame;
    _frame = frame;
    if (_image == null) return;
    if (!_placed) {
      final shown = _shown;
      _offset = Offset(
        (frame.width - shown.width) / 2,
        (frame.height - shown.height) / 2,
      );
      _placed = true;
    } else if (changed) {
      _offset = _clamp(_offset);
    }
  }

  void _onScaleStart(ScaleStartDetails d) {
    _startZoom = _zoom;
    _startOffset = _offset;
    _startFocal = d.localFocalPoint;
  }

  void _onScaleUpdate(ScaleUpdateDetails d) {
    if (_image == null) return;
    setState(() {
      _zoom = (_startZoom * d.scale).clamp(1.0, _maxZoom);
      final ratio = _zoom / _startZoom;
      // 손가락 가운데 아래의 사진 점이 손가락을 따라가게.
      _offset = _clamp(
        d.localFocalPoint - (_startFocal - _startOffset) * ratio,
      );
    });
  }

  Future<void> _register() async {
    final img = _image;
    if (img == null || _saving || _frame == Size.zero) return;
    setState(() => _saving = true);
    final k = _coverScale * _zoom;
    final whole = Rect.fromLTWH(
      -_offset.dx / k,
      -_offset.dy / k,
      _frame.width / k,
      _frame.height / k,
    );
    // 얼굴은 틀 가운데 동그라미에 외접하는 정사각형만.
    final src = widget.face
        ? Rect.fromCenter(
            center: whole.center,
            width: whole.width * PhotoCropScreen.faceRatio,
            height: whole.width * PhotoCropScreen.faceRatio,
          )
        : whole;
    final limit = widget.face ? _faceOut : _outWidth;
    final outW = src.width < limit ? src.width.round() : limit;
    final outH = widget.face ? outW : (outW / _aspect).round();

    final recorder = ui.PictureRecorder();
    Canvas(recorder).drawImageRect(
      img,
      src,
      Rect.fromLTWH(0, 0, outW.toDouble(), outH.toDouble()),
      Paint()..filterQuality = FilterQuality.high,
    );
    final picture = recorder.endRecording();
    final out = await picture.toImage(outW, outH);
    final jpeg = await encodeJpeg(out);
    picture.dispose();
    out.dispose();
    if (!mounted) return;
    if (jpeg == null) {
      setState(() => _saving = false);
      return;
    }
    _leaving = true;
    Navigator.of(context).pop(jpeg);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final s = DesignCanvas.scaleOf(context);
    final safeTop = MediaQuery.paddingOf(context).top;
    final safeBottom = MediaQuery.paddingOf(context).bottom;
    // 시안의 [완료] 아랫변(2295+139=2434) → 캔버스 아랫변(2640).
    final bottomGap = (206 * s).clamp(safeBottom + 12, double.infinity);

    return PopScope(
      // 휴대폰 뒤로도 `<`와 같은 길(팝업)로 — 팝업을 거쳐 나갈 때만 그냥 닫힌다.
      canPop: !widget.confirmLeave || _leaving,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _onBack();
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.dark,
        child: Scaffold(
          backgroundColor: Colors.white,
          body: Column(
            children: [
              // 머리 — `<`(65,94) · 제목(가운데, 128). 상태바는 시안 위쪽 빈칸 안에 들어간다.
              SizedBox(
                height: (230 * s).clamp(safeTop + 120 * s, double.infinity),
                child: Stack(
                  children: [
                    Positioned(
                      left: 45 * s,
                      bottom: 25 * s,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: _onBack,
                        child: Padding(
                          padding: EdgeInsets.all(20 * s),
                          child: const ArtImage(
                            'assets/images/scene_profile/preview/button_previewback.png',
                            width: 60,
                            height: 101,
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      left: 160 * s,
                      right: 160 * s,
                      bottom: 40 * s,
                      child: Center(
                        child: Text(
                          l10n.onboardingPhotoEditTitle,
                          maxLines: 1,
                          style: TextStyle(
                            color: _titleInk,
                            fontSize: 80 * s,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 40 * s),
              // 틀 — 남는 높이에 맞춰 2:3을 지키며 줄어든다(폭은 최대 1022).
              Expanded(
                child: Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: 1022 * s),
                    child: AspectRatio(
                      aspectRatio: _aspect,
                      child: LayoutBuilder(
                        builder: (context, box) {
                          _setFrame(box.biggest);
                          return _cropArea(l10n, s);
                        },
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(height: 40 * s),
              // 안내 — 그림(손 두 개, 791×221) + 글자 두 묶음.
              const ArtImage(
                '$_dir/icon_porfile_photoedit.png',
                width: 791,
                height: 221,
              ),
              SizedBox(height: 30 * s),
              SizedBox(
                width: 791 * s,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final text in [
                      l10n.onboardingPhotoEditDrag,
                      l10n.onboardingPhotoEditPinch,
                    ])
                      Expanded(
                        child: Text(
                          text,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: _guideInk,
                            fontSize: 52 * s,
                            fontWeight: FontWeight.w700,
                            height: 1.2,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              SizedBox(height: 60 * s),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _register,
                child: Opacity(
                  opacity: _image == null || _saving ? 0.5 : 1,
                  // [완료](2026-12-02 판부터 — 예전 [등록하기]를 바꿨다). 프로필 편집 화면들과 같은 그림.
                  child: const ArtImage(
                    '$_dir/button_finish.png',
                    width: 808,
                    height: 139,
                  ),
                ),
              ),
              SizedBox(height: bottomGap),
            ],
          ),
        ),
      ),
    );
  }

  Widget _cropArea(L10n l10n, double s) {
    final img = _image;
    final radius = BorderRadius.circular(30 * s);
    if (img == null) {
      return DecoratedBox(
        decoration: BoxDecoration(
          color: const Color(0xFFF1F1F3),
          borderRadius: radius,
        ),
        child: Center(
          child: _failed
              ? Text(
                  l10n.onboardingPhotoLoadFailed,
                  style: TextStyle(color: _guideInk, fontSize: 44 * s),
                )
              : const CircularProgressIndicator(),
        ),
      );
    }
    final shown = _shown;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onScaleStart: _onScaleStart,
      onScaleUpdate: _onScaleUpdate,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ClipRRect(
            borderRadius: radius,
            child: Stack(
              children: [
                Positioned(
                  left: _offset.dx,
                  top: _offset.dy,
                  width: shown.width,
                  height: shown.height,
                  child: RawImage(
                    image: img,
                    fit: BoxFit.fill,
                    filterQuality: FilterQuality.medium,
                  ),
                ),
              ],
            ),
          ),
          // 3×3 기준선 — 틀 그림에는 테두리만 있고 선은 시안 화면에만 있다(2026-11-28 사용자 요청).
          // 시안 실측: 굵기 2 · 흰색 75%. 얼굴 사진은 선 대신 동그라미 + 십자 그림.
          if (widget.face)
            IgnorePointer(
              child: Center(
                child: FractionallySizedBox(
                  widthFactor: PhotoCropScreen.faceRatio,
                  child: const AspectRatio(
                    aspectRatio: 1,
                    child: Image(
                      image: AssetImage(
                        'assets/images/scene_profile/face_edit/frame_profile_facephotoediting.png',
                      ),
                      fit: BoxFit.fill,
                    ),
                  ),
                ),
              ),
            )
          else
            IgnorePointer(
              child: CustomPaint(painter: _GridPainter(strokeWidth: 2 * s)),
            ),
          // 틀 그림(회색 둥근 테두리) — 틀 크기에 맞춰 늘인다.
          IgnorePointer(
            child: Image.asset(
              '$_dir/frame_profile_photoediting.png',
              fit: BoxFit.fill,
            ),
          ),
          if (_saving)
            const ColoredBox(
              color: Color(0x33FFFFFF),
              child: Center(child: CircularProgressIndicator()),
            ),
        ],
      ),
    );
  }
}

/// 자르기 틀의 3×3 기준선(가로 둘 · 세로 둘).
class _GridPainter extends CustomPainter {
  const _GridPainter({required this.strokeWidth});

  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xBFFFFFFF)
      ..strokeWidth = strokeWidth;
    for (var i = 1; i < 3; i++) {
      final x = size.width * i / 3;
      final y = size.height * i / 3;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(_GridPainter old) => old.strokeWidth != strokeWidth;
}

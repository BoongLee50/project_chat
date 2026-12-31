import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/error/api_exception.dart';
import '../../../../core/error/error_messages.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/authed_image.dart';
import '../../../../shared/widgets/confirm_dialog.dart';
import '../../../../shared/widgets/design_canvas.dart';
import '../../../onboarding/presentation/widgets/photo_crop_screen.dart';
import '../../../onboarding/presentation/widgets/photo_pick_sheet.dart';
import '../../data/models/my_post.dart';
import '../providers/post_provider.dart';
import '../widgets/post_album_art.dart';

/// 사진을 고르고([사진 선택] 창) [사진 편집]에서 맞춘 PNG를 돌려준다. 취소면 null.
///
/// 포스트 메인의 [촬영]과 [포스트 앨범 관리]의 `+`·칸 누르기가 같은 길을 탄다
/// (기획서 261207 3-1 — "로그인 STEP 7 방식"). 창·편집 화면은 온보딩 것을 그대로 쓴다.
Future<Uint8List?> pickAndCropPostPhoto(
  BuildContext context, {
  required String sheetTitle,
}) async {
  final source = await PhotoPickSheet.show(context, title: sheetTitle);
  if (source == null || !context.mounted) return null;
  final file = await ImagePicker().pickImage(
    source: source,
    // 너무 큰 원본은 줄여서 받는다(편집 화면 메모리). 자를 때 다시 1080 폭으로 맞춘다.
    maxWidth: 2400,
    maxHeight: 2400,
    imageQuality: 92,
  );
  if (file == null || !context.mounted) return null;
  final bytes = await file.readAsBytes();
  if (!context.mounted) return null;
  return PhotoCropScreen.open(context, bytes);
}

/// [포스트 앨범 관리] — 기획서 261207 3-1 · 그래픽 `포스트 화면\포스트 앨범 화면`(2026-12-02).
///
/// - 3×3 칸. **꾹 눌러 끌면 순서가 바뀌고, 1번 칸이 곧 메인(TOP)**이다. 끄는 동안 다른 사진이 자리를 비켜 준다.
///   TOP 표와 자물쇠는 사진이 아니라 **칸**에 붙는다(끌어도 제자리)
/// - X = 지우기([사진 삭제] 팝업) · 사진 칸 누르기 = 교체 · 빈 칸 `+` = 추가 — 추가·교체는 [사진 선택] → [사진 편집]
/// - 등록은 무료·유료 모두 9장. 무료는 앞 두 칸만 남에게 보이고 그 뒤 칸에는 자물쇠 — 옮기고 바꿀 수 있다
///   (기획서 261207 12-12 다시 저장 3-1)
/// - **[등록하기]를 눌러야 실제로 반영**된다. [등록하기]·[나가기] 때 [앨범 등록] 팝업
/// - 지우거나 바꾼 장수만큼 삭제 하루 3회에서 깐다(사용자 2026-12-07) — 모자라면 그 자리에서 이유를 말한다
///
/// 🚨 고정 화면이라 스크롤하지 않는다 — 화면이 짧으면 칸이 줄어든다.
class PostAlbumScreen extends ConsumerStatefulWidget {
  const PostAlbumScreen({super.key, required this.post});

  /// 화면을 연 순간의 내 포스트. 이 상태를 기준으로 무엇이 바뀌었는지 센다.
  final MyPost post;

  static Route<void> route(MyPost post) =>
      MaterialPageRoute(builder: (_) => PostAlbumScreen(post: post));

  @override
  ConsumerState<PostAlbumScreen> createState() => _PostAlbumScreenState();
}

/// 한 칸 — 남겨 둔 기존 사진([id]·[url]) 또는 새로 고른 사진([bytes]).
class _Slot {
  const _Slot.existing(String this.id, String this.url) : bytes = null;
  const _Slot.fresh(Uint8List this.bytes) : id = null, url = null;

  final String? id;
  final String? url;
  final Uint8List? bytes;
}

class _PostAlbumScreenState extends ConsumerState<PostAlbumScreen> {
  late final List<String> _originalOrder = [
    for (final p in widget.post.photos) p.id,
  ];
  late final List<_Slot> _slots = [
    for (final p in widget.post.photos) _Slot.existing(p.id, p.url),
  ];

  bool _saving = false;

  /// 나가기 확인을 이미 거쳤다(PopScope가 다시 막지 않게).
  bool _leaving = false;

  /// 이만큼 누르고 있으면 집힌다(수정사항 20261231 — 기본 0.5초는 길어서 "안 된다"로 보였다).
  static const _pickUpDelay = Duration(milliseconds: 200);

  /// 집히기 전에 손끝이 흔들려도 되는 거리(dp). 폰의 기본값은 **8**이라 조금만 흔들려도 끌기가 취소됐다
  /// (시험 환경은 18이라 드러나지 않는다). 이 화면은 스크롤이 없어 넓혀도 헷갈릴 동작이 없다.
  static const _pickUpSlop = 30.0;

  /// 집혔어도 움직이지 않고 이 안에 떼면 **누르기(교체)**로 본다 — 느리게 톡 누르는 사람의 누르기를 뺏지 않는다.
  /// [_pickUpDelay]와 합쳐 0.5초 = 예전에 누르기로 쳐 주던 시간.
  static const _slowTapWindow = Duration(milliseconds: 300);

  static const _slideTime = Duration(milliseconds: 180);

  final _gridKey = GlobalKey();

  /// 끌고 있는 사진과, 지금 놓으면 들어갈 칸. [_slots]는 놓을 때만 바뀐다.
  _Slot? _dragged;
  int _dragTo = 0;

  /// 집힌 뒤 손끝이 움직인 거리.
  Offset _dragBy = Offset.zero;
  Timer? _slowTap;

  MyPost get _post => widget.post;

  /// 칸 수 상한 — 등록 한도(무료·유료 모두 9). 설정이 줄어 이미 더 많으면 그 장수까지(교체만).
  int get _cap => math.max(_post.maxPhotos, _originalOrder.length);

  /// 지금까지 빠진(지움·교체) 기존 사진 수 — 등록하면 이만큼 삭제 횟수를 쓴다.
  int get _removedCount =>
      _originalOrder.where((id) => !_slots.any((s) => s.id == id)).length;

  bool get _dirty {
    if (_slots.length != _originalOrder.length) return true;
    for (var i = 0; i < _slots.length; i++) {
      if (_slots[i].id != _originalOrder[i]) return true;
    }
    return false;
  }

  /// 남에게 보이는 장수를 넘는 칸 — 자물쇠(서버 `PostPhotoVisibility`와 같은 규칙: 앞에서 [MyPost.publicPhotos]만큼 공개).
  bool _isLocked(int i) => i >= _post.publicPhotos;

  Future<void> _notice(String message) => ConfirmDialog.notice(context, message);

  void _explain(String code, int count) => _notice(
    errorMessage(
      L10n.of(context),
      ApiException(message: '', code: code, field: '$count'),
    ),
  );

  /// 기존 사진을 하나 더 빼도 되는가 — 안 되면 이유를 말하고 false.
  bool _mayRemove(_Slot slot) {
    if (slot.id == null) return true; // 이번에 새로 넣은 사진은 횟수와 상관없다
    if (_removedCount + 1 <= _post.replaceRemaining) return true;
    _explain(
      _post.isFree ? 'POST_REPLACE_FREE_LIMIT' : 'POST_REPLACE_LIMIT',
      _post.replaceLimit,
    );
    return false;
  }

  @override
  void dispose() {
    _slowTap?.cancel();
    super.dispose();
  }

  /// 저장 중이거나 사진을 끄는 중 — 둘째 손가락이 다른 것을 누르지 못하게.
  bool get _locked => _saving || _dragged != null;

  Future<void> _add() async {
    if (_locked) return;
    if (_slots.length >= _cap) {
      _explain('POST_PHOTO_LIMIT', _post.maxPhotos);
      return;
    }
    final bytes = await pickAndCropPostPhoto(
      context,
      sheetTitle: L10n.of(context).homeAlbumSheetAdd,
    );
    if (bytes == null || !mounted) return;
    setState(() => _slots.add(_Slot.fresh(bytes)));
  }

  Future<void> _replace(int i) async {
    if (_locked || !_mayRemove(_slots[i])) return;
    final bytes = await pickAndCropPostPhoto(
      context,
      sheetTitle: L10n.of(context).homeAlbumSheetReplace,
    );
    if (bytes == null || !mounted) return;
    setState(() => _slots[i] = _Slot.fresh(bytes));
  }

  Future<void> _remove(int i) async {
    if (_locked || !_mayRemove(_slots[i])) return;
    final l10n = L10n.of(context);
    final ok = await ConfirmDialog.show(
      context,
      l10n.homeDeletePhotoConfirm,
      title: l10n.homeDeletePhotoTitle,
    );
    if (!ok || !mounted) return;
    setState(() => _slots.removeAt(i));
  }

  /// 화면에 보이는 순서 — 끄는 동안에는 끌던 사진을 [_dragTo]에 넣어 본 모습(사이 칸들은 한 칸씩 밀린다).
  List<_Slot> get _shown {
    final dragged = _dragged;
    if (dragged == null) return _slots;
    return [..._slots]
      ..remove(dragged)
      ..insert(_dragTo, dragged);
  }

  void _onPickUp(_Slot slot) {
    Feedback.forLongPress(context);
    _slowTap?.cancel();
    _slowTap = Timer(_slowTapWindow, () {});
    setState(() {
      _dragged = slot;
      _dragTo = _slots.indexOf(slot);
      _dragBy = Offset.zero;
    });
  }

  void _onDragMove(DragUpdateDetails details, double k) {
    final dragged = _dragged;
    if (dragged == null) return;
    // 움직였으면 더는 누르기가 아니다.
    _dragBy += details.delta;
    if (_dragBy.distance > kTouchSlop) _slowTap?.cancel();
    // 격자 밖이면 제자리, 사진이 없는 칸이면 맨 뒤.
    final cell = _cellAt(details.globalPosition, k);
    final to = cell == null
        ? _slots.indexOf(dragged)
        : math.min(cell, _slots.length - 1);
    if (to != _dragTo) setState(() => _dragTo = to);
  }

  void _onDrop() {
    final dragged = _dragged;
    if (dragged == null) return;
    final slowTap = _slowTap?.isActive ?? false;
    _slowTap?.cancel();
    final order = _shown;
    setState(() {
      _slots.setAll(0, order);
      _dragged = null;
    });
    if (slowTap) _replace(_slots.indexOf(dragged));
  }

  /// 손끝이 있는 칸(0~8). 칸 사이 틈은 가까운 칸으로 치고, 격자 밖이면 null.
  int? _cellAt(Offset global, double k) {
    final box = _gridKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null) return null;
    final at = box.globalToLocal(global) / k;
    const gapX = PostAlbumArt.gapX, gapY = PostAlbumArt.gapY;
    final col = ((at.dx + gapX / 2) / (PostAlbumArt.cellSize.width + gapX)).floor();
    final row = ((at.dy + gapY / 2) / (PostAlbumArt.cellSize.height + gapY)).floor();
    if (col < 0 || col > 2 || row < 0 || row > 2) return null;
    return row * 3 + col;
  }

  /// 등록. 성공하면 true.
  Future<bool> _save() async {
    setState(() => _saving = true);
    final error = await ref
        .read(myPostProvider.notifier)
        .saveAlbum([for (final s in _slots) s.id ?? s.bytes!]);
    if (!mounted) return false;
    setState(() => _saving = false);
    final l10n = L10n.of(context);
    // 닫힐 때까지 기다린다 — 부른 쪽이 이어서 화면을 닫는다.
    await _notice(error == null ? l10n.homeAlbumSaved : errorMessage(l10n, error));
    return error == null;
  }

  /// 답하지 않고 닫으면(바깥 누름·뒤로 가기) null.
  Future<bool?> _confirmRegister() {
    final l10n = L10n.of(context);
    return ConfirmDialog.ask(
      context,
      l10n.homeAlbumConfirm,
      title: l10n.homeAlbumConfirmTitle,
    );
  }

  /// [등록하기] — [네]면 등록하고 닫는다, [아니요]면 화면에 남는다.
  Future<void> _onRegister() async {
    if (_locked) return;
    if (!_dirty) {
      _leave();
      return;
    }
    if (await _confirmRegister() != true || !mounted) return;
    if (await _save()) _leave();
  }

  /// `<`·뒤로 — 바뀐 게 있으면 [앨범 등록] 팝업. [네]면 등록하고 닫고, [아니요]면 버리고 닫는다.
  /// 팝업 바깥을 누르면 **화면에 남는다** — 실수로 눌러 바꾼 순서가 사라지지 않게(사용자 2026-12-31).
  Future<void> _onBack() async {
    if (_locked) return;
    if (!_dirty) {
      _leave();
      return;
    }
    final ok = await _confirmRegister();
    if (ok == null || !mounted) return;
    if (ok && !await _save()) return; // 등록이 막혔으면 남아서 이유를 보게 한다
    _leave();
  }

  void _leave() {
    _leaving = true;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final s = DesignCanvas.scaleOf(context);
    final safeTop = MediaQuery.paddingOf(context).top;
    final safeBottom = MediaQuery.paddingOf(context).bottom;
    // 시안 [등록하기] 아랫변(2374+139=2513) → 캔버스 아랫변(2640).
    final bottomGap = (127 * s).clamp(safeBottom + 12, double.infinity);

    final guideStyle = TextStyle(
      color: PostAlbumArt.guideInk,
      fontSize: 46 * s,
      height: 1.15,
    );

    return PopScope(
      canPop: (!_dirty && _dragged == null) || _leaving,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _onBack();
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.dark,
        child: Scaffold(
          backgroundColor: Colors.white,
          body: Stack(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 머리 — `<`(66,94) · 제목 「포스트 앨범」(가운데). [사진 편집] 화면과 같은 짜임.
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
                                PostAlbumArt.back,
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
                              l10n.homeAlbumTitle,
                              maxLines: 1,
                              style: TextStyle(
                                color: PostAlbumArt.titleInk,
                                fontSize: 80 * s,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  // 안내 두 묶음 — 시안 (66, 343) · (66, 504).
                  Padding(
                    padding: EdgeInsets.fromLTRB(67 * s, 110 * s, 40 * s, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l10n.homeAlbumGuideOrder, style: guideStyle),
                        SizedBox(height: 50 * s),
                        Text(l10n.homeAlbumGuideLock, style: guideStyle),
                      ],
                    ),
                  ),
                  SizedBox(height: 90 * s),
                  // 3×3 — 남은 높이에 맞춰 줄어든다(넓어지지는 않는다).
                  Expanded(child: _grid(s)),
                  SizedBox(height: 40 * s),
                  // 「등록 사진  n/9」 — 오른쪽 끝을 칸 오른쪽(1042)에 맞춘다.
                  Padding(
                    padding: EdgeInsets.only(right: 70 * s),
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: Text(
                        l10n.homeAlbumCount(_slots.length, _cap),
                        style: TextStyle(
                          color: PostAlbumArt.guideInk,
                          fontSize: 56 * s,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 80 * s),
                  Center(child: _registerButton(l10n, s)),
                  SizedBox(height: bottomGap),
                ],
              ),
              if (_saving)
                const Positioned.fill(
                  child: ColoredBox(
                    color: Color(0x55000000),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _registerButton(L10n l10n, double s) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _onRegister,
      child: Container(
        width: PostAlbumArt.registerSize.width * s,
        height: PostAlbumArt.registerSize.height * s,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: PostAlbumArt.registerFill,
          borderRadius: BorderRadius.circular(
            PostAlbumArt.registerSize.height * s / 2,
          ),
        ),
        child: Text(
          l10n.homeAlbumRegister,
          style: TextStyle(
            color: Colors.white,
            fontSize: 68 * s,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }

  Widget _grid(double s) {
    const cell = PostAlbumArt.cellSize;
    final gridW = cell.width * 3 + PostAlbumArt.gapX * 2;
    final gridH = cell.height * 3 + PostAlbumArt.gapY * 2;

    return LayoutBuilder(
      builder: (context, box) {
        // 화면 폭 배율 s에서, 높이가 모자라면 더 줄인다.
        final k = math.min(s, box.maxHeight / gridH);
        final shown = _shown;
        Offset at(int i) => Offset(
          (i % 3) * (cell.width + PostAlbumArt.gapX) * k,
          (i ~/ 3) * (cell.height + PostAlbumArt.gapY) * k,
        );
        Widget fixed(int i, Widget child) => Positioned(
          left: at(i).dx,
          top: at(i).dy,
          width: cell.width * k,
          height: cell.height * k,
          child: child,
        );
        return Center(
          child: SizedBox(
            key: _gridKey,
            width: gridW * k,
            height: gridH * k,
            // 세 겹 — 칸 바닥(빈 칸·놓을 자리) · 사진(밀려나며 움직임) · 칸 표시(TOP·자물쇠, 움직이지 않음).
            child: Stack(
              children: [
                for (var i = _slots.length; i < 9; i++) fixed(i, _emptyCell(k)),
                if (_dragged != null) fixed(_dragTo, _hole(k)),
                // 사진의 순서([_slots])대로 만들고 자리만 옮긴다 — 끄는 동안 위젯이 다시 만들어지면 끌기가 끊긴다.
                for (final slot in _slots)
                  AnimatedPositioned(
                    key: ObjectKey(slot),
                    duration: _slideTime,
                    curve: Curves.easeOut,
                    left: at(shown.indexOf(slot)).dx,
                    top: at(shown.indexOf(slot)).dy,
                    width: cell.width * k,
                    height: cell.height * k,
                    child: _photoCell(slot, k),
                  ),
                for (var i = 0; i < math.min(_slots.length, 9); i++)
                  if (_badge(i, k) case final badge?)
                    fixed(i, IgnorePointer(child: badge)),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _emptyCell(double k) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _add,
      child: ArtImage(
        PostAlbumArt.emptyCell,
        width: PostAlbumArt.cellSize.width,
        height: PostAlbumArt.cellSize.height,
        scale: k,
      ),
    );
  }

  /// 끄는 동안 비어 보이는 자리 — 놓으면 여기로 들어간다.
  Widget _hole(double k) {
    return DecoratedBox(
      key: const ValueKey('album-hole'),
      decoration: BoxDecoration(
        color: PostAlbumArt.holeFill,
        border: Border.all(color: PostAlbumArt.titleInk, width: 6 * k),
        borderRadius: BorderRadius.circular(PostAlbumArt.cellRadius * k),
      ),
    );
  }

  /// 칸에 붙는 표시 — 1번은 TOP, 남에게 안 보이는 칸은 자물쇠.
  Widget? _badge(int i, double k) {
    final Widget mark;
    if (i == 0) {
      mark = ArtImage(
        PostAlbumArt.topTag,
        width: PostAlbumArt.topTagSize.width,
        height: PostAlbumArt.topTagSize.height,
        scale: k,
      );
    } else if (_isLocked(i)) {
      mark = Semantics(
        label: L10n.of(context).errorPostPhotoLocked,
        child: ArtImage(
          PostAlbumArt.lock,
          width: PostAlbumArt.lockSize.width,
          height: PostAlbumArt.lockSize.height,
          scale: k,
        ),
      );
    } else {
      return null;
    }
    return Align(
      alignment: Alignment.topLeft,
      child: Padding(
        padding: EdgeInsets.only(
          left: PostAlbumArt.badgeAt.dx * k,
          top: PostAlbumArt.badgeAt.dy * k,
        ),
        child: mark,
      ),
    );
  }

  /// 사진 한 장 — 톡 누르면 교체, 꾹 눌러 끌면 옮기기, X는 지우기(끌기 바깥에 두어 누르기를 뺏기지 않는다).
  Widget _photoCell(_Slot slot, double k) {
    final size = PostAlbumArt.cellSize * k;
    final media = MediaQuery.of(context);
    return Stack(
      fit: StackFit.expand,
      children: [
        MediaQuery(
          data: media.copyWith(
            gestureSettings: const DeviceGestureSettings(
              touchSlop: _pickUpSlop,
            ),
          ),
          child: LongPressDraggable<_Slot>(
            data: slot,
            delay: _pickUpDelay,
            // 진동은 [_onPickUp]이 낸다 — 기본 진동은 약해서 집힌 줄 모른다.
            hapticFeedbackOnStart: false,
            maxSimultaneousDrags: _saving || (_dragged != null && _dragged != slot)
                ? 0
                : 1,
            onDragStarted: () => _onPickUp(slot),
            onDragUpdate: (d) => _onDragMove(d, k),
            onDragEnd: (_) => _onDrop(),
            feedback: _LiftedPhoto(size: size, child: _photo(slot, k)),
            childWhenDragging: const SizedBox.expand(),
            child: MediaQuery(
              data: media,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => _replace(_slots.indexOf(slot)),
                child: _photo(slot, k),
              ),
            ),
          ),
        ),
        if (_dragged != slot)
          Positioned(
            right: PostAlbumArt.removeRight * k,
            top: PostAlbumArt.removeTop * k,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => _remove(_slots.indexOf(slot)),
              child: ArtImage(
                PostAlbumArt.remove,
                width: PostAlbumArt.removeSize.width,
                height: PostAlbumArt.removeSize.height,
                scale: k,
              ),
            ),
          ),
      ],
    );
  }

  Widget _photo(_Slot slot, double k) {
    final Widget image;
    if (slot.bytes != null) {
      image = Image.memory(slot.bytes!, fit: BoxFit.cover);
    } else {
      image = AuthedImage(
        url: slot.url!,
        fallback: const ColoredBox(color: Color(0xFFE3E1DF)),
      );
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(PostAlbumArt.cellRadius * k),
      child: image,
    );
  }
}

/// 손끝에 들려 있는 사진 — 집히는 순간 살짝 커지며 그림자가 생긴다.
class _LiftedPhoto extends StatelessWidget {
  const _LiftedPhoto({required this.size, required this.child});

  final Size size;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      key: const ValueKey('album-lifted'),
      tween: Tween(begin: 1, end: 1.1),
      duration: const Duration(milliseconds: 120),
      curve: Curves.easeOut,
      builder: (_, scale, child) => Transform.scale(scale: scale, child: child),
      child: DecoratedBox(
        decoration: const BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Color(0x59000000),
              blurRadius: 18,
              offset: Offset(0, 8),
            ),
          ],
        ),
        child: SizedBox.fromSize(size: size, child: child),
      ),
    );
  }
}

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/error/api_exception.dart';
import '../../../../core/error/error_messages.dart';
import '../../../../core/providers.dart';
import '../../../../l10n/app_localizations.dart';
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
/// - 3×3 칸. **길게 눌러 끌면 순서가 바뀌고, 1번 칸이 곧 메인(TOP)**이다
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

  void _toast(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _explain(String code, int count) => _toast(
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

  Future<void> _add() async {
    if (_saving) return;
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
    if (_saving || !_mayRemove(_slots[i])) return;
    final bytes = await pickAndCropPostPhoto(
      context,
      sheetTitle: L10n.of(context).homeAlbumSheetReplace,
    );
    if (bytes == null || !mounted) return;
    setState(() => _slots[i] = _Slot.fresh(bytes));
  }

  Future<void> _remove(int i) async {
    if (_saving || !_mayRemove(_slots[i])) return;
    final l10n = L10n.of(context);
    final ok = await ConfirmDialog.show(
      context,
      l10n.homeDeletePhotoConfirm,
      title: l10n.homeDeletePhotoTitle,
    );
    if (!ok || !mounted) return;
    setState(() => _slots.removeAt(i));
  }

  /// [from] 칸을 [to] 자리로 옮긴다(사이 칸들은 한 칸씩 밀린다). 빈 칸에 놓으면 맨 뒤로.
  void _move(int from, int to) {
    final target = to >= _slots.length ? _slots.length - 1 : to;
    if (from == target) return;
    setState(() {
      final slot = _slots.removeAt(from);
      _slots.insert(target, slot);
    });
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
    _toast(error == null ? l10n.homeAlbumSaved : errorMessage(l10n, error));
    return error == null;
  }

  Future<bool> _confirmRegister() {
    final l10n = L10n.of(context);
    return ConfirmDialog.show(
      context,
      l10n.homeAlbumConfirm,
      title: l10n.homeAlbumConfirmTitle,
    );
  }

  /// [등록하기] — [네]면 등록하고 닫는다, [아니요]면 화면에 남는다.
  Future<void> _onRegister() async {
    if (_saving) return;
    if (!_dirty) {
      _leave();
      return;
    }
    if (!await _confirmRegister() || !mounted) return;
    if (await _save()) _leave();
  }

  /// `<`·뒤로 — 바뀐 게 있으면 [앨범 등록] 팝업. [네]면 등록하고 닫고, [아니요]면 버리고 닫는다.
  Future<void> _onBack() async {
    if (_saving) return;
    if (!_dirty) {
      _leave();
      return;
    }
    final ok = await _confirmRegister();
    if (!mounted) return;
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
      canPop: !_dirty || _leaving,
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
        return Center(
          child: SizedBox(
            width: gridW * k,
            height: gridH * k,
            child: Stack(
              children: [
                for (var i = 0; i < 9; i++)
                  Positioned(
                    left: (i % 3) * (cell.width + PostAlbumArt.gapX) * k,
                    top: (i ~/ 3) * (cell.height + PostAlbumArt.gapY) * k,
                    width: cell.width * k,
                    height: cell.height * k,
                    child: _cell(i, k),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// 칸 하나. 모든 칸이 끌어 놓을 자리이고, 사진 칸만 길게 눌러 끌 수 있다.
  Widget _cell(int i, double k) {
    final filled = i < _slots.length;
    return DragTarget<int>(
      onWillAcceptWithDetails: (d) => d.data != i && _slots.isNotEmpty,
      onAcceptWithDetails: (d) => _move(d.data, i),
      builder: (context, candidates, _) {
        final hovered = candidates.isNotEmpty;
        final face = filled ? _photoCell(i, k) : _emptyCell(k);
        final body = hovered
            ? DecoratedBox(
                position: DecorationPosition.foreground,
                decoration: BoxDecoration(
                  border: Border.all(
                    color: PostAlbumArt.titleInk,
                    width: 6 * k,
                  ),
                  borderRadius: BorderRadius.circular(
                    PostAlbumArt.cellRadius * k,
                  ),
                ),
                child: face,
              )
            : face;
        if (!filled) return body;
        final size = Size(
          PostAlbumArt.cellSize.width * k,
          PostAlbumArt.cellSize.height * k,
        );
        return LongPressDraggable<int>(
          data: i,
          hapticFeedbackOnStart: true,
          feedback: Material(
            color: Colors.transparent,
            child: Opacity(
              opacity: 0.85,
              child: SizedBox.fromSize(
                size: size * 1.05,
                child: _photo(_slots[i], k * 1.05),
              ),
            ),
          ),
          childWhenDragging: Opacity(opacity: 0.3, child: body),
          child: body,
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

  Widget _photoCell(int i, double k) {
    final slot = _slots[i];
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _replace(i),
      child: Stack(
        fit: StackFit.expand,
        children: [
          _photo(slot, k),
          if (i == 0)
            Positioned(
              left: PostAlbumArt.badgeAt.dx * k,
              top: PostAlbumArt.badgeAt.dy * k,
              child: ArtImage(
                PostAlbumArt.topTag,
                width: PostAlbumArt.topTagSize.width,
                height: PostAlbumArt.topTagSize.height,
                scale: k,
              ),
            )
          else if (_isLocked(i))
            Positioned(
              left: PostAlbumArt.badgeAt.dx * k,
              top: PostAlbumArt.badgeAt.dy * k,
              child: Semantics(
                label: L10n.of(context).errorPostPhotoLocked,
                child: ArtImage(
                  PostAlbumArt.lock,
                  width: PostAlbumArt.lockSize.width,
                  height: PostAlbumArt.lockSize.height,
                  scale: k,
                ),
              ),
            ),
          Positioned(
            right: PostAlbumArt.removeRight * k,
            top: PostAlbumArt.removeTop * k,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => _remove(i),
              child: ArtImage(
                PostAlbumArt.remove,
                width: PostAlbumArt.removeSize.width,
                height: PostAlbumArt.removeSize.height,
                scale: k,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _photo(_Slot slot, double k) {
    final headers = ref.watch(authHeadersProvider).valueOrNull ?? const {};
    final Widget image;
    if (slot.bytes != null) {
      image = Image.memory(slot.bytes!, fit: BoxFit.cover);
    } else if (headers.isEmpty) {
      image = const ColoredBox(color: Color(0xFFE3E1DF));
    } else {
      final url = slot.url!;
      image = Image.network(
        url.startsWith('http') ? url : '${AppConfig.apiBaseUrl}$url',
        headers: headers,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => const ColoredBox(color: Color(0xFFE3E1DF)),
      );
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(PostAlbumArt.cellRadius * k),
      child: image,
    );
  }
}

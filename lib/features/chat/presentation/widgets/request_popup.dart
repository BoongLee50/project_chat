import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/main_shell.dart';
import '../../../garden/presentation/widgets/photo_lock.dart';

/// 달빛가든의 [사진 등록 안내]를 그대로 쓴다 — 문구·버튼·가는 곳(포스트 탭)이 같다.
///
/// 가든 카드는 탭 화면 안이라 탭만 바꾸면 되지만, 이 팝업은 그 위에 **떠 있는 화면**이다.
/// 탭이 바뀌면(버튼을 눌렀으면) 떠 있는 화면을 모두 닫아 포스트 탭이 보이게 한다.
class PopupLockGuide extends ConsumerWidget {
  const PopupLockGuide({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(selectedTabProvider, (prev, next) {
      if (prev != next) Navigator.of(context).popUntil((r) => r.isFirst);
    });
    return const PhotoLockGuide();
  }
}

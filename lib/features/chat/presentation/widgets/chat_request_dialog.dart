import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_dimens.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/authed_image.dart';
import '../../../../shared/widgets/request_message_input.dart';
import '../../../postinfo/data/models/post_info.dart';
import '../../../profile/data/models/profile_catalog.dart';
import '../../data/models/chat_models.dart';
import '../providers/chat_provider.dart';

/// 대화 신청 팝업(기획 4-3 img09).
///
/// 달빛가든 카드 · [포스트 정보] · [프로필 보기]가 같은 팝업을 띄운다.
///
/// 🚨 **숫자를 코드에 굳히지 않는다.** "무료 몇 회 남았는지", "하루 몇 회인지",
/// "몇 자까지인지"는 전부 서버 설정(`app.chat.*`)이고 사람마다 다르다 —
/// 팝업이 열릴 때 물어서(`chatRequestQuotaProvider`) 그 값으로 문장을 만든다.
///
/// 보내는 것까지 하지 않고 **입력받은 한마디만** 돌려준다. 차감·차단 판정은 서버가 한다.
Future<String?> showChatRequestDialog(
  BuildContext context, {
  required PostInfo info,
}) async {
  final message = await showDialog<String>(
    context: context,
    builder: (_) => _ChatRequestDialog(info: info),
  );
  return (message == null || message.isEmpty) ? null : message;
}

/// 보낸 뒤의 안내 — **토스트**(공통 규칙 §5 "알림은 토스트", 사용자 2026-11-28).
///
/// 📌 2026-12-07까지는 ✓ 원 + 제목 + "수락 여부는 대화방에서" 상자를 그린 팝업이었다. 알리기만 하고
/// 답을 받지 않으므로 토스트로 바꿨다(문구 `gardenChatRequestSent` 하나).
void showChatRequestSentToast(BuildContext context) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(content: Text(L10n.of(context).gardenChatRequestSent)),
    );
}

class _ChatRequestDialog extends ConsumerStatefulWidget {
  const _ChatRequestDialog({required this.info});

  final PostInfo info;

  @override
  ConsumerState<_ChatRequestDialog> createState() => _ChatRequestDialogState();
}

class _ChatRequestDialogState extends ConsumerState<_ChatRequestDialog> {
  final _controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    _controller.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final info = widget.info;
    final quota = ref.watch(chatRequestQuotaProvider).valueOrNull;
    final photo = info.profilePhotoUrl;
    final region = info.regions.isEmpty ? null : info.regions.first;

    return Dialog(
      backgroundColor: AppColors.surface,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimens.radiusLg),
      ),
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const SizedBox(width: 36),
                  Expanded(
                    child: Text(
                      l10n.gardenChatRequestShort,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 36,
                    child: IconButton(
                      onPressed: () => Navigator.pop(context),
                      tooltip: l10n.commonClose,
                      icon: const Icon(
                        Icons.close_rounded,
                        color: AppColors.textSecondary,
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppDimens.gapSm),

              // 상대 한 줄 — 사진 · 이름 나이 국기 · 지역 · 접속
              Row(
                children: [
                  ClipOval(
                    child: SizedBox(
                      width: 62,
                      height: 62,
                      child: photo == null
                          ? const ColoredBox(
                              color: AppColors.surfaceHigh,
                              child: Icon(
                                Icons.person,
                                color: AppColors.textMuted,
                              ),
                            )
                          : AuthedImage(url: photo),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                info.age == null
                                    ? info.nickname
                                    : '${info.nickname} ${info.age}',
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: AppColors.textPrimary,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            if (info.country != null) ...[
                              const SizedBox(width: 6),
                              Text(
                                ProfileCatalog.countryFlag(info.country!),
                                style: const TextStyle(fontSize: 14),
                              ),
                            ],
                          ],
                        ),
                        if (region != null) ...[
                          const SizedBox(height: 3),
                          Text(
                            ProfileCatalog.regionLabel(l10n, region),
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                        ],
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Container(
                              width: 7,
                              height: 7,
                              decoration: BoxDecoration(
                                color: info.online
                                    ? AppColors.line
                                    : AppColors.textMuted,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 5),
                            Text(
                              info.online
                                  ? l10n.statusOnline
                                  : l10n.statusOffline,
                              style: TextStyle(
                                color: info.online
                                    ? AppColors.line
                                    : AppColors.textMuted,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: AppDimens.gapMd),
              const Divider(color: AppColors.border, height: 1),
              const SizedBox(height: AppDimens.gapMd),

              Text(
                l10n.gardenChatRequestPrompt(info.nickname),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: AppDimens.gapMd),

              TextField(
                controller: _controller,
                // 🚨 `maxLength`를 쓰지 않는다 — 글자 모양 단위라 서버(코드포인트)와 어긋난다.
                // 100자 · 줄바꿈 불가 · 이모지·공백도 한 글자(기획사항 2026-09-19).
                inputFormatters: RequestMessageInput.formatters(_max(quota)),
                // 줄은 화면에서만 접힌다. 엔터는 줄을 바꾸지 않는다(줄바꿈 불가).
                keyboardType: TextInputType.text,
                textInputAction: TextInputAction.done,
                maxLines: 4,
                minLines: 3,
                cursorColor: AppColors.moonlight,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 14,
                ),
                decoration: InputDecoration(
                  counterText:
                      '${RequestMessageInput.length(_controller.text)}/${_max(quota)}',
                  counterStyle: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 11,
                  ),
                  hintText: l10n.gardenChatRequestHint,
                  hintStyle: const TextStyle(color: AppColors.textMuted),
                  filled: true,
                  fillColor: AppColors.surfaceHigh,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppDimens.radiusMd),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),

              const SizedBox(height: AppDimens.gapSm),
              if (quota != null) _QuotaNotice(quota: quota),

              const SizedBox(height: AppDimens.gapMd),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text(l10n.commonCancel),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: FilledButton(
                      // 오늘 무료분을 다 썼으면 **죽이지 않고 이유를 말한다**(기획서 261111 4-3 [MSG NUM2]) —
                      // 한마디를 다 쓰고 나서야 거절당하지 않게, 글을 안 써도 눌린다.
                      onPressed: quota?.exhausted == true
                          ? () => _showFreeExhausted(context)
                          : _controller.text.trim().isEmpty
                          ? null
                          : () =>
                                Navigator.pop(context, _controller.text.trim()),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.moonlightDeep,
                        disabledBackgroundColor: AppColors.surfaceHigh,
                        disabledForegroundColor: AppColors.textMuted,
                      ),
                      child: Text(_buttonLabel(l10n, quota)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// `대화 신청 (무료 2회)` / `대화 신청`.
  ///
  /// 남은 무료 횟수를 **누르기 전에** 알려 준다. 다 썼거나 무제한이면 숫자 없이 `대화 신청`
  /// (다 쓴 경우는 누르면 [MSG NUM2]가 뜬다 — 루나로 더 보내는 길은 없어졌다, 기획서 261111).
  /// 한도 — 서버가 준 값(쿼터 응답의 `maxLength`)을 쓰고, 아직 못 받았으면 기본 100.
  static int _max(ChatRequestQuota? quota) =>
      quota?.maxLength ?? RequestMessageInput.defaultMax;

  static String _buttonLabel(L10n l10n, ChatRequestQuota? quota) {
    if (quota == null || quota.unlimited) return l10n.gardenChatRequestShort;
    if (quota.freeRemaining > 0) {
      return l10n.gardenChatRequestFree(quota.freeRemaining);
    }
    return l10n.gardenChatRequestShort;
  }

  /// [MSG NUM2] — 오늘의 무료 대화 신청을 다 썼다(서버 `CHAT_REQUEST_FREE_EXHAUSTED`와 같은 문장).
  ///
  /// **토스트**다(공통 규칙 §5 "알림은 토스트" — 2026-12-07까지는 `AlertDialog`).
  /// 신청 창을 **닫고** 띄운다 — 창 위에 띄우면 어두운 막 뒤에 깔려 흐리게 보인다. 보낼 길이 없으니 창을 둘 이유도 없다.
  static void _showFreeExhausted(BuildContext context) {
    final messenger = ScaffoldMessenger.of(context);
    final text = L10n.of(context).errorChatRequestFreeExhausted;
    Navigator.pop(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }
}

/// 무료 횟수·초기화·프라임 안내 상자(시안의 달 아이콘 상자).
class _QuotaNotice extends StatelessWidget {
  const _QuotaNotice({required this.quota});

  final ChatRequestQuota quota;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.moonlight.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(AppDimens.radiusMd),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.nightlight_round, color: AppColors.gold, size: 16),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  quota.unlimited
                      ? l10n.gardenChatRequestUnlimited
                      : l10n.gardenChatRequestFreeNotice(quota.freePerDay),
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11,
                    height: 1.5,
                  ),
                ),
                if (!quota.unlimited) ...[
                  Text(
                    l10n.gardenChatRequestResetNotice,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 11,
                      height: 1.5,
                    ),
                  ),
                  Text(
                    l10n.gardenChatRequestPrimeNotice,
                    style: const TextStyle(
                      color: AppColors.gold,
                      fontSize: 11,
                      height: 1.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

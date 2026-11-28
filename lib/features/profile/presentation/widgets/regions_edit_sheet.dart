import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_dimens.dart';
import '../../../../core/error/error_messages.dart';
import '../../data/models/profile_catalog.dart';
import '../providers/profile_edit_provider.dart';
import 'profile_notice_dialog.dart';
import '../../../../l10n/app_localizations.dart';

/// 활동 지역 선택. (기획서 화면 24)
///
/// **3단계**(2026-11-28 — 온보딩 거주 지역과 같은 목록): 국가 탭 → 지역 칩 → 세부 지역 칩.
/// 저장은 **세부 지역 1곳**(기획서 261002 8-1 · 남이 보는 프로필도 나중에 세부까지 보여 준다).
/// 국가 탭·지역 칩은 목록을 바꾸는 역할만 한다. 🚧 이 시트는 옛 프로필 화면 것 — 새 프로필 시안이 오면 바뀐다.
class RegionsEditSheet extends ConsumerStatefulWidget {
  const RegionsEditSheet({super.key, required this.initial, this.homeCountry});

  final List<String> initial;

  /// 내 국가(KR/JP). 처음 보여줄 목록을 정한다.
  final String? homeCountry;

  static Future<bool?> show(
    BuildContext context, {
    required List<String> initial,
    String? homeCountry,
  }) => showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.night,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) =>
        RegionsEditSheet(initial: initial, homeCountry: homeCountry),
  );

  @override
  ConsumerState<RegionsEditSheet> createState() => _RegionsEditSheetState();
}

class _RegionsEditSheetState extends ConsumerState<RegionsEditSheet> {
  late final Set<String> _selected = {...widget.initial};
  late String _country = _initialCountry();

  /// 지금 펼친 지역(2단계) — 처음엔 이미 고른 곳의 지역.
  late String? _area = widget.initial.isEmpty
      ? null
      : ProfileCatalog.areaOf(widget.initial.first)?.code;
  bool _busy = false;

  /// 이미 고른 지역이 있으면 그 국가를, 없으면 내 국가를 먼저 보여준다.
  String _initialCountry() {
    for (final code in widget.initial) {
      final country = ProfileCatalog.countryOf(code);
      if (country != null) return country;
    }
    return widget.homeCountry ?? 'KR';
  }

  /// 한도를 넘으면 고르지 않고 **안내 팝업**으로 이유를 말한다(기획서 261002 8-1).
  ///
  /// 한도가 1곳이라 "바꿔 끼우기"가 더 편해 보이지만, 기획서가 팝업을 적어 두었다 —
  /// 고른 것을 한 번 눌러 풀고 다른 곳을 고른다.
  void _toggle(String code) {
    if (!_selected.contains(code) &&
        _selected.length >= ProfileCatalog.maxRegions) {
      showProfileNotice(
        context,
        L10n.of(context).regionsEditLimit(ProfileCatalog.maxRegions),
      );
      return;
    }
    setState(() {
      if (!_selected.remove(code)) _selected.add(code);
    });
  }

  Future<void> _save() async {
    setState(() => _busy = true);
    final error = await ref
        .read(profileEditActionsProvider)
        .updateRegions(_selected.toList());
    if (!mounted) return;
    setState(() => _busy = false);

    if (error != null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(errorMessage(L10n.of(context), error))),
        );
      return;
    }
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final areas = ProfileCatalog.areasOf(_country);
    final area = _area == null ? null : ProfileCatalog.areaOf(_area!);

    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.8,
      child: Column(
        children: [
          const SizedBox(height: 12),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.border,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            l10n.regionsEditTitle,
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            l10n.regionsEditSubtitle(ProfileCatalog.maxRegions),
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: AppDimens.gapMd),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppDimens.pagePad),
            child: Row(
              children: [
                for (final code in ProfileCatalog.countries) ...[
                  Expanded(
                    child: _CountryTab(
                      code: code,
                      selected: _country == code,
                      onTap: () => setState(() {
                        if (_country != code) _area = null;
                        _country = code;
                      }),
                    ),
                  ),
                  if (code != ProfileCatalog.countries.last)
                    const SizedBox(width: 10),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppDimens.gapMd),
          const Divider(color: AppColors.border, height: 1),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                AppDimens.pagePad,
                AppDimens.gapMd,
                AppDimens.pagePad,
                AppDimens.gapMd,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: ProfileCatalog.countryLabel(l10n, _country),
                          style: const TextStyle(color: AppColors.moonlight),
                        ),
                        TextSpan(text: l10n.regionsEditOfCountry),
                      ],
                    ),
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: AppDimens.gapMd),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final a in areas)
                        _RegionChip(
                          label: ProfileCatalog.areaLabel(l10n, a.code),
                          selected: _area == a.code,
                          onTap: () => setState(() => _area = a.code),
                        ),
                    ],
                  ),
                  if (area != null) ...[
                    const SizedBox(height: AppDimens.gapLg),
                    Text(
                      '${ProfileCatalog.areaLabel(l10n, area.code)} · ${l10n.onboardingResidenceDetail}',
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: AppDimens.gapMd),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final place in area.places)
                          _RegionChip(
                            label: ProfileCatalog.cityLabel(l10n, place.code),
                            selected: _selected.contains(place.code),
                            onTap: () => _toggle(place.code),
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
          const Divider(color: AppColors.border, height: 1),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppDimens.pagePad,
              12,
              AppDimens.pagePad,
              0,
            ),
            child: Row(
              children: [
                Text(
                  l10n.regionsEditSelected,
                  style: TextStyle(color: AppColors.textMuted, fontSize: 13),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    _selected.isEmpty
                        ? l10n.commonNone
                        : _selected
                              .map((c) => ProfileCatalog.fullLabel(l10n, c))
                              .join(' · '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.moonlight,
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ),
          SafeArea(
            minimum: const EdgeInsets.fromLTRB(
              AppDimens.pagePad,
              12,
              AppDimens.pagePad,
              AppDimens.gapMd,
            ),
            child: SizedBox(
              width: double.infinity,
              height: 54,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.moonlight,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppDimens.radiusMd),
                  ),
                ),
                onPressed: _busy ? null : _save,
                child: _busy
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: Colors.white,
                        ),
                      )
                    : Text(
                        l10n.regionsEditApply,
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CountryTab extends StatelessWidget {
  const _CountryTab({
    required this.code,
    required this.selected,
    required this.onTap,
  });

  final String code;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    return InkWell(
      borderRadius: BorderRadius.circular(AppDimens.radiusMd),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.moonlight.withValues(alpha: 0.18)
              : AppColors.surface,
          borderRadius: BorderRadius.circular(AppDimens.radiusMd),
          border: Border.all(
            color: selected ? AppColors.moonlight : AppColors.border,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              ProfileCatalog.countryFlag(code),
              style: const TextStyle(fontSize: 18),
            ),
            const SizedBox(width: 8),
            Text(
              ProfileCatalog.countryLabel(l10n, code),
              style: TextStyle(
                color: selected ? AppColors.moonlight : AppColors.textPrimary,
                fontSize: 15,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RegionChip extends StatelessWidget {
  const _RegionChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(AppDimens.radiusMd),
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minWidth: 100),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.moonlight.withValues(alpha: 0.18)
              : AppColors.surface,
          borderRadius: BorderRadius.circular(AppDimens.radiusMd),
          border: Border.all(
            color: selected ? AppColors.moonlight : AppColors.border,
            width: selected ? 1.5 : 1,
          ),
        ),
        // 가운데 정렬은 글자 폭만큼만 — `Container.alignment`를 쓰면 칩이 한 줄을 꽉 채운다.
        child: Center(
          widthFactor: 1,
          heightFactor: 1,
          child: Text(
            label,
            style: TextStyle(
              color: selected ? AppColors.moonlight : AppColors.textPrimary,
              fontSize: 14,
              fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}

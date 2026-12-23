import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_feedback.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../announcements/application/announcement_providers.dart';
import '../../kitabs/application/kitab_providers.dart';
import '../../kitabs/domain/kitab.dart';

class QiratScreen extends ConsumerStatefulWidget {
  const QiratScreen({super.key});

  @override
  ConsumerState<QiratScreen> createState() => _QiratScreenState();
}

class _QiratScreenState extends ConsumerState<QiratScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  String? _category;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final current = ref.watch(currentKitabProvider);
    final previous = ref.watch(previousKitabsProvider);
    final announcements = ref.watch(latestAnnouncementsProvider);

    final kitabs = <Kitab>[
      if (current.value != null) current.value!,
      ...previous.value ?? const <Kitab>[],
    ];
    final categories = kitabs.map((kitab) => kitab.category).toSet().toList()
      ..sort();

    final query = _query.trim().toLowerCase();
    final filtered = kitabs.where((kitab) {
      final matchesQuery =
          query.isEmpty ||
          kitab.title.toLowerCase().contains(query) ||
          (kitab.description ?? '').toLowerCase().contains(query) ||
          kitab.category.toLowerCase().contains(query);
      final matchesCategory = _category == null || kitab.category == _category;
      return matchesQuery && matchesCategory;
    }).toList();

    final isLoading = current.isLoading || previous.isLoading;
    final hasError = current.hasError || previous.hasError;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.qiratMaterialsTitle,
              style: TextStyle(
                color: AppColors.green,
                fontSize: AppTypography.mainTitle,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    onChanged: (value) => setState(() => _query = value),
                    decoration: InputDecoration(
                      hintText: l10n.qiratSearchHint,
                      prefixIcon: Icon(
                        Icons.search_rounded,
                        color: AppColors.mutedInk,
                      ),
                      contentPadding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                PopupMenuButton<String>(
                  tooltip: l10n.qiratFilterTooltip,
                  onSelected: (value) =>
                      setState(() => _category = value.isEmpty ? null : value),
                  itemBuilder: (context) => [
                    PopupMenuItem(
                      value: '',
                      child: Text(l10n.qiratAllCategories),
                    ),
                    for (final category in categories)
                      PopupMenuItem(value: category, child: Text(category)),
                  ],
                  child: Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: AppColors.card,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.line),
                    ),
                    child: Icon(Icons.tune_rounded, color: AppColors.green),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (isLoading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 32),
                child: AppLoadingIndicator(),
              )
            else if (hasError)
              AppErrorState(
                message: (current.error ?? previous.error).toString(),
                retryLabel: l10n.tryAgain,
                onRetry: () {
                  ref.invalidate(currentKitabProvider);
                  ref.invalidate(previousKitabsProvider);
                },
              )
            else if (filtered.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Text(
                  l10n.qiratNoResults,
                  style: TextStyle(
                    color: AppColors.mutedInk,
                    fontSize: AppTypography.body,
                  ),
                ),
              )
            else
              for (final kitab in filtered)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _KitabRow(kitab: kitab),
                ),
            const SizedBox(height: 14),
            Row(
              children: [
                Icon(Icons.campaign_rounded, color: AppColors.green, size: 26),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.qiratAnnouncementsTitle,
                    style: TextStyle(
                      color: AppColors.ink,
                      fontSize: AppTypography.sectionHeading,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () => context.go(AppRoutes.notifications),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.green,
                    padding: EdgeInsets.zero,
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        l10n.qiratViewAll,
                        style: const TextStyle(
                          fontSize: AppTypography.supporting,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const Icon(Icons.chevron_right_rounded, size: 18),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            announcements.when(
              data: (items) => items.isEmpty
                  ? Text(
                      l10n.qiratNoAnnouncements,
                      style: TextStyle(
                        color: AppColors.mutedInk,
                        fontSize: AppTypography.body,
                      ),
                    )
                  : Column(
                      children: [
                        for (final announcement in items.take(3))
                          Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: _AnnouncementRow(
                              title: announcement.title,
                              date: announcement.displayDate,
                              onTap: () => context.go(AppRoutes.notifications),
                            ),
                          ),
                      ],
                    ),
              loading: () => const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: AppLoadingIndicator(),
              ),
              error: (_, _) => Text(
                l10n.qiratNoAnnouncements,
                style: TextStyle(
                  color: AppColors.mutedInk,
                  fontSize: AppTypography.body,
                ),
              ),
            ),
            const SizedBox(height: 10),
            _ScheduleButton(onTap: () => context.go(AppRoutes.schedule)),
          ],
        ),
      ),
    );
  }
}

class _KitabRow extends StatelessWidget {
  const _KitabRow({required this.kitab});

  final Kitab kitab;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final description = kitab.description?.trim();

    return Material(
      color: AppColors.card,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: () => context.go(AppRoutes.readerFor(kitab.id)),
        borderRadius: BorderRadius.circular(18),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.line),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: AppColors.greenWash,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  Icons.menu_book_rounded,
                  color: AppColors.green,
                  size: 28,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      kitab.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: AppColors.ink,
                        fontSize: AppTypography.cardTitle,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      description != null && description.isNotEmpty
                          ? description
                          : kitab.category,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: AppColors.mutedInk,
                        fontSize: AppTypography.supporting,
                      ),
                    ),
                  ],
                ),
              ),
              if (kitab.isCurrent) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.greenWash,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: AppColors.green.withValues(alpha: 0.4),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.check_circle_rounded,
                        color: AppColors.green,
                        size: 14,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        l10n.qiratPublished,
                        style: TextStyle(
                          color: AppColors.green,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(width: 4),
              Icon(
                Icons.chevron_right_rounded,
                color: AppColors.green,
                size: 28,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AnnouncementRow extends StatelessWidget {
  const _AnnouncementRow({
    required this.title,
    required this.date,
    required this.onTap,
  });

  final String title;
  final String date;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.card,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.line),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 10,
                height: 10,
                margin: const EdgeInsets.only(top: 5),
                decoration: BoxDecoration(
                  color: AppColors.green,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: AppColors.ink,
                        fontSize: AppTypography.body,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Row(
                      children: [
                        Icon(
                          Icons.event_outlined,
                          size: 13,
                          color: AppColors.mutedInk,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          date,
                          style: TextStyle(
                            color: AppColors.mutedInk,
                            fontSize: AppTypography.metadata,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ScheduleButton extends StatelessWidget {
  const _ScheduleButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    const foreground = Color(0xFF0B2015);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(30),
        child: Container(
          width: double.infinity,
          height: 58,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFB7EAC9), Color(0xFF8ADFAE)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(30),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.calendar_month_rounded,
                color: foreground,
                size: 24,
              ),
              const SizedBox(width: 14),
              Container(
                width: 1,
                height: 26,
                color: foreground.withValues(alpha: 0.35),
              ),
              const SizedBox(width: 14),
              Text(
                l10n.qiratViewWeeklySchedule,
                style: const TextStyle(
                  color: foreground,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

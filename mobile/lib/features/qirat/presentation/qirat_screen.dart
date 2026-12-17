import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/async_view.dart';
import '../../announcements/application/announcement_providers.dart';
import '../../kitabs/application/kitab_providers.dart';
import '../../kitabs/domain/kitab.dart';

class QiratScreen extends ConsumerWidget {
  const QiratScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final primary = Theme.of(context).colorScheme.primary;
    final current = ref.watch(currentKitabProvider);
    final previous = ref.watch(previousKitabsProvider);
    final announcements = ref.watch(latestAnnouncementsProvider);

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(11, 24, 11, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Qirat materials',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                color: primary,
                fontSize: AppTypography.mainTitle,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 13),
            AsyncView(
              value: current,
              onRetry: () => ref.invalidate(currentKitabProvider),
              builder: (kitab) => kitab == null
                  ? const _EmptyCard(message: 'No current kitab is published.')
                  : _CurrentKitabCard(kitab: kitab),
            ),
            const SizedBox(height: 11),
            const _SectionHeading('Previous kitabs'),
            const SizedBox(height: 6),
            AsyncView(
              value: previous,
              onRetry: () => ref.invalidate(previousKitabsProvider),
              builder: (kitabs) => kitabs.isEmpty
                  ? const _EmptyCard(message: 'No previous kitabs yet.')
                  : Column(
                      children: [
                        for (final kitab in kitabs)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: _PreviousKitabCard(kitab: kitab),
                          ),
                      ],
                    ),
            ),
            const SizedBox(height: 11),
            const _SectionHeading('Qirat announcements'),
            const SizedBox(height: 6),
            AsyncView(
              value: announcements,
              onRetry: () => ref.invalidate(latestAnnouncementsProvider),
              builder: (items) => items.isEmpty
                  ? const Text(
                      'No announcements yet.',
                      style: TextStyle(
                        color: AppColors.mutedInk,
                        fontSize: AppTypography.body,
                      ),
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (final announcement in items.take(3))
                          Padding(
                            padding: const EdgeInsets.only(bottom: 5),
                            child: Text(
                              '${announcement.title}: ${announcement.body}',
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: AppColors.ink,
                                fontSize: AppTypography.body,
                                height: 1.4,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                          ),
                      ],
                    ),
            ),
            const SizedBox(height: 9),
            _ScheduleButton(onTap: () => context.go(AppRoutes.schedule)),
          ],
        ),
      ),
    );
  }
}

class _EmptyCard extends StatelessWidget {
  const _EmptyCard({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F8F9),
        border: Border.all(color: AppColors.line),
        borderRadius: BorderRadius.circular(9),
      ),
      child: Text(
        message,
        style: const TextStyle(
          color: AppColors.mutedInk,
          fontSize: AppTypography.supporting,
        ),
      ),
    );
  }
}

class _CurrentKitabCard extends StatelessWidget {
  const _CurrentKitabCard({required this.kitab});

  final Kitab kitab;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    final pdf = kitab.pdf;
    final audioCount = kitab.audioFiles.length;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(9),
      decoration: BoxDecoration(
        color: AppColors.greenWash,
        border: Border.all(color: const Color(0xFFE2ECE6)),
        borderRadius: BorderRadius.circular(9),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.menu_book_outlined, size: 13, color: primary),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  'CURRENT KITAB · $audioCount AUDIO LESSONS'
                  '${pdf == null ? '' : ' · PDF'}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: primary,
                    fontSize: AppTypography.metadata,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 0.1,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            kitab.title,
            style: const TextStyle(
              color: AppColors.ink,
              fontSize: AppTypography.cardTitle,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            kitab.description ?? 'Qirat program material',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.mutedInk,
              fontSize: AppTypography.supporting,
              fontWeight: FontWeight.w400,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _MaterialActionButton(
                  label: 'Open PDF',
                  onPressed: () => context.go(AppRoutes.readerFor(kitab.id)),
                  filled: true,
                ),
              ),
              const SizedBox(width: 5),
              Expanded(
                child: _MaterialActionButton(
                  label: 'Listen to Audio',
                  onPressed: () => context.go(
                    AppRoutes.audioFor(kitabId: kitab.id),
                  ),
                  filled: false,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PreviousKitabCard extends StatelessWidget {
  const _PreviousKitabCard({required this.kitab});

  final Kitab kitab;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;

    return Material(
      color: const Color(0xFFF7F8F9),
      borderRadius: BorderRadius.circular(9),
      child: InkWell(
        onTap: () => context.go(AppRoutes.readerFor(kitab.id)),
        borderRadius: BorderRadius.circular(9),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 8),
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.line),
            borderRadius: BorderRadius.circular(9),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Completed',
                style: TextStyle(
                  color: primary,
                  fontSize: AppTypography.metadata,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                kitab.title,
                style: const TextStyle(
                  color: AppColors.ink,
                  fontSize: AppTypography.cardTitle,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'View details →',
                style: TextStyle(
                  color: primary,
                  fontSize: AppTypography.supporting,
                  fontWeight: FontWeight.w400,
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
    final primary = Theme.of(context).colorScheme.primary;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(5),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
          decoration: BoxDecoration(
            border: Border.all(color: primary, width: 1),
            borderRadius: BorderRadius.circular(5),
          ),
          child: const Text(
            'View weekly schedule →',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.green,
              fontSize: AppTypography.button,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleMedium?.copyWith(
        color: AppColors.ink,
        fontSize: AppTypography.sectionHeading,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}

class _MaterialActionButton extends StatelessWidget {
  const _MaterialActionButton({
    required this.label,
    required this.onPressed,
    required this.filled,
  });

  final String label;
  final VoidCallback onPressed;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;

    return Material(
      color: filled ? primary : Colors.white,
      borderRadius: BorderRadius.circular(5),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(5),
        child: Container(
          height: 30,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            border: filled ? null : Border.all(color: primary),
            borderRadius: BorderRadius.circular(5),
          ),
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: filled ? Colors.white : primary,
              fontSize: AppTypography.button,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

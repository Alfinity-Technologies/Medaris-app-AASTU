import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/date_format.dart';
import '../../../core/widgets/async_view.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../application/schedule_providers.dart';
import '../domain/qirat_session.dart';

class WeeklyQiratScheduleScreen extends ConsumerStatefulWidget {
  const WeeklyQiratScheduleScreen({super.key});

  @override
  ConsumerState<WeeklyQiratScheduleScreen> createState() =>
      _WeeklyQiratScheduleScreenState();
}

class _WeeklyQiratScheduleScreenState
    extends ConsumerState<WeeklyQiratScheduleScreen> {
  int _weekOffset = 0;
  int? _selectedDay;

  static DateTime get _baseMonday {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return today.subtract(Duration(days: now.weekday - 1));
  }

  DateTime get _weekStart => _baseMonday.add(Duration(days: _weekOffset * 7));

  int get _effectiveDay =>
      _selectedDay ?? (_weekOffset == 0 ? DateTime.now().weekday - 1 : 0);

  String _weekLabel(DateTime start, DateTime end) {
    if (start.month == end.month && start.year == end.year) {
      return '${start.day}–${end.day} ${formatMonthShort(start.month)} ${start.year}';
    }
    return '${start.day} ${formatMonthShort(start.month)} ${start.year} – '
        '${end.day} ${formatMonthShort(end.month)} ${end.year}';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final primary = Theme.of(context).colorScheme.primary;
    final weekStart = _weekStart;
    final weekEnd = weekStart.add(const Duration(days: 6));
    final selectedDate = weekStart.add(Duration(days: _effectiveDay));
    final weekly = ref.watch(weeklyScheduleProvider(weekStart));

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            InkWell(
              onTap: () => context.go(AppRoutes.qirat),
              borderRadius: BorderRadius.circular(8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.chevron_left, size: 24, color: primary),
                  Text(
                    'Qirat',
                    style: TextStyle(
                      color: primary,
                      fontSize: AppTypography.supporting,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Text(
              l10n.scheduleTitle,
              style:
                  Theme.of(context).textTheme.displayLarge?.copyWith(
                    fontSize: AppTypography.mainTitle,
                    fontWeight: FontWeight.w800,
                    color: primary,
                  ) ??
                  TextStyle(
                    fontSize: AppTypography.mainTitle,
                    fontWeight: FontWeight.w800,
                    color: primary,
                  ),
            ),
            const SizedBox(height: 36),
            Text(
              _weekLabel(weekStart, weekEnd),
              style: TextStyle(
                color: AppColors.ink,
                fontSize: AppTypography.sectionHeading,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton(
                  onPressed: () => setState(() {
                    _weekOffset--;
                    _selectedDay = null;
                  }),
                  style: TextButton.styleFrom(foregroundColor: primary),
                  child: Text(
                    l10n.schedulePreviousWeek,
                    style: TextStyle(
                      fontSize: AppTypography.button,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () => setState(() {
                    _weekOffset++;
                    _selectedDay = null;
                  }),
                  style: TextButton.styleFrom(foregroundColor: primary),
                  child: Text(
                    l10n.scheduleNextWeek,
                    style: TextStyle(
                      fontSize: AppTypography.button,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: List.generate(7, (index) {
                final date = weekStart.add(Duration(days: index));
                final isSelected = index == _effectiveDay;

                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(right: index == 6 ? 0 : 6),
                    child: InkWell(
                      onTap: () => setState(() {
                        _selectedDay = index;
                      }),
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: isSelected ? primary : AppColors.card,
                          border: Border.all(
                            color: isSelected
                                ? primary
                                : AppColors.line,
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          children: [
                            Text(
                              formatWeekdayShort(date),
                              style: TextStyle(
                                color: isSelected
                                    ? AppColors.canvas
                                    : AppColors.mutedInk,
                                fontSize: AppTypography.metadata,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              '${date.day}',
                              style: TextStyle(
                                color: isSelected
                                    ? AppColors.canvas
                                    : AppColors.ink,
                                fontSize: AppTypography.cardTitle,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: 24),
            AsyncView(
              value: weekly,
              onRetry: () => ref.invalidate(weeklyScheduleProvider(weekStart)),
              builder: (sessions) {
                final daySessions = sessions
                    .where(
                      (session) =>
                          session.lessonDate.year == selectedDate.year &&
                          session.lessonDate.month == selectedDate.month &&
                          session.lessonDate.day == selectedDate.day,
                    )
                    .toList();

                if (daySessions.isEmpty) {
                  return _EmptySchedule(date: selectedDate);
                }

                return Column(
                  children: [
                    for (final session in daySessions)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _QiratScheduleClassCard(
                          session: session,
                          primary: primary,
                        ),
                      ),
                  ],
                );
              },
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Icon(Icons.info_outline, color: primary, size: 22),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    l10n.scheduleUpdatedBy,
                    style: TextStyle(
                      color: AppColors.mutedInk,
                      fontSize: AppTypography.metadata,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptySchedule extends StatelessWidget {
  const _EmptySchedule({required this.date});

  final DateTime date;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.card,
        border: Border.all(color: AppColors.line),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Text(
        l10n.scheduleNoClasses(formatWeekdayShort(date)),
        style: TextStyle(
          color: AppColors.mutedInk,
          fontSize: AppTypography.supporting,
        ),
      ),
    );
  }
}

class _QiratScheduleClassCard extends StatelessWidget {
  const _QiratScheduleClassCard({required this.session, required this.primary});

  final QiratSession session;
  final Color primary;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final date = session.lessonDate;
    final highlighted = session.status == 'SCHEDULED';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: highlighted ? AppColors.greenWash : AppColors.card,
        border: Border.all(color: AppColors.line),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${formatWeekdayShort(date)}, ${date.day} ${formatMonthShort(date.month)} · ${session.timeLabel}',
            style: TextStyle(
              color: primary,
              fontSize: AppTypography.supporting,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            session.title,
            style: TextStyle(
              color: AppColors.ink,
              fontSize: AppTypography.cardTitle,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            session.location,
            style: TextStyle(
              color: AppColors.mutedInk,
              fontSize: AppTypography.supporting,
              fontWeight: FontWeight.w400,
            ),
          ),
          if (session.status != 'SCHEDULED') ...[
            const SizedBox(height: 10),
            Text(
              l10n.scheduleStatus(session.status.toLowerCase()),
              style: TextStyle(
                color: AppColors.mutedInk,
                fontSize: AppTypography.metadata,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

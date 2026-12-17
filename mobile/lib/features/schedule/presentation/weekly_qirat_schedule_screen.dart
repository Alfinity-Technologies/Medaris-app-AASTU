import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/date_format.dart';
import '../../../core/widgets/async_view.dart';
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
              'Weekly Qirat schedule',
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
              style: const TextStyle(
                color: Color(0xFF1B1F1B),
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
                  child: const Text(
                    '< Previous week',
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
                  child: const Text(
                    'Next week >',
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
                          color: isSelected
                              ? primary
                              : const Color(0xFFF8F9FA),
                          border: Border.all(
                            color: isSelected
                                ? primary
                                : const Color(0xFFE1E5E8),
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          children: [
                            Text(
                              formatWeekdayShort(date),
                              style: TextStyle(
                                color: isSelected
                                    ? Colors.white
                                    : const Color(0xFF7D858B),
                                fontSize: AppTypography.metadata,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              '${date.day}',
                              style: TextStyle(
                                color: isSelected
                                    ? Colors.white
                                    : const Color(0xFF1B1F1B),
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
                const Expanded(
                  child: Text(
                    'Schedule is updated by the Qirat program team.',
                    style: TextStyle(
                      color: Color(0xFF7D858B),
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
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FA),
        border: Border.all(color: const Color(0xFFE1E5E8)),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Text(
        'No Qirat classes scheduled for ${formatWeekdayShort(date)}.',
        style: const TextStyle(
          color: Color(0xFF7D858B),
          fontSize: AppTypography.supporting,
        ),
      ),
    );
  }
}

class _QiratScheduleClassCard extends StatelessWidget {
  const _QiratScheduleClassCard({
    required this.session,
    required this.primary,
  });

  final QiratSession session;
  final Color primary;

  @override
  Widget build(BuildContext context) {
    final date = session.lessonDate;
    final highlighted = session.status == 'SCHEDULED';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: highlighted ? const Color(0xFFF0F7F2) : const Color(0xFFF8F9FA),
        border: Border.all(color: const Color(0xFFE1E5E8)),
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
            style: const TextStyle(
              color: Color(0xFF1B1F1B),
              fontSize: AppTypography.cardTitle,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            session.location,
            style: const TextStyle(
              color: Color(0xFF7D858B),
              fontSize: AppTypography.supporting,
              fontWeight: FontWeight.w400,
            ),
          ),
          if (session.status != 'SCHEDULED') ...[
            const SizedBox(height: 10),
            Text(
              'Status: ${session.status.toLowerCase()}',
              style: const TextStyle(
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

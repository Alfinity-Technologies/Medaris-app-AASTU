import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_theme.dart';

class WeeklyQiratScheduleScreen extends StatefulWidget {
  const WeeklyQiratScheduleScreen({super.key});

  @override
  State<WeeklyQiratScheduleScreen> createState() =>
      _WeeklyQiratScheduleScreenState();
}

class _WeeklyQiratScheduleScreenState extends State<WeeklyQiratScheduleScreen> {
  static final _firstMonday = DateTime(2026, 10, 19);
  static const _weekdayNames = [
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];
  static const _monthNames = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  int _weekOffset = 0;
  int _selectedDay = 1;

  DateTime get _weekStart => _firstMonday.add(Duration(days: _weekOffset * 7));

  String _weekLabel(DateTime start, DateTime end) {
    if (start.month == end.month && start.year == end.year) {
      return '${start.day}–${end.day} ${_monthNames[start.month - 1]} ${start.year}';
    }
    return '${start.day} ${_monthNames[start.month - 1]} ${start.year} – '
        '${end.day} ${_monthNames[end.month - 1]} ${end.year}';
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    final weekStart = _weekStart;
    final weekEnd = weekStart.add(const Duration(days: 6));
    final selectedDate = weekStart.add(Duration(days: _selectedDay));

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
                  }),
                  style: TextButton.styleFrom(foregroundColor: primary),
                  child: const Text(
                    '< Previous week',
                    style: TextStyle(fontSize: AppTypography.button, fontWeight: FontWeight.w600),
                  ),
                ),
                TextButton(
                  onPressed: () => setState(() {
                    _weekOffset++;
                  }),
                  style: TextButton.styleFrom(foregroundColor: primary),
                  child: const Text(
                    'Next week >',
                    style: TextStyle(fontSize: AppTypography.button, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: List.generate(7, (index) {
                final date = weekStart.add(Duration(days: index));
                final isSelected = index == _selectedDay;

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
                          color: isSelected ? primary : const Color(0xFFF8F9FA),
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
                              _weekdayNames[index],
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
            if (_selectedDay == 1 || _selectedDay == 3)
              _QiratScheduleClassCard(
                date: selectedDate,
                weekday: _weekdayNames[_selectedDay],
                primary: primary,
                title: _selectedDay == 1
                    ? 'Tuhfat al-Atfal · Lesson 03 — Noon Sakinah'
                    : 'Tuhfat al-Atfal · Lesson 03 practice and revision',
                room: _selectedDay == 1
                    ? 'Room B-204 · Updated room (was B-201)'
                    : 'Room B-201 · Bring your kitab',
                highlighted: _selectedDay == 1,
              )
            else
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8F9FA),
                  border: Border.all(color: const Color(0xFFE1E5E8)),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Text(
                  'No Qirat classes scheduled for ${_weekdayNames[_selectedDay]}.',
                  style: const TextStyle(
                    color: Color(0xFF7D858B),
                    fontSize: AppTypography.supporting,
                  ),
                ),
              ),
            const SizedBox(height: 24),
            Row(
              children: [
                Icon(Icons.info_outline, color: primary, size: 22),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text(
                    'Latest update · 19 Oct 2026 · 09:00',
                    style: TextStyle(
                      color: Color(0xFF7D858B),
                      fontSize: AppTypography.metadata,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Text(
              'Tuesday room changed from B-201 to B-204; time unchanged.',
              style: TextStyle(
                color: Color(0xFF7D858B),
                fontSize: AppTypography.body,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QiratScheduleClassCard extends StatelessWidget {
  const _QiratScheduleClassCard({
    required this.date,
    required this.weekday,
    required this.primary,
    required this.title,
    required this.room,
    required this.highlighted,
  });

  final DateTime date;
  final String weekday;
  final Color primary;
  final String title;
  final String room;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final month = const [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ][date.month - 1];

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
            '$weekday, ${date.day} $month · 08:00–09:00',
            style: TextStyle(
              color: primary,
              fontSize: AppTypography.supporting,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(
              color: Color(0xFF1B1F1B),
              fontSize: AppTypography.cardTitle,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            room,
            style: const TextStyle(
              color: Color(0xFF7D858B),
              fontSize: AppTypography.supporting,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }
}

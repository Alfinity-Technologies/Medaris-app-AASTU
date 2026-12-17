import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_session.dart';
import '../data/schedules_repository.dart';
import '../domain/qirat_session.dart';

/// Sessions for the seven-day window starting at [weekStart] (midnight).
final weeklyScheduleProvider =
    FutureProvider.family<List<QiratSession>, DateTime>((ref, weekStart) async {
      final session = await ref.watch(apiSessionProvider.future);
      return SchedulesRepository(session).fetchWeekly(weekStart);
    });

final upcomingSessionsProvider = FutureProvider<List<QiratSession>>((
  ref,
) async {
  final session = await ref.watch(apiSessionProvider.future);
  return SchedulesRepository(session).fetchUpcoming();
});

final sessionsByDateProvider =
    FutureProvider.family<List<QiratSession>, DateTime>((ref, date) async {
      final session = await ref.watch(apiSessionProvider.future);
      return SchedulesRepository(session).fetchByDate(date);
    });

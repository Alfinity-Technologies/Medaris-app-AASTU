import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_session.dart';
import '../data/events_repository.dart';
import '../domain/campus_event.dart';

final eventsProvider = FutureProvider<List<CampusEvent>>((ref) async {
  final session = await ref.watch(apiSessionProvider.future);
  return EventsRepository(session).fetchAll();
});

final upcomingEventsProvider = FutureProvider<List<CampusEvent>>((ref) async {
  final session = await ref.watch(apiSessionProvider.future);
  return EventsRepository(session).fetchUpcoming();
});

final pastEventsProvider = FutureProvider<List<CampusEvent>>((ref) async {
  final session = await ref.watch(apiSessionProvider.future);
  return EventsRepository(session).fetchPast();
});

final eventByIdProvider = FutureProvider.family<CampusEvent, String>((
  ref,
  id,
) async {
  final session = await ref.watch(apiSessionProvider.future);
  return EventsRepository(session).fetchById(id);
});

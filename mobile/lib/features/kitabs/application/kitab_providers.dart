import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_session.dart';
import '../data/kitabs_repository.dart';
import '../domain/kitab.dart';

final currentKitabProvider = FutureProvider<Kitab?>((ref) async {
  final session = await ref.watch(apiSessionProvider.future);
  return KitabsRepository(session).fetchCurrent();
});

final previousKitabsProvider = FutureProvider<List<Kitab>>((ref) async {
  final session = await ref.watch(apiSessionProvider.future);
  return KitabsRepository(session).fetchPrevious();
});

final allKitabsProvider = FutureProvider<List<Kitab>>((ref) async {
  final session = await ref.watch(apiSessionProvider.future);
  return KitabsRepository(session).fetchAll();
});

final kitabByIdProvider = FutureProvider.family<Kitab, String>((ref, id) async {
  final session = await ref.watch(apiSessionProvider.future);
  return KitabsRepository(session).fetchById(id);
});

final materialFileUrlProvider = FutureProvider.family<String, String>((
  ref,
  fileId,
) async {
  final session = await ref.watch(apiSessionProvider.future);
  return KitabsRepository(session).fetchFileUrl(fileId);
});

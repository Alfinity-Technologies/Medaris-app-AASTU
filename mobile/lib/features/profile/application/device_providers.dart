import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_session.dart';
import '../data/device_repository.dart';
import '../domain/device_profile.dart';

final deviceProfileProvider = FutureProvider<DeviceProfile>((ref) async {
  final session = await ref.watch(apiSessionProvider.future);
  final store = ref.watch(installationStoreProvider);
  return DeviceRepository(session, store).fetchProfile();
});

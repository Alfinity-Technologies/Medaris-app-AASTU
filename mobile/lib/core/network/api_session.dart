import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../network/dio_provider.dart';
import '../storage/installation_store.dart';

/// A Dio client bound to this installation's identity.
class ApiSession {
  ApiSession({required this.dio, required this.installation});

  final Dio dio;
  final InstallationCredentials installation;

  Map<String, dynamic> get _installationQuery => {
    'installationUuid': installation.uuid,
  };

  Options get _authorizedOptions => Options(
    headers: {'Authorization': 'Bearer ${installation.secret}'},
  );

  Future<Response<dynamic>> get(
    String path, {
    Map<String, dynamic>? query,
    bool authorized = false,
  }) {
    return dio.get(
      path,
      queryParameters: {
        ...?query,
        if (authorized) ..._installationQuery,
      },
      options: authorized ? _authorizedOptions : null,
    );
  }

  Future<Response<dynamic>> post(
    String path, {
    Object? body,
    Map<String, dynamic>? query,
    bool authorized = false,
  }) {
    return dio.post(
      path,
      data: body,
      queryParameters: {
        ...?query,
        if (authorized) ..._installationQuery,
      },
      options: authorized ? _authorizedOptions : null,
    );
  }

  Future<Response<dynamic>> patch(
    String path, {
    Object? body,
    bool authorized = false,
  }) {
    return dio.patch(
      path,
      data: body,
      queryParameters: authorized ? _installationQuery : null,
      options: authorized ? _authorizedOptions : null,
    );
  }
}

final installationStoreProvider = Provider<InstallationStore>(
  (ref) => InstallationStore(),
);

/// Registers (or re-registers) this device and returns its credentials.
final installationProvider = FutureProvider<InstallationCredentials>((
  ref,
) async {
  final store = ref.watch(installationStoreProvider);
  final dio = ref.watch(dioProvider);
  final existing = await store.readCredentials();
  final languageCode = await store.readLanguageCode() ?? 'en';

  Future<InstallationCredentials> register(
    InstallationCredentials? credentials,
  ) async {
    final uuid = credentials?.uuid ?? const Uuid().v4();
    final response = await dio.post(
      '/api/notifications/installations/register',
      data: {
        'installationUuid': uuid,
        'platform': _platformName,
        'languageCode': languageCode,
      },
      options: credentials == null
          ? null
          : Options(
              headers: {'Authorization': 'Bearer ${credentials.secret}'},
            ),
    );

    final data = response.data as Map<String, dynamic>;
    final payload = (data['data'] as Map<String, dynamic>?) ?? const {};
    final secret =
        (payload['installationSecret'] as String?) ?? credentials?.secret;
    if (secret == null || secret.isEmpty) {
      throw StateError('Installation secret was not returned by the API.');
    }

    final credentialsResult = InstallationCredentials(
      uuid: (payload['installationUuid'] as String?) ?? uuid,
      secret: secret,
    );
    await store.saveCredentials(credentialsResult);
    return credentialsResult;
  }

  try {
    return await register(existing);
  } on DioException catch (error) {
    // Stored credentials may be stale (for example after a database reset).
    if (error.response?.statusCode == 401) {
      return register(null);
    }
    rethrow;
  }
});

final apiSessionProvider = FutureProvider<ApiSession>((ref) async {
  final installation = await ref.watch(installationProvider.future);
  final dio = ref.watch(dioProvider);
  return ApiSession(dio: dio, installation: installation);
});

String get _platformName {
  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.iOS) {
    return 'IOS';
  }
  return 'ANDROID';
}

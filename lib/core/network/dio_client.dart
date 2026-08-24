import 'package:dio/dio.dart';

import '../config/env.dart';

/// Dio instance for talking to the custom combat/matchmaking server —
/// anything outside Supabase's own SDK surface.
Dio buildDioClient() {
  final dio = Dio(
    BaseOptions(
      baseUrl: Env.combatServerUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    ),
  );

  dio.interceptors.add(
    InterceptorsWrapper(
      onError: (error, handler) {
        // TODO: central retry/backoff for mobile network flakiness,
        // and auth-token refresh on 401.
        handler.next(error);
      },
    ),
  );

  return dio;
}

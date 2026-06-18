import 'package:dio/dio.dart';
import 'package:dio_smart_retry/dio_smart_retry.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'dio_provider.g.dart';

/// Shared [Dio] instance with automatic retry for transient network failures.
///
/// Kept separate from [CloudSync] so it can be swapped/mocked in tests.
@Riverpod(keepAlive: true)
Dio dio(DioRef ref) {
  final client = Dio(
    BaseOptions(
      // Full webhook URL is passed per-request in [CloudSync].
      baseUrl: '',
      connectTimeout: const Duration(seconds: 30),
      sendTimeout: const Duration(minutes: 3),
      receiveTimeout: const Duration(minutes: 3),
      headers: const {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'bypass-tunnel-reminder': 'true',
      },
    ),
  );

  client.interceptors.add(
    RetryInterceptor(
      dio: client,
      logPrint: null, // Silence in production; swap for debugPrint during dev.
      retries: 3,
      retryDelays: const [
        Duration(seconds: 2),
        Duration(seconds: 5),
        Duration(seconds: 10),
      ],
      retryableExtraStatuses: {408, 503},
    ),
  );

  ref.onDispose(client.close);
  return client;
}

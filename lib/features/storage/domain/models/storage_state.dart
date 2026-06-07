import 'package:krishe_mrv_courier/features/storage/models/encrypted_payload.dart';

/// Snapshot of the local Isar database exposed to the UI via Riverpod.
class StorageState {
  const StorageState({
    this.isReady = false,
    this.bufferedCount = 0,
    this.latestBuffered,
    this.lastError,
  });

  /// `true` once [Isar.open] has completed successfully.
  final bool isReady;

  /// Number of payloads waiting for cloud upload (pending + failed).
  final int bufferedCount;

  /// Most recently saved payload, if any.
  final EncryptedPayload? latestBuffered;

  final String? lastError;

  /// Agent has at least one payload safely stored offline.
  bool get hasBufferedPayloads => bufferedCount > 0;

  StorageState copyWith({
    bool? isReady,
    int? bufferedCount,
    EncryptedPayload? latestBuffered,
    bool clearLatestBuffered = false,
    String? lastError,
    bool clearLastError = false,
  }) {
    return StorageState(
      isReady: isReady ?? this.isReady,
      bufferedCount: bufferedCount ?? this.bufferedCount,
      latestBuffered:
          clearLatestBuffered ? null : (latestBuffered ?? this.latestBuffered),
      lastError: clearLastError ? null : (lastError ?? this.lastError),
    );
  }
}

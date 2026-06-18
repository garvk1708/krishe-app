import 'dart:io';

import 'package:dio/dio.dart';
import 'package:krishe_mrv_courier/core/utils/payload_encoder.dart';
import 'package:krishe_mrv_courier/features/storage/models/encrypted_payload.dart';
import 'package:krishe_mrv_courier/features/storage/providers/isar_storage_provider.dart';
import 'package:krishe_mrv_courier/features/sync/domain/models/cloud_sync_state.dart';
import 'package:krishe_mrv_courier/features/sync/providers/dio_provider.dart';
import 'package:krishe_mrv_courier/features/sync/providers/webhook_url_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'cloud_sync_provider.g.dart';

/// Uploads buffered Isar payloads to the cloud backend via REST.
///
/// The courier remains **blind**: only Base64-encoded opaque bytes are POSTed.
/// Offline / connectivity errors are handled gracefully — payloads stay in Isar
/// and will be retried on the next [syncPending] call.
@Riverpod(keepAlive: true)
class CloudSync extends _$CloudSync {
  bool _syncInFlight = false;

  @override
  CloudSyncState build() => const CloudSyncState();

  // ═══════════════════════════════════════════════════════════════════════════
  // PUBLIC API
  // ═══════════════════════════════════════════════════════════════════════════

  /// Attempts to upload every pending payload. Safe to call repeatedly.
  ///
  /// Runs entirely on the async event loop — never blocks the UI isolate.
  Future<void> syncPending() async {
    if (_syncInFlight) return;
    _syncInFlight = true;

    try {
      final storage = ref.read(isarStorageProvider.notifier);
      final pending = await storage.getPendingPayloads();

      if (pending.isEmpty) {
        state = state.copyWith(
          phase: CloudSyncPhase.idle,
          isUploading: false,
          isOffline: false,
          totalPending: 0,
          clearCurrentPayloadId: true,
          statusMessage: 'No payloads waiting for upload.',
          clearLastError: true,
        );
        return;
      }

      state = state.copyWith(
        phase: CloudSyncPhase.uploading,
        isUploading: true,
        isOffline: false,
        totalPending: pending.length,
        uploadedCount: 0,
        statusMessage: 'Uploading ${pending.length} payload(s)…',
        clearLastError: true,
      );

      var uploaded = 0;

      for (final payload in pending) {
        state = state.copyWith(
          currentPayloadId: payload.id,
          statusMessage:
              'Uploading payload from ${payload.deviceName ?? payload.deviceId}…',
        );

        try {
          await storage.markUploading(payload.id);
          await _uploadPayload(payload);
          await storage.deletePayload(payload.id);
          uploaded++;

          state = state.copyWith(
            uploadedCount: uploaded,
            statusMessage: 'Uploaded $uploaded of ${pending.length}.',
          );
        } on DioException catch (e) {
          if (_isOfflineError(e)) {
            await storage.markUploadFailed(
              payload.id,
              'Offline — will retry when connected.',
            );
            state = state.copyWith(
              phase: CloudSyncPhase.offline,
              isUploading: false,
              isOffline: true,
              statusMessage: 'No connection. Payloads buffered safely.',
              lastError: _friendlyDioMessage(e),
              clearCurrentPayloadId: true,
            );
            return;
          }

          await storage.markUploadFailed(payload.id, e.message ?? 'Upload failed');
          state = state.copyWith(
            phase: CloudSyncPhase.error,
            isUploading: false,
            lastError: _friendlyDioMessage(e),
            statusMessage: 'Upload failed — payloads remain buffered.',
            clearCurrentPayloadId: true,
          );
          return;
        } on SocketException catch (e) {
          await storage.markUploadFailed(payload.id, e.message);
          state = state.copyWith(
            phase: CloudSyncPhase.offline,
            isUploading: false,
            isOffline: true,
            statusMessage: 'No connection. Payloads buffered safely.',
            lastError: e.message,
            clearCurrentPayloadId: true,
          );
          return;
        } catch (e) {
          await storage.markUploadFailed(payload.id, e.toString());
          state = state.copyWith(
            phase: CloudSyncPhase.error,
            isUploading: false,
            lastError: e.toString(),
            statusMessage: 'Upload failed — payloads remain buffered.',
            clearCurrentPayloadId: true,
          );
          return;
        }
      }

      state = state.copyWith(
        phase: CloudSyncPhase.idle,
        isUploading: false,
        isOffline: false,
        uploadedCount: uploaded,
        totalPending: 0,
        statusMessage: 'All payloads uploaded successfully.',
        clearCurrentPayloadId: true,
        clearLastError: true,
      );
    } finally {
      _syncInFlight = false;
    }
  }

  /// Clears offline/error flags so the UI can return to a neutral state.
  void acknowledgeOffline() {
    if (state.phase == CloudSyncPhase.offline ||
        state.phase == CloudSyncPhase.error) {
      state = state.copyWith(
        phase: CloudSyncPhase.idle,
        isOffline: false,
        clearLastError: true,
        clearStatusMessage: true,
      );
    }
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // UPLOAD
  // ═══════════════════════════════════════════════════════════════════════════

  Future<void> _uploadPayload(EncryptedPayload payload) async {
    final client = ref.read(dioProvider);

    // Base64 encoding runs on a worker isolate; Dio POST is fully async.
    final encoded = await encodePayloadOffMain(payload.rawBytes);

    final webhookUrl = ref.read(webhookUrlProvider);
    if (webhookUrl.isEmpty) {
      throw StateError('Webhook URL is empty — paste your webhook.site link.');
    }

    await client.post<dynamic>(
      webhookUrl,
      data: {
        'device_id': payload.deviceId,
        'device_name': payload.deviceName,
        'received_at': payload.receivedAt.toIso8601String(),
        'byte_length': payload.byteLength,
        'expected_byte_length': payload.expectedByteLength,
        'hardware_acknowledged': payload.hardwareAcknowledged,
        'payload_base64': encoded,
      },
    );
  }

  bool _isOfflineError(DioException e) {
    return e.type == DioExceptionType.connectionError ||
        e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.sendTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.error is SocketException;
  }

  String _friendlyDioMessage(DioException e) {
    return switch (e.type) {
      DioExceptionType.connectionError ||
      DioExceptionType.connectionTimeout =>
        'No network connection.',
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout =>
        'Upload timed out.',
      DioExceptionType.badResponse =>
        'Server error (${e.response?.statusCode ?? 'unknown'}).',
      _ => e.message ?? 'Upload failed.',
    };
  }
}

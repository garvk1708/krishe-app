import 'dart:typed_data';

import 'package:isar/isar.dart';
import 'package:krishe_mrv_courier/features/ble/domain/models/ble_service_state.dart';
import 'package:krishe_mrv_courier/features/storage/domain/models/storage_state.dart';
import 'package:krishe_mrv_courier/features/storage/models/encrypted_payload.dart';
import 'package:path_provider/path_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'isar_storage_provider.g.dart';

/// Manages the local Isar database for opaque kiln payloads.
///
/// Responsibilities:
///   • Lazily open Isar on a background microtask (never blocks first frame)
///   • Persist [List<int>] blobs received from BLE without parsing them
///   • Delete records once the cloud backend confirms receipt
@Riverpod(keepAlive: true)
class IsarStorage extends _$IsarStorage {
  Isar? _isar;

  @override
  StorageState build() {
    ref.onDispose(() {
      _isar?.close();
      _isar = null;
    });

    // Kick off DB init without awaiting — UI stays responsive.
    Future.microtask(_initialize);
    return const StorageState();
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // PUBLIC API
  // ═══════════════════════════════════════════════════════════════════════════

  /// Persists opaque [rawBytes] from BLE without parsing or decrypting them.
  ///
  /// Runs inside an Isar write transaction on the async event loop — the UI
  /// thread is never blocked synchronously.
  Future<Id> saveRawPayload({
    required List<int> rawBytes,
    required String deviceId,
    String? deviceName,
    int? expectedByteLength,
    bool hardwareAcknowledged = true,
  }) async {
    final isar = await _ensureReady();

    final record = EncryptedPayload.fromBleTransfer(
      deviceId: deviceId,
      rawBytes: Uint8List.fromList(rawBytes),
      deviceName: deviceName,
      expectedByteLength: expectedByteLength,
      hardwareAcknowledged: hardwareAcknowledged,
    );

    await isar.writeTxn(() async {
      await isar.encryptedPayloads.put(record);
    });

    final pendingCount = await _pendingCount(isar);
    state = state.copyWith(
      isReady: true,
      bufferedCount: pendingCount,
      latestBuffered: record,
      clearLastError: true,
    );

    return record.id;
  }

  /// Persists a blind BLE download to Isar. Returns the new record's [Id].
  Future<Id> saveFromBleTransfer(BleDownloadResult result) async {
    return saveRawPayload(
      rawBytes: result.rawBytes,
      deviceId: result.deviceId,
      deviceName: result.deviceName,
      expectedByteLength: result.expectedByteLength,
      hardwareAcknowledged: true,
    );
  }

  /// Returns all payloads that still need cloud upload.
  Future<List<EncryptedPayload>> getPendingPayloads() async {
    final isar = await _ensureReady();
    return isar.encryptedPayloads
        .filter()
        .uploadStatusEqualTo(UploadStatus.pending)
        .or()
        .uploadStatusEqualTo(UploadStatus.failed)
        .sortByReceivedAt()
        .findAll();
  }

  /// Removes a payload from local storage after a successful cloud upload.
  Future<void> deletePayload(Id id) async {
    final isar = await _ensureReady();

    await isar.writeTxn(() async {
      await isar.encryptedPayloads.delete(id);
    });

    final pendingCount = await _pendingCount(isar);
    state = state.copyWith(
      bufferedCount: pendingCount,
      clearLatestBuffered: pendingCount == 0,
      clearLastError: true,
    );
  }

  /// Records a failed upload attempt so [CloudSync] can retry later.
  Future<void> markUploadFailed(Id id, String errorMessage) async {
    final isar = await _ensureReady();

    await isar.writeTxn(() async {
      final record = await isar.encryptedPayloads.get(id);
      if (record == null) return;

      record
        ..uploadStatus = UploadStatus.failed
        ..uploadAttempts = record.uploadAttempts + 1
        ..lastUploadError = errorMessage;

      await isar.encryptedPayloads.put(record);
    });
  }

  /// Marks a payload as actively uploading (prevents duplicate uploads).
  Future<void> markUploading(Id id) async {
    final isar = await _ensureReady();

    await isar.writeTxn(() async {
      final record = await isar.encryptedPayloads.get(id);
      if (record == null) return;

      record.uploadStatus = UploadStatus.uploading;
      await isar.encryptedPayloads.put(record);
    });
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // INITIALIZATION
  // ═══════════════════════════════════════════════════════════════════════════

  Future<void> _initialize() async {
    try {
      final isar = await _openDatabase();
      _isar = isar;
      final pendingCount = await _pendingCount(isar);

      state = state.copyWith(
        isReady: true,
        bufferedCount: pendingCount,
        clearLastError: true,
      );
    } catch (e) {
      state = state.copyWith(lastError: 'Database init failed: $e');
    }
  }

  Future<Isar> _ensureReady() async {
    if (_isar != null && _isar!.isOpen) return _isar!;
    await _initialize();
    if (_isar == null) {
      throw StateError('Isar database is not available.');
    }
    return _isar!;
  }

  Future<Isar> _openDatabase() async {
    final dir = await getApplicationDocumentsDirectory();
    return Isar.open(
      [EncryptedPayloadSchema],
      directory: dir.path,
      name: 'krishe_courier',
    );
  }

  Future<int> _pendingCount(Isar isar) {
    return isar.encryptedPayloads
        .filter()
        .uploadStatusEqualTo(UploadStatus.pending)
        .or()
        .uploadStatusEqualTo(UploadStatus.failed)
        .count();
  }
}

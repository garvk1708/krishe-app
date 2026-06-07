import 'package:krishe_mrv_courier/features/ble/domain/models/ble_service_state.dart';
import 'package:krishe_mrv_courier/features/storage/domain/models/storage_state.dart';
import 'package:krishe_mrv_courier/features/sync/domain/models/cloud_sync_state.dart';

/// The four visual modes shown on the single agent-facing courier screen.
enum CourierVisualState {
  /// Radar — scanning for nearby kiln nodes.
  scanning,

  /// Circular progress — BLE connect / download in progress.
  syncing,

  /// Green shield — payload safely buffered in local Isar storage.
  buffered,

  /// Cloud icon — uploading opaque payload to the backend.
  uploading,
}

/// Maps provider snapshots to a single [CourierVisualState] for the UI.
abstract final class CourierVisualStateResolver {
  static CourierVisualState resolve({
    required BleServiceState ble,
    required StorageState storage,
    required CloudSyncState sync,
  }) {
    // Cloud upload takes highest priority — agent should see upload feedback.
    if (sync.isUploading || sync.phase == CloudSyncPhase.uploading) {
      return CourierVisualState.uploading;
    }

    // Active BLE ingest (connect, discover, download, ACK).
    if (_isBleSyncing(ble)) {
      return CourierVisualState.syncing;
    }

    // Payload on disk, waiting for connectivity or next sync attempt.
    if (storage.hasBufferedPayloads) {
      return CourierVisualState.buffered;
    }

    return CourierVisualState.scanning;
  }

  static bool _isBleSyncing(BleServiceState ble) {
    return switch (ble.phase) {
      BleWorkflowPhase.requestingPermissions ||
      BleWorkflowPhase.connecting ||
      BleWorkflowPhase.discoveringServices ||
      BleWorkflowPhase.downloading ||
      BleWorkflowPhase.acknowledging ||
      BleWorkflowPhase.completed =>
        // `completed` covers the brief window before Isar persist finishes.
        true,
      _ => false,
    };
  }
}

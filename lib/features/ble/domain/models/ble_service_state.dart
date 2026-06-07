import 'package:flutter_blue_plus/flutter_blue_plus.dart';

/// High-level phases of the blind-courier BLE workflow.
enum BleWorkflowPhase {
  idle,
  requestingPermissions,
  scanning,
  connecting,
  discoveringServices,
  downloading,
  acknowledging,
  completed,
  error,
}

/// Immutable snapshot exposed to the UI layer via Riverpod.
///
/// Kept deliberately simple for Step 3; UI wiring comes in a later iteration.
class BleServiceState {
  const BleServiceState({
    this.phase = BleWorkflowPhase.idle,
    this.discoveredDevices = const [],
    this.connectedDevice,
    this.downloadedBytes = 0,
    this.expectedBytes,
    this.lastError,
    this.statusMessage,
  });

  final BleWorkflowPhase phase;
  final List<ScanResult> discoveredDevices;
  final BluetoothDevice? connectedDevice;

  /// Bytes accumulated so far during an active download.
  final int downloadedBytes;

  /// Total expected bytes from the transport length header, if known.
  final int? expectedBytes;

  final String? lastError;
  final String? statusMessage;

  double? get downloadProgress {
    if (expectedBytes == null || expectedBytes == 0) return null;
    return (downloadedBytes / expectedBytes!).clamp(0.0, 1.0);
  }

  BleServiceState copyWith({
    BleWorkflowPhase? phase,
    List<ScanResult>? discoveredDevices,
    BluetoothDevice? connectedDevice,
    bool clearConnectedDevice = false,
    int? downloadedBytes,
    int? expectedBytes,
    bool clearExpectedBytes = false,
    String? lastError,
    bool clearLastError = false,
    String? statusMessage,
    bool clearStatusMessage = false,
  }) {
    return BleServiceState(
      phase: phase ?? this.phase,
      discoveredDevices: discoveredDevices ?? this.discoveredDevices,
      connectedDevice:
          clearConnectedDevice ? null : (connectedDevice ?? this.connectedDevice),
      downloadedBytes: downloadedBytes ?? this.downloadedBytes,
      expectedBytes:
          clearExpectedBytes ? null : (expectedBytes ?? this.expectedBytes),
      lastError: clearLastError ? null : (lastError ?? this.lastError),
      statusMessage:
          clearStatusMessage ? null : (statusMessage ?? this.statusMessage),
    );
  }
}

/// Result of a completed blind download — opaque bytes only.
class BleDownloadResult {
  const BleDownloadResult({
    required this.deviceId,
    required this.rawBytes,
    this.deviceName,
    this.expectedByteLength,
  });

  final String deviceId;
  final String? deviceName;

  /// Opaque encrypted payload — never decrypted or parsed by the app.
  final List<int> rawBytes;

  /// Length from the transport header, for integrity checks against [rawBytes].
  final int? expectedByteLength;
}

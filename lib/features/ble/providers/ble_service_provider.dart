import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:krishe_mrv_courier/core/constants/ble_constants.dart';
import 'package:krishe_mrv_courier/features/ble/data/payload_chunk_assembler.dart';
import 'package:krishe_mrv_courier/features/ble/domain/models/ble_service_state.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'ble_service_provider.g.dart';

/// Central BLE orchestrator for the KriSHE MRV blind courier.
///
/// Responsibilities (Step 3 scope):
///   • Request platform BLE permissions (Android 12+ and iOS)
///   • Scan for ESP32 kiln nodes
///   • Connect, discover GATT services/characteristics
///   • Subscribe to the payload NOTIFY stream and stitch MTU-sized chunks
///   • Write a receipt ACK so the firmware can clear SPI flash
///
/// The service **never** decrypts or parses the encrypted payload contents.
@Riverpod(keepAlive: true)
class BleService extends _$BleService {
  // ── Internal handles cleaned up on dispose ─────────────────────────────────
  StreamSubscription<List<ScanResult>>? _scanSubscription;
  StreamSubscription<BluetoothConnectionState>? _connectionSubscription;
  StreamSubscription<List<int>>? _payloadSubscription;
  Timer? _firstChunkTimer;

  final PayloadChunkAssembler _assembler = PayloadChunkAssembler();
  Completer<BleDownloadResult>? _downloadCompleter;

  @override
  BleServiceState build() {
    // Ensure BLE resources are released when the provider is disposed.
    ref.onDispose(_dispose);
    return const BleServiceState();
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // PUBLIC API
  // ═══════════════════════════════════════════════════════════════════════════

  /// Requests all BLE-related runtime permissions for the current platform.
  Future<bool> requestPermissions() async {
    _setPhase(
      BleWorkflowPhase.requestingPermissions,
      statusMessage: 'Requesting Bluetooth permissions…',
    );

    try {
      if (Platform.isAndroid) {
        return await _requestAndroidBlePermissions();
      }
      if (Platform.isIOS) {
        return await _requestIosBlePermissions();
      }
      return true;
    } catch (e) {
      _setError('Permission request failed: $e');
      return false;
    }
  }

  /// Starts a BLE scan filtered to KriSHE kiln nodes.
  ///
  /// Discovered devices are pushed into [BleServiceState.discoveredDevices].
  Future<void> startScan() async {
    if (state.phase == BleWorkflowPhase.scanning) return;

    final granted = await requestPermissions();
    if (!granted) return;

    await stopScan();
    _setPhase(
      BleWorkflowPhase.scanning,
      statusMessage: 'Scanning for ${BleConstants.targetDeviceName}…',
    );

    // Listen before starting so we don't miss early advertisements.
    _scanSubscription = FlutterBluePlus.onScanResults.listen(
      (results) {
        for (final result in results) {
          if (!BleConstants.isTargetDevice(result)) continue;

          // Target kiln in range — surface it so the UI auto-connects immediately.
          state = state.copyWith(discoveredDevices: [result]);
          return;
        }
      },
      onError: (Object error) => _setError('Scan error: $error'),
    );

    // Auto-cancel subscription when the scan times out.
    FlutterBluePlus.cancelWhenScanComplete(_scanSubscription!);

    // Open scan (no service UUID filter) — some ESP32 boards only expose the
    // service UUID after connection, but always advertise the device name.
    await FlutterBluePlus.startScan(
      timeout: BleConstants.scanTimeout,
      androidUsesFineLocation: true,
    );
  }

  /// Whether a BLE scan is currently active.
  bool get isScanning => state.phase == BleWorkflowPhase.scanning;

  /// Stops the scan, clears cached results, and starts a fresh scan.
  ///
  /// Used by the refresh control to pick up newly powered-on kiln nodes.
  Future<void> refreshScan() async {
    await stopScan();
    state = state.copyWith(
      discoveredDevices: [],
      clearLastError: true,
      statusMessage: 'Refreshing scan…',
    );
    await startScan();
  }

  /// Stops an active scan and clears the scan subscription.
  Future<void> stopScan() async {
    await FlutterBluePlus.stopScan();
    await _scanSubscription?.cancel();
    _scanSubscription = null;

    if (state.phase == BleWorkflowPhase.scanning) {
      _setPhase(BleWorkflowPhase.idle, statusMessage: 'Scan stopped.');
    }
  }

  /// Connects to [device], discovers services, downloads the opaque payload,
  /// and sends the receipt ACK — the full blind-courier capture flow.
  Future<BleDownloadResult?> capturePayload(BluetoothDevice device) async {
    try {
      print('DEBUG_BLE: capturePayload started for ${device.remoteId.str} (${device.platformName})');
      await stopScan();
      await _connect(device);
      print('DEBUG_BLE: _connect completed');
      await _discoverGatt(device);
      print('DEBUG_BLE: _discoverGatt completed');
      final result = await _downloadPayload(device);
      print('DEBUG_BLE: _downloadPayload completed, byte count: ${result.rawBytes.length}');
      await _sendReceiptAck(device);
      print('DEBUG_BLE: _sendReceiptAck completed');
      _setPhase(
        BleWorkflowPhase.completed,
        statusMessage:
            'Captured ${result.rawBytes.length} opaque bytes from ${device.remoteId.str}.',
      );
      return result;
    } catch (e, stack) {
      print('DEBUG_BLE: capturePayload failed! Error: $e');
      print('DEBUG_BLE: StackTrace: $stack');
      _setError('Capture failed: $e');
      return null;
    } finally {
      print('DEBUG_BLE: capturePayload finally block — triggering disconnect');
      await _disconnect(device);
    }
  }

  /// Gracefully disconnect from the currently connected device, if any.
  Future<void> disconnect() async {
    final device = state.connectedDevice;
    if (device != null) {
      await _disconnect(device);
    }
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // PERMISSIONS
  // ═══════════════════════════════════════════════════════════════════════════

  /// Android 12+ (API 31) requires [BLUETOOTH_SCAN] and [BLUETOOTH_CONNECT].
  /// Older Android versions still need fine location for BLE scanning.
  Future<bool> _requestAndroidBlePermissions() async {
    final permissions = <Permission>[
      Permission.bluetoothScan,
      Permission.bluetoothConnect,
      // Pre-Android-12 scanning still requires location permission.
      Permission.locationWhenInUse,
    ];

    final statuses = await permissions.request();

    final scanGranted = statuses[Permission.bluetoothScan]?.isGranted ?? false;
    final connectGranted =
        statuses[Permission.bluetoothConnect]?.isGranted ?? false;
    final locationGranted =
        statuses[Permission.locationWhenInUse]?.isGranted ?? false;

    // On Android 12+, location is not strictly required if scan/connect granted.
    final ok = scanGranted && connectGranted && locationGranted;
    if (!ok) {
      _setError(
        'Bluetooth permissions denied. '
        'Grant Nearby Devices and Location access in system settings.',
      );
    }
    return ok;
  }

  /// iOS shows the Bluetooth permission dialog when BLE is first accessed.
  /// We also request location-when-in-use for parity with field-test builds.
  Future<bool> _requestIosBlePermissions() async {
    final status = await Permission.bluetooth.request();
    if (!status.isGranted) {
      _setError('Bluetooth permission denied on iOS.');
      return false;
    }
    return true;
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // CONNECTION LIFECYCLE
  // ═══════════════════════════════════════════════════════════════════════════

  Future<void> _connect(BluetoothDevice device) async {
    _setPhase(
      BleWorkflowPhase.connecting,
      connectedDevice: device,
      statusMessage: 'Connecting to ${device.platformName}…',
    );

    print('DEBUG_BLE: _connect initiating device.connect for ${device.remoteId.str}');
    await device.connect(
      timeout: const Duration(seconds: 15),
      autoConnect: false,
    );
    print('DEBUG_BLE: device.connect resolved');

    final currentConnectionState = await device.connectionState.first;
    print('DEBUG_BLE: connectionState verified as: $currentConnectionState');
    if (currentConnectionState != BluetoothConnectionState.connected) {
      throw StateError('Failed to establish Bluetooth connection to ${device.platformName}.');
    }

    // Negotiate a larger ATT MTU to reduce chunk count for ~32 KB payloads.
    if (Platform.isAndroid) {
      try {
        print('DEBUG_BLE: Requesting MTU size ${BleConstants.requestedMtu}');
        final mtu = await device.requestMtu(BleConstants.requestedMtu);
        print('DEBUG_BLE: MTU negotiation resolved to size: $mtu');
      } catch (e) {
        // MTU negotiation is best-effort; default MTU still works.
        print('DEBUG_BLE: MTU negotiation failed ($e) — continuing with default MTU.');
      }
    }

    _connectionSubscription = device.connectionState.listen((connectionState) {
      print('DEBUG_BLE: connectionState broadcast event: $connectionState');
      if (connectionState == BluetoothConnectionState.disconnected) {
        print('DEBUG_BLE: Disconnection broadcast detected during active capture');
        _downloadCompleter?.completeError(
          StateError('Device disconnected during transfer.'),
        );
      }
    });
  }

  Future<void> _discoverGatt(BluetoothDevice device) async {
    _setPhase(
      BleWorkflowPhase.discoveringServices,
      statusMessage: 'Discovering GATT services…',
    );

    final services = await device.discoverServices();
    final kilnService = services.where(
      (s) => s.uuid == Guid(BleConstants.serviceUuid),
    );

    if (kilnService.isEmpty) {
      throw StateError(
        'Kiln GATT service ${BleConstants.serviceUuid} not found on device.',
      );
    }
  }

  Future<void> _disconnect(BluetoothDevice device) async {
    await _payloadSubscription?.cancel();
    _payloadSubscription = null;
    await _connectionSubscription?.cancel();
    _connectionSubscription = null;

    try {
      await device.disconnect();
    } catch (_) {
      // Already disconnected — safe to ignore.
    }

    state = state.copyWith(clearConnectedDevice: true);
    if (state.phase != BleWorkflowPhase.error &&
        state.phase != BleWorkflowPhase.completed) {
      _setPhase(BleWorkflowPhase.idle);
    }
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // PAYLOAD DOWNLOAD (chunk stitching)
  // ═══════════════════════════════════════════════════════════════════════════

  Future<BleDownloadResult> _downloadPayload(BluetoothDevice device) async {
    _assembler.reset();
    _downloadCompleter = Completer<BleDownloadResult>();

    _setPhase(
      BleWorkflowPhase.downloading,
      downloadedBytes: 0,
      clearExpectedBytes: true,
      statusMessage: 'Downloading opaque payload…',
    );

    final characteristic = await _findCharacteristic(
      device,
      BleConstants.payloadCharacteristicUuid,
    );
    print('DEBUG_BLE: Found payload characteristic: ${characteristic.uuid}');

    print('DEBUG_BLE: Listening to characteristic.onValueReceived');
    _payloadSubscription = characteristic.onValueReceived.listen(
      _onPayloadChunk,
      onError: (Object error) {
        print('DEBUG_BLE: onValueReceived error: $error');
        if (!(_downloadCompleter?.isCompleted ?? true)) {
          _downloadCompleter!.completeError(error);
        }
      },
      cancelOnError: true,
    );

    // Ensure notifications are enabled before the firmware starts streaming.
    print('DEBUG_BLE: Enabling characteristic notifications');
    final notifySuccess = await characteristic.setNotifyValue(true);
    print('DEBUG_BLE: Characteristic notifications enabled, success = $notifySuccess');

    // Give the Android/iOS BLE stack 500ms to register CCCD notifications before starting the stream
    print('DEBUG_BLE: Waiting 500ms for notify CCCD to settle');
    await Future<void>.delayed(const Duration(milliseconds: 500));

    // Optional: tell firmware to begin streaming (if your ESP32 expects a trigger).
    print('DEBUG_BLE: Sending start transfer write trigger');
    await _signalTransferStart(device);
    print('DEBUG_BLE: Start transfer trigger written');

    // Timeout if no chunks are received within 5 seconds of requesting transfer
    print('DEBUG_BLE: Starting 5-second first chunk timer');
    _firstChunkTimer = Timer(const Duration(seconds: 5), () {
      print('DEBUG_BLE: First-chunk 5s timer expired! accumulatedBytes = ${_assembler.accumulatedBytes}');
      if (!(_downloadCompleter?.isCompleted ?? true) && _assembler.accumulatedBytes == 0) {
        print('DEBUG_BLE: Timing out capture due to no data received');
        _downloadCompleter?.completeError(
          TimeoutException(
            'No data received. Ensure a payload is buffered on the ESP32 (press EN/RST).',
          ),
        );
      }
    });

    try {
      print('DEBUG_BLE: Waiting for download completion future...');
      // Wait for the assembler to reach the declared total length or time out.
      final result = await _downloadCompleter!.future.timeout(
        BleConstants.downloadTimeout,
        onTimeout: () => throw TimeoutException(
          'Payload download timed out after '
          '${BleConstants.downloadTimeout.inSeconds}s.',
        ),
      );

      print('DEBUG_BLE: Download completed. Disabling notifications');
      await characteristic.setNotifyValue(false);
      return result;
    } finally {
      print('DEBUG_BLE: _downloadPayload finally block — cancelling timer');
      _firstChunkTimer?.cancel();
      _firstChunkTimer = null;
    }
  }

  /// Called for every MTU-sized NOTIFY chunk from the ESP32.
  void _onPayloadChunk(List<int> chunk) {
    print('DEBUG_BLE: _onPayloadChunk triggered! Chunk length: ${chunk.length}');
    try {
      if (_assembler.accumulatedBytes == 0) {
        print('DEBUG_BLE: First chunk received! Cancelling first-chunk timer.');
        _firstChunkTimer?.cancel();
        _firstChunkTimer = null;
      }
      
      _assembler.addChunk(chunk);
      print('DEBUG_BLE: Chunk appended. Current accumulated: ${_assembler.accumulatedBytes} / ${_assembler.expectedTotalBytes}');

      state = state.copyWith(
        downloadedBytes: _assembler.accumulatedBytes,
        expectedBytes: _assembler.expectedTotalBytes,
      );

      if (_assembler.isComplete) {
        print('DEBUG_BLE: Opaque payload assembly complete!');
        final payload = _assembler.buildPayload();
        if (payload == null) {
          print('DEBUG_BLE: Error: Assembler reported complete but payload is null!');
          _downloadCompleter?.completeError(
            StateError('Assembler reported complete but payload is null.'),
          );
          return;
        }

        final device = state.connectedDevice;
        _downloadCompleter?.complete(
          BleDownloadResult(
            deviceId: device?.remoteId.str ?? 'unknown',
            deviceName: device?.platformName,
            rawBytes: payload,
            expectedByteLength: _assembler.expectedTotalBytes,
          ),
        );
      }
    } catch (e) {
      print('DEBUG_BLE: Exception inside _onPayloadChunk: $e');
      _downloadCompleter?.completeError(e);
    }
  }

  /// Writes a single-byte ACK so the ESP32 can erase its SPI flash.
  Future<void> _sendReceiptAck(BluetoothDevice device) async {
    _setPhase(
      BleWorkflowPhase.acknowledging,
      statusMessage: 'Sending receipt ACK to kiln…',
    );

    final ackCharacteristic = await _findCharacteristic(
      device,
      BleConstants.ackCharacteristicUuid,
    );

    await ackCharacteristic.write(
      BleConstants.receiptAckBytes,
      withoutResponse: false,
    );
  }

  /// Writes a start command to the optional control characteristic.
  ///
  /// Skip silently if the characteristic is absent — some firmware auto-starts
  /// streaming immediately after NOTIFY subscription.
  Future<void> _signalTransferStart(BluetoothDevice device) async {
    try {
      final control = await _tryFindCharacteristic(
        device,
        BleConstants.controlCharacteristicUuid,
      );
      if (control != null) {
        await control.write([0x01], withoutResponse: false);
      }
    } catch (_) {
      debugPrint('Control characteristic not present — assuming auto-start.');
    }
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // GATT HELPERS
  // ═══════════════════════════════════════════════════════════════════════════

  Future<BluetoothCharacteristic> _findCharacteristic(
    BluetoothDevice device,
    String uuid, {
    bool required = true,
  }) async {
    final characteristic = await _tryFindCharacteristic(device, uuid);
    if (characteristic == null && required) {
      throw StateError('GATT characteristic $uuid not found.');
    }
    return characteristic!;
  }

  Future<BluetoothCharacteristic?> _tryFindCharacteristic(
    BluetoothDevice device,
    String uuid,
  ) async {
    final services = device.servicesList.isNotEmpty
        ? device.servicesList
        : (await device.discoverServices());

    for (final service in services) {
      for (final characteristic in service.characteristics) {
        if (characteristic.uuid == Guid(uuid)) {
          return characteristic;
        }
      }
    }
    return null;
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // STATE HELPERS
  // ═══════════════════════════════════════════════════════════════════════════

  void _setPhase(
    BleWorkflowPhase phase, {
    List<ScanResult>? discoveredDevices,
    BluetoothDevice? connectedDevice,
    int? downloadedBytes,
    int? expectedBytes,
    bool clearExpectedBytes = false,
    String? statusMessage,
    bool clearStatusMessage = false,
  }) {
    state = state.copyWith(
      phase: phase,
      discoveredDevices: discoveredDevices,
      connectedDevice: connectedDevice,
      downloadedBytes: downloadedBytes,
      expectedBytes: expectedBytes,
      clearExpectedBytes: clearExpectedBytes,
      statusMessage: statusMessage,
      clearStatusMessage: clearStatusMessage,
      clearLastError: true,
    );
  }

  void _setError(String message) {
    state = state.copyWith(
      phase: BleWorkflowPhase.error,
      lastError: message,
      statusMessage: message,
    );
  }

  Future<void> _dispose() async {
    await stopScan();
    await _payloadSubscription?.cancel();
    await _connectionSubscription?.cancel();
    _assembler.reset();
  }
}

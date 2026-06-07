import 'package:flutter_blue_plus/flutter_blue_plus.dart';

/// BLE UUIDs and protocol constants shared between the Flutter app and ESP32.
///
/// The app treats payload bytes as opaque; only transport-level framing is
/// interpreted here (length header, ACK byte).
abstract final class BleConstants {
  // ── Device discovery ───────────────────────────────────────────────────────

  /// Exact BLE advertised name of the field kiln node.
  ///
  /// When this device appears during a scan, the app auto-connects immediately
  /// with no user prompt (strict 1-tap UX).
  static const String targetDeviceName = 'KriSHE_Kiln_042';

  /// Primary GATT service UUID exposed by the ESP32 kiln node.
  static const String serviceUuid = '4fafc201-1fb5-459e-8fcc-c5c9c331914b';

  // ── Characteristics ────────────────────────────────────────────────────────

  /// NOTIFY characteristic — firmware streams encrypted payload chunks here.
  static const String payloadCharacteristicUuid =
      'beb5483e-36e1-4688-b7f5-ea07361b26a8';

  /// WRITE characteristic — app sends receipt ACK so firmware can erase flash.
  static const String ackCharacteristicUuid =
      'beb5483e-36e1-4688-b7f5-ea07361b26a9';

  /// Optional READ/WRITE characteristic to request transfer start (if needed).
  static const String controlCharacteristicUuid =
      'beb5483e-36e1-4688-b7f5-ea07361b26aa';

  // ── Transport framing (NOT payload parsing) ────────────────────────────────

  /// First chunk begins with a 4-byte little-endian uint32 total payload length.
  ///
  /// This is **transport metadata** from the firmware, not decryption.
  static const int lengthHeaderBytes = 4;

  /// Maximum payload size the firmware may store in SPI flash (~32 KB).
  static const int maxPayloadBytes = 32 * 1024;

  /// Single-byte value written to [ackCharacteristicUuid] after successful save.
  static const List<int> receiptAckBytes = [0x01];

  // ── Connection tuning ──────────────────────────────────────────────────────

  /// Requested ATT MTU — larger MTU means fewer round-trips for ~32 KB blobs.
  static const int requestedMtu = 517;

  /// How long to scan before giving up (seconds).
  static const Duration scanTimeout = Duration(seconds: 15);

  /// How long to wait for the full payload after subscribing to NOTIFY.
  static const Duration downloadTimeout = Duration(minutes: 2);

  // ── Discovery helpers ──────────────────────────────────────────────────────

  /// `true` when [result] is the configured [targetDeviceName].
  static bool isTargetDevice(ScanResult result) {
    final platformName = result.device.platformName;
    final advName = result.advertisementData.advName;
    return platformName == targetDeviceName || advName == targetDeviceName;
  }
}

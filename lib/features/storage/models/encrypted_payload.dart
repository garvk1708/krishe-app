import 'dart:convert';
import 'dart:typed_data';

import 'package:isar/isar.dart';

part 'encrypted_payload.g.dart';

/// Lifecycle of a captured payload on its journey from kiln → phone → cloud.
enum UploadStatus {
  /// Saved locally; waiting for network.
  pending,

  /// A Dio upload is in flight.
  uploading,

  /// Backend acknowledged receipt.
  uploaded,

  /// Upload failed after retries; will be retried later.
  failed,
}

/// Offline record for a single cryptographically signed kiln payload.
///
/// The app is a **blind courier**: it never decrypts or inspects [rawBytes].
/// The opaque blob is stored as-is and forwarded to the backend verbatim.
@collection
class EncryptedPayload {
  /// Default constructor required by Isar code generation.
  EncryptedPayload();

  /// Auto-incrementing primary key assigned by Isar.
  Id id = Isar.autoIncrement;

  // ── Opaque payload (never parsed by the app) ───────────────────────────────

  /// Raw encrypted bytes exactly as received over BLE.
  ///
  /// Isar persists this as a byte list. Treat it strictly as an opaque blob.
  late List<int> rawBytes;

  // ── Provenance / bookkeeping ─────────────────────────────────────────────

  /// Stable identifier of the ESP32 node (BLE device id or hardware serial).
  late String deviceId;

  /// Human-readable BLE advertised name, if available.
  String? deviceName;

  /// Monotonic local timestamp when the payload was fully received.
  @Index()
  late DateTime receivedAt;

  /// Whether the ESP32 flash was cleared after we sent the ACK characteristic.
  bool hardwareAcknowledged = false;

  /// Expected byte length reported by the ESP32 transport header (metadata only).
  int? expectedByteLength;

  /// SHA-256 or similar checksum supplied by firmware, if any (optional).
  String? firmwareChecksum;

  // ── Upload tracking ────────────────────────────────────────────────────────

  @enumerated
  @Index()
  UploadStatus uploadStatus = UploadStatus.pending;

  /// Number of upload attempts (for exponential backoff in a later step).
  int uploadAttempts = 0;

  /// Last error message from a failed Dio upload, if any.
  String? lastUploadError;

  /// UTC timestamp of the last successful cloud upload.
  DateTime? uploadedAt;

  // ── Convenience helpers (transport only, NOT decryption) ─────────────────

  /// Base64 encoding of [rawBytes] for REST upload bodies.
  ///
  /// The backend receives the same opaque bytes; this is purely a wire format.
  @ignore
  String get base64Payload => base64Encode(rawBytes);

  /// Size of the opaque blob in bytes.
  @ignore
  int get byteLength => rawBytes.length;

  /// Factory for creating a new local record right after a BLE download.
  factory EncryptedPayload.fromBleTransfer({
    required String deviceId,
    required Uint8List rawBytes,
    String? deviceName,
    int? expectedByteLength,
    String? firmwareChecksum,
    bool hardwareAcknowledged = false,
  }) {
    return EncryptedPayload()
      ..deviceId = deviceId
      ..deviceName = deviceName
      ..rawBytes = rawBytes.toList()
      ..receivedAt = DateTime.now().toUtc()
      ..expectedByteLength = expectedByteLength
      ..firmwareChecksum = firmwareChecksum
      ..hardwareAcknowledged = hardwareAcknowledged
      ..uploadStatus = UploadStatus.pending
      ..uploadAttempts = 0;
  }
}

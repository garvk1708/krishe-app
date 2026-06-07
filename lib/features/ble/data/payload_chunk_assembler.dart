import 'dart:typed_data';

import 'package:krishe_mrv_courier/core/constants/ble_constants.dart';

/// Stitches NOTIFY chunks from the ESP32 into one contiguous byte buffer.
///
/// The firmware protocol (transport layer only):
///   1. The **first** notification contains a 4-byte little-endian `uint32`
///      total length, followed by the first slice of opaque payload bytes.
///   2. Subsequent notifications append raw payload slices until
///      `buffer.length == totalLength`.
///
/// The assembler never inspects the encrypted content — only byte counts.
class PayloadChunkAssembler {
  int? _expectedTotalBytes;
  final BytesBuilder _buffer = BytesBuilder(copy: false);

  /// Whether the transport length header has been consumed.
  bool get hasHeader => _expectedTotalBytes != null;

  /// Declared total opaque payload size from the firmware header.
  int? get expectedTotalBytes => _expectedTotalBytes;

  /// Bytes accumulated so far (payload only, excluding the 4-byte header).
  int get accumulatedBytes => _buffer.length;

  /// Append one NOTIFY chunk. Throws if the declared length exceeds the cap.
  void addChunk(List<int> chunk) {
    if (chunk.isEmpty) return;

    if (_expectedTotalBytes == null) {
      _parseLengthHeader(chunk);
      return;
    }

    _buffer.add(chunk);
    _validateBounds();
  }

  /// `true` when we have received the full opaque payload.
  bool get isComplete =>
      _expectedTotalBytes != null && _buffer.length >= _expectedTotalBytes!;

  /// Returns the stitched opaque payload, trimmed to the declared length.
  ///
  /// Returns `null` if the transfer is not yet complete.
  Uint8List? buildPayload() {
    if (!isComplete || _expectedTotalBytes == null) return null;
    final bytes = _buffer.toBytes();
    return Uint8List.fromList(bytes.sublist(0, _expectedTotalBytes!));
  }

  void reset() {
    _expectedTotalBytes = null;
    _buffer.clear();
  }

  // ── Private helpers ────────────────────────────────────────────────────────

  void _parseLengthHeader(List<int> chunk) {
    if (chunk.length < BleConstants.lengthHeaderBytes) {
      throw PayloadChunkAssemblerException(
        'First chunk too short for length header '
        '(got ${chunk.length}, need ${BleConstants.lengthHeaderBytes}).',
      );
    }

    final header = ByteData.sublistView(
      Uint8List.fromList(chunk.sublist(0, BleConstants.lengthHeaderBytes)),
    );
    _expectedTotalBytes = header.getUint32(0, Endian.little);

    if (_expectedTotalBytes! <= 0 ||
        _expectedTotalBytes! > BleConstants.maxPayloadBytes) {
      throw PayloadChunkAssemblerException(
        'Invalid payload length from firmware: $_expectedTotalBytes bytes '
        '(max ${BleConstants.maxPayloadBytes}).',
      );
    }

  // Remaining bytes in the first chunk are already payload data.
    if (chunk.length > BleConstants.lengthHeaderBytes) {
      _buffer.add(chunk.sublist(BleConstants.lengthHeaderBytes));
    }
  }

  void _validateBounds() {
    if (_expectedTotalBytes != null &&
        _buffer.length > _expectedTotalBytes!) {
      throw PayloadChunkAssemblerException(
        'Received more bytes ($_buffer.length) than declared '
        '($_expectedTotalBytes).',
      );
    }
  }
}

class PayloadChunkAssemblerException implements Exception {
  PayloadChunkAssemblerException(this.message);
  final String message;

  @override
  String toString() => 'PayloadChunkAssemblerException: $message';
}

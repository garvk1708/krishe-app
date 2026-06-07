import 'dart:convert';

import 'package:flutter/foundation.dart';

/// Encodes opaque payload bytes on a background isolate.
///
/// A ~32 KB blob can stall a frame if Base64-encoded synchronously on the UI
/// isolate during cloud upload. [encodePayloadOffMain] keeps the courier screen
/// responsive.
Future<String> encodePayloadOffMain(List<int> rawBytes) {
  return compute(_base64Encode, rawBytes);
}

String _base64Encode(List<int> rawBytes) => base64Encode(rawBytes);

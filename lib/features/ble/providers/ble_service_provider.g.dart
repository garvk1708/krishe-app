// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ble_service_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$bleServiceHash() => r'90fd0042423639013064f810ca37cf0a02c6076c';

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
///
/// Copied from [BleService].
@ProviderFor(BleService)
final bleServiceProvider =
    NotifierProvider<BleService, BleServiceState>.internal(
  BleService.new,
  name: r'bleServiceProvider',
  debugGetCreateSourceHash:
      const bool.fromEnvironment('dart.vm.product') ? null : _$bleServiceHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$BleService = Notifier<BleServiceState>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member

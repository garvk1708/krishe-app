// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cloud_sync_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$cloudSyncHash() => r'ae9a5456531ead3bc6977cd9e5fe36926bf83fc6';

/// Uploads buffered Isar payloads to the cloud backend via REST.
///
/// The courier remains **blind**: only Base64-encoded opaque bytes are POSTed.
/// Offline / connectivity errors are handled gracefully — payloads stay in Isar
/// and will be retried on the next [syncPending] call.
///
/// Copied from [CloudSync].
@ProviderFor(CloudSync)
final cloudSyncProvider = NotifierProvider<CloudSync, CloudSyncState>.internal(
  CloudSync.new,
  name: r'cloudSyncProvider',
  debugGetCreateSourceHash:
      const bool.fromEnvironment('dart.vm.product') ? null : _$cloudSyncHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$CloudSync = Notifier<CloudSyncState>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member

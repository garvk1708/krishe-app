// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'isar_storage_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$isarStorageHash() => r'cb38b8427a3e92cae3ec962dcb6ca8a8ea56c7c6';

/// Manages the local Isar database for opaque kiln payloads.
///
/// Responsibilities:
///   • Lazily open Isar on a background microtask (never blocks first frame)
///   • Persist [List<int>] blobs received from BLE without parsing them
///   • Delete records once the cloud backend confirms receipt
///
/// Copied from [IsarStorage].
@ProviderFor(IsarStorage)
final isarStorageProvider =
    NotifierProvider<IsarStorage, StorageState>.internal(
  IsarStorage.new,
  name: r'isarStorageProvider',
  debugGetCreateSourceHash:
      const bool.fromEnvironment('dart.vm.product') ? null : _$isarStorageHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$IsarStorage = Notifier<StorageState>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member

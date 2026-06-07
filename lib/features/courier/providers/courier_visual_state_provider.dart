import 'package:krishe_mrv_courier/features/ble/providers/ble_service_provider.dart';
import 'package:krishe_mrv_courier/features/courier/domain/models/courier_visual_state.dart';
import 'package:krishe_mrv_courier/features/storage/providers/isar_storage_provider.dart';
import 'package:krishe_mrv_courier/features/sync/providers/cloud_sync_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'courier_visual_state_provider.g.dart';

/// Derived visual state consumed by [CourierScreen].
///
/// Recomputes whenever BLE, storage, or sync providers change.
@riverpod
CourierVisualState courierVisualState(CourierVisualStateRef ref) {
  final ble = ref.watch(bleServiceProvider);
  final storage = ref.watch(isarStorageProvider);
  final sync = ref.watch(cloudSyncProvider);

  return CourierVisualStateResolver.resolve(
    ble: ble,
    storage: storage,
    sync: sync,
  );
}

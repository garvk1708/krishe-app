import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:krishe_mrv_courier/core/constants/ble_constants.dart';
import 'package:krishe_mrv_courier/core/theme/app_theme.dart';
import 'package:krishe_mrv_courier/features/ble/domain/models/ble_service_state.dart';
import 'package:krishe_mrv_courier/features/ble/providers/ble_service_provider.dart';
import 'package:krishe_mrv_courier/features/courier/domain/models/courier_visual_state.dart';
import 'package:krishe_mrv_courier/features/courier/presentation/widgets/courier_state_display.dart';
import 'package:krishe_mrv_courier/features/courier/providers/courier_visual_state_provider.dart';
import 'package:krishe_mrv_courier/features/storage/domain/models/storage_state.dart';
import 'package:krishe_mrv_courier/features/storage/providers/isar_storage_provider.dart';
import 'package:krishe_mrv_courier/features/sync/domain/models/cloud_sync_state.dart';
import 'package:krishe_mrv_courier/features/sync/providers/cloud_sync_provider.dart';

/// Single agent-facing screen for the blind courier workflow.
class CourierScreen extends ConsumerStatefulWidget {
  const CourierScreen({super.key});

  @override
  ConsumerState<CourierScreen> createState() => _CourierScreenState();
}

class _CourierScreenState extends ConsumerState<CourierScreen> {
  bool _captureInFlight = false;
  bool _scanManuallyEnabled = false;
  String? _lastCapturedDeviceId;

  @override
  Widget build(BuildContext context) {
    final ble = ref.watch(bleServiceProvider);
    final storage = ref.watch(isarStorageProvider);
    final sync = ref.watch(cloudSyncProvider);
    final visualState = ref.watch(courierVisualStateProvider);
    final isScanning = ble.phase == BleWorkflowPhase.scanning;

    ref.listen<CourierVisualState>(courierVisualStateProvider, (previous, next) {
      if (previous != null && previous != next) {
        _triggerHaptic(next);
      }
    });

    ref.listen<BleServiceState>(bleServiceProvider, (previous, next) {
      _handleBlePhaseChange(previous, next);
    });

    ref.listen<StorageState>(isarStorageProvider, (previous, next) {
      if (next.bufferedCount > 0 && !ref.read(cloudSyncProvider).isUploading) {
        Future.microtask(
          () => ref.read(cloudSyncProvider.notifier).syncPending(),
        );
      }
    });

    ref.listen<CloudSyncState>(cloudSyncProvider, (previous, next) {
      if (previous?.isUploading == true &&
          !next.isUploading &&
          next.phase != CloudSyncPhase.offline) {
        _lastCapturedDeviceId = null;
        if (_scanManuallyEnabled) {
          Future.microtask(_startScanning);
        }
      }
    });

    final subtitle = _buildSubtitle(ble: ble, storage: storage, sync: sync);

    return Scaffold(
      backgroundColor: AppColors.charcoal,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const _BrandHeader(),
                      const SizedBox(height: 28),
                      CourierStateDisplay(
                        state: visualState,
                        syncProgress: ble.downloadProgress,
                        subtitle: subtitle,
                        bufferedCount: storage.bufferedCount,
                      ),
                      const SizedBox(height: 20),
                      _StatusFooter(
                        visualState: visualState,
                        ble: ble,
                        storage: storage,
                        sync: sync,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              child: _ScanControls(
                isScanning: isScanning,
                captureInFlight: _captureInFlight,
                onToggleScan: _toggleScan,
                onRefresh: _refreshScan,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _startScanning() {
    Future.microtask(() {
      ref.read(bleServiceProvider.notifier).startScan();
    });
  }

  void _toggleScan() {
    final bleNotifier = ref.read(bleServiceProvider.notifier);

    if (bleNotifier.isScanning) {
      _scanManuallyEnabled = false;
      bleNotifier.stopScan();
      HapticFeedback.lightImpact();
      return;
    }

    if (_captureInFlight) return;

    _scanManuallyEnabled = true;
    _startScanning();
    HapticFeedback.mediumImpact();
  }

  void _refreshScan() {
    if (_captureInFlight) return;

    _lastCapturedDeviceId = null;
    _scanManuallyEnabled = true;

    Future.microtask(() async {
      await ref.read(bleServiceProvider.notifier).refreshScan();
    });

    HapticFeedback.selectionClick();
  }

  void _handleBlePhaseChange(BleServiceState? previous, BleServiceState next) {
    if (!_captureInFlight &&
        _scanManuallyEnabled &&
        next.phase == BleWorkflowPhase.scanning) {
      final target = next.discoveredDevices
          .where(BleConstants.isTargetDevice)
          .firstOrNull;
      if (target == null) return;

      final candidate = target.device;
      final deviceId = candidate.remoteId.str;

      if (_lastCapturedDeviceId == deviceId) return;

      _captureInFlight = true;
      _lastCapturedDeviceId = deviceId;

      Future.microtask(() async {
        try {
          final result = await ref
              .read(bleServiceProvider.notifier)
              .capturePayload(candidate);

          if (result != null && mounted) {
            await ref
                .read(isarStorageProvider.notifier)
                .saveFromBleTransfer(result);

            Future.microtask(
              () => ref.read(cloudSyncProvider.notifier).syncPending(),
            );
          }
        } finally {
          _captureInFlight = false;
          if (mounted && _scanManuallyEnabled) {
            Future.microtask(_startScanning);
          }
        }
      });
    }

    if (next.phase == BleWorkflowPhase.completed) {
      _lastCapturedDeviceId = null;
    }
  }

  void _triggerHaptic(CourierVisualState state) {
    switch (state) {
      case CourierVisualState.scanning:
        HapticFeedback.selectionClick();
      case CourierVisualState.syncing:
        HapticFeedback.lightImpact();
      case CourierVisualState.buffered:
        HapticFeedback.mediumImpact();
      case CourierVisualState.uploading:
        HapticFeedback.heavyImpact();
    }
  }

  String _buildSubtitle({
    required BleServiceState ble,
    required StorageState storage,
    required CloudSyncState sync,
  }) {
    if (sync.statusMessage != null && sync.isUploading) {
      return sync.statusMessage!;
    }
    if (ble.statusMessage != null && _isBleActive(ble)) {
      return ble.statusMessage!;
    }
    if (sync.isOffline) {
      return sync.statusMessage ?? 'Offline — data is safe on device.';
    }
    if (storage.hasBufferedPayloads) {
      final count = storage.bufferedCount;
      final label = count == 1 ? 'payload' : 'payloads';
      return '$count $label secured locally. Waiting for network…';
    }
    if (ble.phase == BleWorkflowPhase.scanning) {
      return 'Searching for ${BleConstants.targetDeviceName}…';
    }
    if (ble.phase == BleWorkflowPhase.idle) {
      return 'Tap Start Scan to search for ${BleConstants.targetDeviceName}.';
    }
    return 'Ready to collect signed kiln data.';
  }

  bool _isBleActive(BleServiceState ble) {
    return switch (ble.phase) {
      BleWorkflowPhase.requestingPermissions ||
      BleWorkflowPhase.connecting ||
      BleWorkflowPhase.discoveringServices ||
      BleWorkflowPhase.downloading ||
      BleWorkflowPhase.acknowledging ||
      BleWorkflowPhase.completed =>
        true,
      _ => false,
    };
  }
}

// ── Scan controls ────────────────────────────────────────────────────────────

class _ScanControls extends StatelessWidget {
  const _ScanControls({
    required this.isScanning,
    required this.captureInFlight,
    required this.onToggleScan,
    required this.onRefresh,
  });

  final bool isScanning;
  final bool captureInFlight;
  final VoidCallback onToggleScan;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    final toggleLabel = isScanning ? 'Stop Scan' : 'Start Scan';
    final toggleIcon = isScanning ? Icons.stop_circle_outlined : Icons.radar;

    return Row(
      children: [
        Expanded(
          flex: 3,
          child: FilledButton.icon(
            onPressed: captureInFlight && !isScanning ? null : onToggleScan,
            icon: Icon(toggleIcon),
            label: Text(toggleLabel),
            style: FilledButton.styleFrom(
              backgroundColor:
                  isScanning ? AppColors.errorRed : AppColors.neonCyan,
              foregroundColor: AppColors.charcoal,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        IconButton.filled(
          onPressed: captureInFlight ? null : onRefresh,
          icon: const Icon(Icons.refresh),
          tooltip: 'Refresh — detect newly on devices',
          style: IconButton.styleFrom(
            backgroundColor: AppColors.surfaceElevated,
            foregroundColor: AppColors.electricGreen,
            padding: const EdgeInsets.all(14),
          ),
        ),
      ],
    );
  }
}

// ── Brand + status ─────────────────────────────────────────────────────────────

class _BrandHeader extends StatelessWidget {
  const _BrandHeader();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'KRISHE MRV',
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: AppColors.neonCyan,
                fontSize: 13,
                letterSpacing: 4,
              ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 4),
        Text(
          'COURIER',
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: AppColors.electricGreen,
                fontSize: 11,
                letterSpacing: 6,
              ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _StatusFooter extends StatelessWidget {
  const _StatusFooter({
    required this.visualState,
    required this.ble,
    required this.storage,
    required this.sync,
  });

  final CourierVisualState visualState;
  final BleServiceState ble;
  final StorageState storage;
  final CloudSyncState sync;

  @override
  Widget build(BuildContext context) {
    final error = ble.lastError ?? sync.lastError ?? storage.lastError;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (visualState == CourierVisualState.syncing &&
              ble.expectedBytes != null) ...[
            Text(
              '${_formatBytes(ble.downloadedBytes)} / ${_formatBytes(ble.expectedBytes!)}',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.neonCyan,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
          ],
          if (visualState == CourierVisualState.buffered) ...[
            Text(
              '${storage.bufferedCount} buffered',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.electricGreen,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
          ],
          if (error != null)
            Text(
              error,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.errorRed,
                  ),
              textAlign: TextAlign.center,
            ),
        ],
      ),
    );
  }

  String _formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    return '${(bytes / 1024).toStringAsFixed(1)} KB';
  }
}

// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:krishe_mrv_courier/core/constants/ble_constants.dart';
// import 'package:krishe_mrv_courier/core/services/api_service.dart';
// import 'package:krishe_mrv_courier/core/theme/app_theme.dart';
// import 'package:krishe_mrv_courier/features/ble/domain/models/ble_service_state.dart';
// import 'package:krishe_mrv_courier/features/ble/providers/ble_service_provider.dart';
// import 'package:krishe_mrv_courier/features/courier/domain/models/courier_visual_state.dart';
// import 'package:krishe_mrv_courier/features/courier/presentation/widgets/courier_state_display.dart';
// import 'package:krishe_mrv_courier/features/courier/providers/courier_visual_state_provider.dart';
// import 'package:krishe_mrv_courier/features/storage/domain/models/storage_state.dart';
// import 'package:krishe_mrv_courier/features/storage/providers/isar_storage_provider.dart';
// import 'package:krishe_mrv_courier/features/sync/domain/models/cloud_sync_state.dart';
// import 'package:krishe_mrv_courier/features/sync/providers/cloud_sync_provider.dart';
// import 'package:krishe_mrv_courier/features/sync/providers/webhook_url_provider.dart';

// /// Single agent-facing screen for the blind courier workflow.
// class CourierScreen extends ConsumerStatefulWidget {
//   const CourierScreen({super.key});

//   @override
//   ConsumerState<CourierScreen> createState() => _CourierScreenState();
// }

// class _CourierScreenState extends ConsumerState<CourierScreen> {
//   bool _captureInFlight = false;
//   bool _scanManuallyEnabled = false;
//   String? _lastCapturedDeviceId;

//   late final TextEditingController _webhookController;
//   late final FocusNode _webhookFocusNode;

//   @override
//   void initState() {
//     super.initState();
//     _webhookController = TextEditingController(text: ApiService.WEBHOOK_URL);
//     _webhookFocusNode = FocusNode();
//   }

//   @override
//   void dispose() {
//     _webhookController.dispose();
//     _webhookFocusNode.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     final ble = ref.watch(bleServiceProvider);
//     final storage = ref.watch(isarStorageProvider);
//     final sync = ref.watch(cloudSyncProvider);
//     final visualState = ref.watch(courierVisualStateProvider);
//     final isScanning = ble.phase == BleWorkflowPhase.scanning;

//     ref.listen<CourierVisualState>(courierVisualStateProvider, (previous, next) {
//       if (previous != null && previous != next) {
//         _triggerHaptic(next);
//       }
//     });

//     ref.listen<BleServiceState>(bleServiceProvider, (previous, next) {
//       _handleBlePhaseChange(previous, next);
//     });

//     ref.listen<StorageState>(isarStorageProvider, (previous, next) {
//       if (next.bufferedCount > 0 && !ref.read(cloudSyncProvider).isUploading) {
//         Future.microtask(
//           () => ref.read(cloudSyncProvider.notifier).syncPending(),
//         );
//       }
//     });

//     ref.listen<CloudSyncState>(cloudSyncProvider, (previous, next) {
//       if (previous?.isUploading == true &&
//           !next.isUploading &&
//           next.phase != CloudSyncPhase.offline) {
//         _lastCapturedDeviceId = null;
//         if (_scanManuallyEnabled) {
//           Future.microtask(_startScanning);
//         }
//       }
//     });

//     final subtitle = _buildSubtitle(ble: ble, storage: storage, sync: sync);

//     return Scaffold(
//       backgroundColor: AppColors.charcoal,
//       body: SafeArea(
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.stretch,
//           children: [
//             Padding(
//               padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
//               child: _WebhookUrlField(
//                 controller: _webhookController,
//                 focusNode: _webhookFocusNode,
//                 onChanged: (value) {
//                   ref.read(webhookUrlProvider.notifier).setUrl(value);
//                 },
//               ),
//             ),
//             Expanded(
//               child: Center(
//                 child: SingleChildScrollView(
//                   padding: const EdgeInsets.symmetric(horizontal: 20),
//                   child: Column(
//                     mainAxisSize: MainAxisSize.min,
//                     crossAxisAlignment: CrossAxisAlignment.center,
//                     children: [
//                       const _BrandHeader(),
//                       const SizedBox(height: 28),
//                       CourierStateDisplay(
//                         state: visualState,
//                         syncProgress: ble.downloadProgress,
//                         subtitle: subtitle,
//                         bufferedCount: storage.bufferedCount,
//                       ),
//                       const SizedBox(height: 20),
//                       _StatusFooter(
//                         visualState: visualState,
//                         ble: ble,
//                         storage: storage,
//                         sync: sync,
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//             ),
//             Padding(
//               padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
//               child: _ScanControls(
//                 isScanning: isScanning,
//                 captureInFlight: _captureInFlight,
//                 onToggleScan: _toggleScan,
//                 onRefresh: _refreshScan,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   void _startScanning() {
//     Future.microtask(() {
//       ref.read(bleServiceProvider.notifier).startScan();
//     });
//   }

//   void _toggleScan() {
//     final bleNotifier = ref.read(bleServiceProvider.notifier);

//     if (bleNotifier.isScanning) {
//       _scanManuallyEnabled = false;
//       bleNotifier.stopScan();
//       HapticFeedback.lightImpact();
//       return;
//     }

//     if (_captureInFlight) return;

//     _scanManuallyEnabled = true;
//     _startScanning();
//     HapticFeedback.mediumImpact();
//   }

//   void _refreshScan() {
//     if (_captureInFlight) return;

//     _lastCapturedDeviceId = null;
//     _scanManuallyEnabled = true;

//     Future.microtask(() async {
//       await ref.read(bleServiceProvider.notifier).refreshScan();
//     });

//     HapticFeedback.selectionClick();
//   }

//   void _handleBlePhaseChange(BleServiceState? previous, BleServiceState next) {
//     if (!_captureInFlight &&
//         _scanManuallyEnabled &&
//         next.phase == BleWorkflowPhase.scanning) {
//       final target = next.discoveredDevices
//           .where(BleConstants.isTargetDevice)
//           .firstOrNull;
//       if (target == null) return;

//       final candidate = target.device;
//       final deviceId = candidate.remoteId.str;

//       if (_lastCapturedDeviceId == deviceId) return;

//       _captureInFlight = true;
//       _lastCapturedDeviceId = deviceId;

//       Future.microtask(() async {
//         try {
//           final result = await ref
//               .read(bleServiceProvider.notifier)
//               .capturePayload(candidate);

//           if (result != null && mounted) {
//             await ref
//                 .read(isarStorageProvider.notifier)
//                 .saveFromBleTransfer(result);

//             Future.microtask(
//               () => ref.read(cloudSyncProvider.notifier).syncPending(),
//             );
//           }
//         } finally {
//           _captureInFlight = false;
//           if (mounted && _scanManuallyEnabled) {
//             Future.microtask(_startScanning);
//           }
//         }
//       });
//     }

//     if (next.phase == BleWorkflowPhase.completed) {
//       _lastCapturedDeviceId = null;
//     }
//   }

//   void _triggerHaptic(CourierVisualState state) {
//     switch (state) {
//       case CourierVisualState.scanning:
//         HapticFeedback.selectionClick();
//       case CourierVisualState.syncing:
//         HapticFeedback.lightImpact();
//       case CourierVisualState.buffered:
//         HapticFeedback.mediumImpact();
//       case CourierVisualState.uploading:
//         HapticFeedback.heavyImpact();
//     }
//   }

//   String _buildSubtitle({
//     required BleServiceState ble,
//     required StorageState storage,
//     required CloudSyncState sync,
//   }) {
//     if (sync.statusMessage != null && sync.isUploading) {
//       return sync.statusMessage!;
//     }
//     if (ble.statusMessage != null && _isBleActive(ble)) {
//       return ble.statusMessage!;
//     }
//     if (sync.isOffline) {
//       return sync.statusMessage ?? 'Offline — data is safe on device.';
//     }
//     if (storage.hasBufferedPayloads) {
//       final count = storage.bufferedCount;
//       final label = count == 1 ? 'payload' : 'payloads';
//       return '$count $label secured locally. Waiting for network…';
//     }
//     if (ble.phase == BleWorkflowPhase.scanning) {
//       return 'Searching for ${BleConstants.targetDeviceName}…';
//     }
//     if (ble.phase == BleWorkflowPhase.idle) {
//       return 'Tap Start Scan to search for ${BleConstants.targetDeviceName}.';
//     }
//     return 'Ready to collect signed kiln data.';
//   }

//   bool _isBleActive(BleServiceState ble) {
//     return switch (ble.phase) {
//       BleWorkflowPhase.requestingPermissions ||
//       BleWorkflowPhase.connecting ||
//       BleWorkflowPhase.discoveringServices ||
//       BleWorkflowPhase.downloading ||
//       BleWorkflowPhase.acknowledging ||
//       BleWorkflowPhase.completed =>
//         true,
//       _ => false,
//     };
//   }
// }

// // ── Webhook URL field ────────────────────────────────────────────────────────

// class _WebhookUrlField extends StatelessWidget {
//   const _WebhookUrlField({
//     required this.controller,
//     required this.focusNode,
//     required this.onChanged,
//   });

//   final TextEditingController controller;
//   final FocusNode focusNode;
//   final ValueChanged<String> onChanged;

//   @override
//   Widget build(BuildContext context) {
//     return TextField(
//       controller: controller,
//       focusNode: focusNode,
//       onChanged: onChanged,
//       keyboardType: TextInputType.url,
//       textInputAction: TextInputAction.done,
//       autocorrect: false,
//       enableSuggestions: false,
//       style: const TextStyle(color: Colors.white, fontSize: 14),
//       decoration: const InputDecoration(
//         labelText: 'Webhook URL',
//         hintText: 'https://webhook.site/your-unique-id',
//         prefixIcon: Icon(Icons.link, color: AppColors.neonCyan, size: 20),
//       ),
//     );
//   }
// }

// // ── Scan controls ────────────────────────────────────────────────────────────

// class _ScanControls extends StatelessWidget {
//   const _ScanControls({
//     required this.isScanning,
//     required this.captureInFlight,
//     required this.onToggleScan,
//     required this.onRefresh,
//   });

//   final bool isScanning;
//   final bool captureInFlight;
//   final VoidCallback onToggleScan;
//   final VoidCallback onRefresh;

//   @override
//   Widget build(BuildContext context) {
//     final toggleLabel = isScanning ? 'Stop Scan' : 'Start Scan';
//     final toggleIcon = isScanning ? Icons.stop_circle_outlined : Icons.radar;

//     return Row(
//       children: [
//         Expanded(
//           flex: 3,
//           child: FilledButton.icon(
//             onPressed: captureInFlight && !isScanning ? null : onToggleScan,
//             icon: Icon(toggleIcon),
//             label: Text(toggleLabel),
//             style: FilledButton.styleFrom(
//               backgroundColor:
//                   isScanning ? AppColors.errorRed : AppColors.neonCyan,
//               foregroundColor: AppColors.charcoal,
//               padding: const EdgeInsets.symmetric(vertical: 14),
//               shape: RoundedRectangleBorder(
//                 borderRadius: BorderRadius.circular(12),
//               ),
//             ),
//           ),
//         ),
//         const SizedBox(width: 12),
//         IconButton.filled(
//           onPressed: captureInFlight ? null : onRefresh,
//           icon: const Icon(Icons.refresh),
//           tooltip: 'Refresh — detect newly on devices',
//           style: IconButton.styleFrom(
//             backgroundColor: AppColors.surfaceElevated,
//             foregroundColor: AppColors.electricGreen,
//             padding: const EdgeInsets.all(14),
//           ),
//         ),
//       ],
//     );
//   }
// }

// // ── Brand + status ─────────────────────────────────────────────────────────────

// class _BrandHeader extends StatelessWidget {
//   const _BrandHeader();

//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       mainAxisSize: MainAxisSize.min,
//       children: [
//         Text(
//           'KRISHE MRV',
//           style: Theme.of(context).textTheme.labelLarge?.copyWith(
//                 color: AppColors.neonCyan,
//                 fontSize: 13,
//                 letterSpacing: 4,
//               ),
//           textAlign: TextAlign.center,
//         ),
//         const SizedBox(height: 4),
//         Text(
//           'COURIER',
//           style: Theme.of(context).textTheme.labelLarge?.copyWith(
//                 color: AppColors.electricGreen,
//                 fontSize: 11,
//                 letterSpacing: 6,
//               ),
//           textAlign: TextAlign.center,
//         ),
//       ],
//     );
//   }
// }

// class _StatusFooter extends StatelessWidget {
//   const _StatusFooter({
//     required this.visualState,
//     required this.ble,
//     required this.storage,
//     required this.sync,
//   });

//   final CourierVisualState visualState;
//   final BleServiceState ble;
//   final StorageState storage;
//   final CloudSyncState sync;

//   @override
//   Widget build(BuildContext context) {
//     final error = ble.lastError ?? sync.lastError ?? storage.lastError;

//     return Padding(
//       padding: const EdgeInsets.symmetric(horizontal: 8),
//       child: Column(
//         mainAxisSize: MainAxisSize.min,
//         crossAxisAlignment: CrossAxisAlignment.center,
//         children: [
//           if (visualState == CourierVisualState.syncing &&
//               ble.expectedBytes != null) ...[
//             Text(
//               '${_formatBytes(ble.downloadedBytes)} / ${_formatBytes(ble.expectedBytes!)}',
//               style: Theme.of(context).textTheme.bodyMedium?.copyWith(
//                     color: AppColors.neonCyan,
//                     fontFeatures: const [FontFeature.tabularFigures()],
//                   ),
//               textAlign: TextAlign.center,
//             ),
//             const SizedBox(height: 8),
//           ],
//           if (visualState == CourierVisualState.buffered) ...[
//             Text(
//               '${storage.bufferedCount} buffered',
//               style: Theme.of(context).textTheme.bodyMedium?.copyWith(
//                     color: AppColors.electricGreen,
//                   ),
//               textAlign: TextAlign.center,
//             ),
//             const SizedBox(height: 8),
//           ],
//           if (error != null)
//             Text(
//               error,
//               style: Theme.of(context).textTheme.bodyMedium?.copyWith(
//                     color: AppColors.errorRed,
//                   ),
//               textAlign: TextAlign.center,
//             ),
//         ],
//       ),
//     );
//   }

//   String _formatBytes(int bytes) {
//     if (bytes < 1024) return '$bytes B';
//     return '${(bytes / 1024).toStringAsFixed(1)} KB';
//   }
// }
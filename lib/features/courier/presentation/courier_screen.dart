import 'dart:convert';
import 'dart:ui';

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
import 'package:krishe_mrv_courier/features/storage/models/encrypted_payload.dart';
import 'package:krishe_mrv_courier/features/sync/domain/models/cloud_sync_state.dart';
import 'package:krishe_mrv_courier/features/sync/providers/cloud_sync_provider.dart';
import 'package:krishe_mrv_courier/features/sync/providers/webhook_url_provider.dart';

/// Enhanced agent-facing screen for the blind courier workflow.
class CourierScreen extends ConsumerStatefulWidget {
  const CourierScreen({super.key});

  @override
  ConsumerState<CourierScreen> createState() => _CourierScreenState();
}

class _CourierScreenState extends ConsumerState<CourierScreen> {
  bool _captureInFlight = false;
  bool _scanManuallyEnabled = false;
  String? _lastCapturedDeviceId;

  late final TextEditingController _webhookController;
  late final FocusNode _webhookFocusNode;

  List<EncryptedPayload> _pendingPayloads = [];

  @override
  void initState() {
    super.initState();
    _webhookController = TextEditingController(text: ref.read(webhookUrlProvider));
    _webhookFocusNode = FocusNode();
    
    // Initial fetch of locally buffered payloads
    Future.microtask(_loadPendingPayloads);
  }

  @override
  void dispose() {
    _webhookController.dispose();
    _webhookFocusNode.dispose();
    super.dispose();
  }

  Future<void> _loadPendingPayloads() async {
    if (!mounted) return;
    final list = await ref.read(isarStorageProvider.notifier).getPendingPayloads();
    setState(() {
      _pendingPayloads = list;
    });
  }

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
      _loadPendingPayloads();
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
      _loadPendingPayloads();
    });

    final subtitle = _buildSubtitle(ble: ble, storage: storage, sync: sync);

    return Scaffold(
      backgroundColor: AppColors.charcoal,
      resizeToAvoidBottomInset: false,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Webhook Target input field at the top
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              child: _WebhookUrlField(
                controller: _webhookController,
                focusNode: _webhookFocusNode,
                onChanged: (value) {
                  ref.read(webhookUrlProvider.notifier).setUrl(value);
                },
              ),
            ),
            
            // Scrollable content area
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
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
                    const SizedBox(height: 24),
                    
                    // Payload log section
                    _buildPayloadLogList(context, sync.isUploading),
                  ],
                ),
              ),
            ),
            
            // Controls section fixed at the bottom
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

  // Helper widget to render the buffered payload list
  Widget _buildPayloadLogList(BuildContext context, bool isUploading) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'BUFFERED PAYLOADS LOG',
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: AppColors.electricGreen,
                    letterSpacing: 2,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
            ),
            if (_pendingPayloads.isNotEmpty)
              TextButton.icon(
                onPressed: isUploading
                    ? null
                    : () {
                        HapticFeedback.mediumImpact();
                        ref.read(cloudSyncProvider.notifier).syncPending();
                      },
                icon: isUploading
                    ? const SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(AppColors.neonCyan),
                        ),
                      )
                    : const Icon(Icons.cloud_upload, size: 16, color: AppColors.neonCyan),
                label: Text(
                  isUploading ? 'Uploading...' : 'Sync Now',
                  style: TextStyle(
                    color: isUploading ? Colors.grey : AppColors.neonCyan,
                    fontSize: 12,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        if (_pendingPayloads.isEmpty)
          Card(
            color: AppColors.surfaceElevated.withValues(alpha: 0.5),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: const Padding(
              padding: EdgeInsets.symmetric(vertical: 24, horizontal: 16),
              child: Text(
                'No offline payloads currently buffered.\nConnect to a biochar kiln to capture logs.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey, fontSize: 13, height: 1.4),
              ),
            ),
          )
        else
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _pendingPayloads.length,
            itemBuilder: (context, index) {
              final payload = _pendingPayloads[index];
              final dateStr = "${payload.receivedAt.toLocal().month}/${payload.receivedAt.toLocal().day} ${payload.receivedAt.toLocal().hour.toString().padLeft(2, '0')}:${payload.receivedAt.toLocal().minute.toString().padLeft(2, '0')}";
              final sizeStr = _formatBytes(payload.byteLength);
              final isFailed = payload.uploadStatus == UploadStatus.failed;

              return Card(
                color: AppColors.surfaceElevated,
                margin: const EdgeInsets.only(bottom: 8),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  leading: const Icon(
                    Icons.sensors,
                    color: AppColors.electricGreen,
                    size: 28,
                  ),
                  title: Text(
                    payload.deviceName ?? payload.deviceId,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  subtitle: Text(
                    '$sizeStr • $dateStr',
                    style: const TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                  trailing: Container(
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: isFailed ? AppColors.errorRed.withValues(alpha: 0.5) : Colors.grey.withValues(alpha: 0.5),
                        width: 1,
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: TextButton(
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 0),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      onPressed: () => _showPayloadPreviewDialog(context, payload),
                      child: Text(
                        'Inspect',
                        style: TextStyle(
                          color: isFailed ? AppColors.errorRed : AppColors.neonCyan,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
      ],
    );
  }

  // Dialog window showing the decoded UTF-8 payload
  void _showPayloadPreviewDialog(BuildContext context, EncryptedPayload payload) {
    HapticFeedback.selectionClick();
    
    // Decode opaque bytes as plain text. Fall back to malformed indicator.
    String decodedText;
    try {
      decodedText = utf8.decode(payload.rawBytes, allowMalformed: true);
    } catch (_) {
      decodedText = '[Binary/Malformed bytes detected. Cannot decode as text.]';
    }

    showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: AppColors.charcoal,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: AppColors.surfaceElevated, width: 2),
          ),
          title: Row(
            children: [
              const Icon(Icons.description, color: AppColors.electricGreen),
              const SizedBox(width: 8),
              const Text(
                'Payload Content',
                style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          content: SizedBox(
            width: double.maxFinite,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Metadata section
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceElevated.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildMetaRow('Device ID:', payload.deviceId),
                      const SizedBox(height: 4),
                      _buildMetaRow('Length:', '${payload.byteLength} Bytes'),
                      const SizedBox(height: 4),
                      _buildMetaRow('Time:', "${payload.receivedAt.toLocal().year}-${payload.receivedAt.toLocal().month.toString().padLeft(2, '0')}-${payload.receivedAt.toLocal().day.toString().padLeft(2, '0')} ${payload.receivedAt.toLocal().hour.toString().padLeft(2, '0')}:${payload.receivedAt.toLocal().minute.toString().padLeft(2, '0')}:${payload.receivedAt.toLocal().second.toString().padLeft(2, '0')}"),
                      if (payload.lastUploadError != null) ...[
                        const SizedBox(height: 4),
                        _buildMetaRow('Last Error:', payload.lastUploadError!, isError: true),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                
                // Decoded code view
                const Text(
                  'DECODED PAYLOAD TEXT:',
                  style: TextStyle(color: AppColors.electricGreen, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.5),
                ),
                const SizedBox(height: 4),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.surfaceElevated, width: 1),
                    ),
                    child: SingleChildScrollView(
                      child: Text(
                        decodedText,
                        style: const TextStyle(
                          color: AppColors.neonCyan,
                          fontFamily: 'monospace',
                          fontSize: 12,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              style: TextButton.styleFrom(foregroundColor: AppColors.neonCyan),
              child: const Text('Close'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  Widget _buildMetaRow(String label, String value, {bool isError = false}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(color: Colors.grey, fontSize: 11, fontWeight: FontWeight.bold),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            value,
            style: TextStyle(
              color: isError ? AppColors.errorRed : Colors.white,
              fontSize: 11,
            ),
          ),
        ),
      ],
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
          } else {
            _lastCapturedDeviceId = null;
          }
        } catch (_) {
          _lastCapturedDeviceId = null;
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

  String _formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    return '${(bytes / 1024).toStringAsFixed(1)} KB';
  }
}

// ── Webhook URL field ────────────────────────────────────────────────────────

class _WebhookUrlField extends StatelessWidget {
  const _WebhookUrlField({
    required this.controller,
    required this.focusNode,
    required this.onChanged,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      focusNode: focusNode,
      onChanged: onChanged,
      keyboardType: TextInputType.url,
      textInputAction: TextInputAction.done,
      autocorrect: false,
      enableSuggestions: false,
      style: const TextStyle(color: Colors.white, fontSize: 13),
      decoration: InputDecoration(
        labelText: 'Cloud API Endpoint',
        labelStyle: const TextStyle(color: AppColors.neonCyan),
        hintText: 'http://192.168.x.x:3000/api/payloads',
        hintStyle: const TextStyle(color: Colors.grey, fontSize: 12),
        prefixIcon: const Icon(Icons.cloud, color: AppColors.neonCyan, size: 20),
        enabledBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: AppColors.surfaceElevated, width: 1.5),
          borderRadius: BorderRadius.circular(10),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: AppColors.neonCyan, width: 2),
          borderRadius: BorderRadius.circular(10),
        ),
        contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      ),
    );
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
              'Downloaded: ${_formatBytes(ble.downloadedBytes)} of ${_formatBytes(ble.expectedBytes!)} (${((ble.downloadProgress ?? 0.0) * 100).toStringAsFixed(0)}%)',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.neonCyan,
                    fontWeight: FontWeight.bold,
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
                    fontWeight: FontWeight.bold,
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
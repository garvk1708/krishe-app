/// Phases of the cloud upload workflow.
enum CloudSyncPhase {
  idle,
  uploading,
  offline,
  error,
}

/// Snapshot of cloud sync status for the courier UI.
class CloudSyncState {
  const CloudSyncState({
    this.phase = CloudSyncPhase.idle,
    this.isUploading = false,
    this.isOffline = false,
    this.currentPayloadId,
    this.uploadedCount = 0,
    this.totalPending = 0,
    this.statusMessage,
    this.lastError,
  });

  final CloudSyncPhase phase;
  final bool isUploading;
  final bool isOffline;
  final int? currentPayloadId;
  final int uploadedCount;
  final int totalPending;
  final String? statusMessage;
  final String? lastError;

  CloudSyncState copyWith({
    CloudSyncPhase? phase,
    bool? isUploading,
    bool? isOffline,
    int? currentPayloadId,
    bool clearCurrentPayloadId = false,
    int? uploadedCount,
    int? totalPending,
    String? statusMessage,
    bool clearStatusMessage = false,
    String? lastError,
    bool clearLastError = false,
  }) {
    return CloudSyncState(
      phase: phase ?? this.phase,
      isUploading: isUploading ?? this.isUploading,
      isOffline: isOffline ?? this.isOffline,
      currentPayloadId: clearCurrentPayloadId
          ? null
          : (currentPayloadId ?? this.currentPayloadId),
      uploadedCount: uploadedCount ?? this.uploadedCount,
      totalPending: totalPending ?? this.totalPending,
      statusMessage:
          clearStatusMessage ? null : (statusMessage ?? this.statusMessage),
      lastError: clearLastError ? null : (lastError ?? this.lastError),
    );
  }
}

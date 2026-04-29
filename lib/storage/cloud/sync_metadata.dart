enum SyncStatus {
  pending,
  synced,
  conflict,
  failed,
}

SyncStatus syncStatusFromRaw(Object? raw) {
  final value = raw?.toString().trim() ?? '';
  for (final candidate in SyncStatus.values) {
    if (candidate.name == value) return candidate;
  }
  return SyncStatus.pending;
}

class SyncMetadata {
  const SyncMetadata({
    required this.localUpdatedAt,
    required this.remoteUpdatedAt,
    required this.lastSyncedAt,
    required this.syncStatus,
    this.deletedAt,
  });

  final DateTime? localUpdatedAt;
  final DateTime? remoteUpdatedAt;
  final DateTime? lastSyncedAt;
  final SyncStatus syncStatus;
  final DateTime? deletedAt;

  bool get isDeleted => deletedAt != null;

  Map<String, Object?> toJson() {
    return <String, Object?>{
      'localUpdatedAt': localUpdatedAt?.toIso8601String(),
      'remoteUpdatedAt': remoteUpdatedAt?.toIso8601String(),
      'lastSyncedAt': lastSyncedAt?.toIso8601String(),
      'syncStatus': syncStatus.name,
      'deletedAt': deletedAt?.toIso8601String(),
    };
  }

  factory SyncMetadata.fromJson(Map<String, Object?> json) {
    return SyncMetadata(
      localUpdatedAt: _parseDateTime(json['localUpdatedAt']),
      remoteUpdatedAt: _parseDateTime(json['remoteUpdatedAt']),
      lastSyncedAt: _parseDateTime(json['lastSyncedAt']),
      syncStatus: syncStatusFromRaw(json['syncStatus']),
      deletedAt: _parseDateTime(json['deletedAt']),
    );
  }

  SyncMetadata copyWith({
    DateTime? localUpdatedAt,
    DateTime? remoteUpdatedAt,
    DateTime? lastSyncedAt,
    SyncStatus? syncStatus,
    DateTime? deletedAt,
    bool clearDeletedAt = false,
  }) {
    return SyncMetadata(
      localUpdatedAt: localUpdatedAt ?? this.localUpdatedAt,
      remoteUpdatedAt: remoteUpdatedAt ?? this.remoteUpdatedAt,
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
      syncStatus: syncStatus ?? this.syncStatus,
      deletedAt: clearDeletedAt ? null : deletedAt ?? this.deletedAt,
    );
  }

  static DateTime? _parseDateTime(Object? raw) {
    if (raw == null) return null;
    return DateTime.tryParse(raw.toString());
  }
}

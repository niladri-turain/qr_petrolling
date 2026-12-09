import 'checkpoint_model.dart';
import 'task_model.dart';

enum ReportRange {
  today('Today', 'today'),
  yesterday('Yesterday', 'yesterday'),
  week('This week', 'week');

  final String label;
  final String apiValue;

  const ReportRange(this.label, this.apiValue);
}

enum ScanStatus { onTime, late, pending }

/// One checkpoint row on the report timeline.
class ReportEntry {
  final CheckpointModel checkpoint;
  final String? scannedBy;
  final ScanStatus status;

  ReportEntry({required this.checkpoint, this.scannedBy, required this.status});

  bool get isScanned => status != ScanStatus.pending;
  DateTime? get scannedAt => checkpoint.scannedAt;
}

/// A finished patrol shown under "Earlier".
class ReportHistoryItem {
  final DateTime date;
  final String floorName;
  final int slotCount;
  final int scanned;
  final int total;
  final DateTime startTime;
  final DateTime endTime;

  ReportHistoryItem({
    required this.date,
    required this.floorName,
    required this.slotCount,
    required this.scanned,
    required this.total,
    required this.startTime,
    required this.endTime,
  });

  bool get isComplete => scanned >= total;
}

class ReportModel {
  final String floorName;
  final DateTime date;
  final VisitType visitType;
  final List<ReportEntry> entries;
  final List<ReportHistoryItem> earlier;

  ReportModel({
    required this.floorName,
    required this.date,
    required this.visitType,
    required this.entries,
    this.earlier = const [],
  });

  int get scannedCount => entries.where((e) => e.isScanned).length;
  int get pendingCount => entries.length - scannedCount;
  int get totalCount => entries.length;

  /// First checkpoint not scanned yet (for the scan button).
  CheckpointModel? get nextPending {
    for (final e in entries) {
      if (!e.isScanned) return e.checkpoint;
    }
    return null;
  }
}

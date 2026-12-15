DateTime? _date(Object? v) => v is String ? DateTime.tryParse(v)?.toLocal() : null;

/// Response of POST guard/scans. Parsed loosely: the server may nest the
/// details under `scan` or `visit`.
class ScanResultModel {
  final String? scanId;
  final String? visitId;

  /// e.g. completed_on_time / completed_late.
  final String outcome;
  final DateTime scannedAt;
  final String? checkpointName;
  final String? message;

  const ScanResultModel({
    this.scanId,
    this.visitId,
    this.outcome = '',
    required this.scannedAt,
    this.checkpointName,
    this.message,
  });

  bool get isLate => outcome.contains('late');

  factory ScanResultModel.fromJson(Map<String, dynamic> json) {
    final d = (json['data'] as Map<String, dynamic>?) ?? json;
    final scan = d['scan'] as Map<String, dynamic>? ?? d;
    final visit = d['visit'] as Map<String, dynamic>?;
    final cp = (visit?['checkpoint'] ?? d['checkpoint']) as Map<String, dynamic>?;
    return ScanResultModel(
      scanId: (scan['id'] ?? scan['scanId'])?.toString(),
      visitId: (scan['visitId'] ?? visit?['id'])?.toString(),
      outcome: (scan['outcome'] ?? visit?['outcome'] ?? d['outcome'] ?? '').toString(),
      scannedAt:
          _date(scan['scannedAt']) ??
          _date(scan['completedAt']) ??
          _date(visit?['completedAt']) ??
          DateTime.now(),
      checkpointName: cp?['name'] as String?,
      message: d['message'] as String?,
    );
  }
}

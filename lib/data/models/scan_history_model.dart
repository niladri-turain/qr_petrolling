DateTime? _date(Object? v) => v is String ? DateTime.tryParse(v)?.toLocal() : null;

/// One scan attempt from GET guard/history.
class ScanHistoryModel {
  final String scanId;
  final DateTime? receivedAt;

  /// accepted / rejected
  final String result;

  /// Why a scan was rejected, e.g. QR_UNKNOWN.
  final String? errorCode;

  /// on_time / late (accepted scans only).
  final String? completionStatus;
  final String? visitId;
  final String? roundName;
  final String? checkpointCode;
  final String checkpointName;
  final String? location;

  const ScanHistoryModel({
    required this.scanId,
    this.receivedAt,
    this.result = '',
    this.errorCode,
    this.completionStatus,
    this.visitId,
    this.roundName,
    this.checkpointCode,
    this.checkpointName = 'Checkpoint',
    this.location,
  });

  bool get accepted => result == 'accepted';
  bool get late => completionStatus == 'late';

  /// Readable reason for a rejected scan.
  String get rejectReason => switch (errorCode) {
    'QR_UNKNOWN' => 'Unknown QR code',
    'QR_MISMATCH' => 'Wrong checkpoint QR',
    'WINDOW_CLOSED' || 'VISIT_CLOSED' => 'Window closed',
    'DUPLICATE' || 'ALREADY_SCANNED' => 'Already scanned',
    null || '' => 'Rejected',
    final c =>
      c
          .toLowerCase()
          .split('_')
          .map((w) => w.isEmpty ? w : '${w[0].toUpperCase()}${w.substring(1)}')
          .join(' '),
  };

  factory ScanHistoryModel.fromJson(Map<String, dynamic> j) {
    final c = j['checkpoint'] as Map<String, dynamic>?;
    return ScanHistoryModel(
      scanId: j['scanId']?.toString() ?? '',
      receivedAt: _date(j['receivedAt']),
      result: j['result'] as String? ?? '',
      errorCode: j['errorCode'] as String?,
      completionStatus: j['completionStatus'] as String?,
      visitId: j['visitId']?.toString(),
      roundName: j['roundName'] as String?,
      checkpointCode: c?['code'] as String?,
      checkpointName: c?['name'] as String? ?? 'Checkpoint',
      location: c?['location'] as String?,
    );
  }
}

/// One page of history plus paging info.
class ScanHistoryPage {
  final List<ScanHistoryModel> items;
  final int page;
  final int pageSize;
  final int total;

  const ScanHistoryPage({
    required this.items,
    required this.page,
    required this.pageSize,
    required this.total,
  });

  factory ScanHistoryPage.fromJson(Map<String, dynamic> json) {
    final meta = json['meta'] as Map<String, dynamic>? ?? const {};
    int n(Object? v, int d) => v is int ? v : int.tryParse('$v') ?? d;
    final items = ((json['data'] as List?) ?? const [])
        .map((e) => ScanHistoryModel.fromJson(e as Map<String, dynamic>))
        .toList();
    return ScanHistoryPage(
      items: items,
      page: n(meta['page'], 1),
      pageSize: n(meta['pageSize'], items.length),
      total: n(meta['total'], items.length),
    );
  }
}

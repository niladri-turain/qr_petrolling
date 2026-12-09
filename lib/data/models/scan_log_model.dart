class ScanLogModel {
  final int id;
  final int checkpointId;
  final String checkpointName;
  final String floorName;
  final String? slotName;
  final DateTime scannedAt;
  final String status; // e.g. on_time / late

  ScanLogModel({
    required this.id,
    required this.checkpointId,
    required this.checkpointName,
    required this.floorName,
    this.slotName,
    required this.scannedAt,
    this.status = 'on_time',
  });

  factory ScanLogModel.fromJson(Map<String, dynamic> json) => ScanLogModel(
        id: json['id'] as int,
        checkpointId: json['checkpoint_id'] as int,
        checkpointName: json['checkpoint_name'] as String? ?? '',
        floorName: json['floor_name'] as String? ?? '',
        slotName: json['slot_name'] as String?,
        scannedAt: DateTime.parse(json['scanned_at'] as String),
        status: json['status'] as String? ?? 'on_time',
      );
}

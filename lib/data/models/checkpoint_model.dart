class CheckpointModel {
  final int id;
  final String name;
  final String qrCode;
  final bool isScanned;
  final DateTime? scannedAt;

  CheckpointModel({
    required this.id,
    required this.name,
    required this.qrCode,
    this.isScanned = false,
    this.scannedAt,
  });

  factory CheckpointModel.fromJson(Map<String, dynamic> json) => CheckpointModel(
        id: json['id'] as int,
        name: json['name'] as String? ?? '',
        qrCode: json['qr_code'] as String? ?? '',
        isScanned: json['is_scanned'] as bool? ?? false,
        scannedAt: json['scanned_at'] != null ? DateTime.tryParse(json['scanned_at']) : null,
      );

  CheckpointModel copyWith({bool? isScanned, DateTime? scannedAt}) => CheckpointModel(
        id: id,
        name: name,
        qrCode: qrCode,
        isScanned: isScanned ?? this.isScanned,
        scannedAt: scannedAt ?? this.scannedAt,
      );
}

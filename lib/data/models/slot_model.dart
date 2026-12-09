import 'checkpoint_model.dart';

class SlotModel {
  final int id;
  final String name;
  final DateTime? startTime;
  final DateTime? endTime;
  final List<CheckpointModel> checkpoints;

  SlotModel({
    required this.id,
    required this.name,
    this.startTime,
    this.endTime,
    this.checkpoints = const [],
  });

  int get scannedCount => checkpoints.where((c) => c.isScanned).length;
  bool get isCompleted => checkpoints.isNotEmpty && scannedCount == checkpoints.length;

  factory SlotModel.fromJson(Map<String, dynamic> json) => SlotModel(
        id: json['id'] as int,
        name: json['name'] as String? ?? '',
        startTime: json['start_time'] != null ? DateTime.tryParse(json['start_time']) : null,
        endTime: json['end_time'] != null ? DateTime.tryParse(json['end_time']) : null,
        checkpoints: (json['checkpoints'] as List? ?? [])
            .map((e) => CheckpointModel.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

import 'slot_model.dart';

enum VisitType { oneTime, multiple }

class TaskModel {
  final int id;
  final String floorName;
  final VisitType visitType;
  final DateTime? startTime;
  final DateTime? endTime;
  final int reminderIntervalMinutes;
  final List<SlotModel> slots;

  TaskModel({
    required this.id,
    required this.floorName,
    required this.visitType,
    this.startTime,
    this.endTime,
    this.reminderIntervalMinutes = 30,
    this.slots = const [],
  });

  bool get isMultiple => visitType == VisitType.multiple;

  /// A slot is unlocked only when every slot before it is completed.
  bool isSlotUnlocked(int index) => slots.take(index).every((s) => s.isCompleted);

  factory TaskModel.fromJson(Map<String, dynamic> json) => TaskModel(
        id: json['id'] as int,
        floorName: json['floor_name'] as String? ?? '',
        visitType: json['visit_type'] == 'multiple' ? VisitType.multiple : VisitType.oneTime,
        startTime: json['start_time'] != null ? DateTime.tryParse(json['start_time']) : null,
        endTime: json['end_time'] != null ? DateTime.tryParse(json['end_time']) : null,
        reminderIntervalMinutes: json['reminder_interval'] as int? ?? 30,
        slots: (json['slots'] as List? ?? [])
            .map((e) => SlotModel.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

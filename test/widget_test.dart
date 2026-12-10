import 'package:flutter_test/flutter_test.dart';
import 'package:qr_petrolling/data/models/checkpoint_model.dart';
import 'package:qr_petrolling/data/models/slot_model.dart';
import 'package:qr_petrolling/data/models/task_model.dart';

void main() {
  test('next slot stays locked until the previous slot is complete', () {
    SlotModel slot(int id, bool done) => SlotModel(
      id: id,
      name: 'Slot $id',
      checkpoints: [
        CheckpointModel(id: 1, name: 'A', qrCode: 'a', isScanned: true),
        CheckpointModel(id: 2, name: 'B', qrCode: 'b', isScanned: done),
      ],
    );

    final task = TaskModel(
      id: 1,
      floorName: '1st Floor',
      visitType: VisitType.multiple,
      slots: [slot(1, false), slot(2, false)],
    );
    expect(task.isSlotUnlocked(0), isTrue);
    expect(task.isSlotUnlocked(1), isFalse);

    final done = TaskModel(
      id: 1,
      floorName: '1st Floor',
      visitType: VisitType.multiple,
      slots: [slot(1, true), slot(2, false)],
    );
    expect(done.isSlotUnlocked(1), isTrue);
  });
}

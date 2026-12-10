import '../models/checkpoint_model.dart';
import '../models/guard_model.dart';
import '../models/report_model.dart';
import '../models/slot_model.dart';
import '../models/task_model.dart';

/// Static data used until the real API is connected.
class MockData {
  MockData._();

  static GuardModel get guard =>
      GuardModel(id: 'mock-1', fullName: 'Rahim Uddin', mobile: '+919876543210');

  static TaskModel get todayTask {
    final now = DateTime.now();
    DateTime at(int h, int m) => DateTime(now.year, now.month, now.day, h, m);

    return TaskModel(
      id: 1,
      floorName: '1st Floor · Block A',
      visitType: VisitType.oneTime,
      startTime: at(20, 0),
      endTime: at(22, 0),
      slots: [
        SlotModel(
          id: 1,
          name: 'Slot 1',
          startTime: at(20, 0),
          endTime: at(22, 0),
          checkpoints: [
            CheckpointModel(
              id: 1,
              name: 'North Wall',
              qrCode: 'QR-N-01',
              isScanned: true,
              scannedAt: at(20, 4),
            ),
            CheckpointModel(
              id: 2,
              name: 'East Wall',
              qrCode: 'QR-E-01',
              isScanned: true,
              scannedAt: at(20, 11),
            ),
            CheckpointModel(id: 3, name: 'South Wall', qrCode: 'QR-S-01'),
            CheckpointModel(id: 4, name: 'West Wall', qrCode: 'QR-W-01'),
          ],
        ),
      ],
    );
  }

  static ReportModel report(ReportRange range) {
    final today = DateTime.now();
    DateTime day(int daysAgo, [int h = 0, int m = 0]) =>
        DateTime(today.year, today.month, today.day - daysAgo, h, m);

    final guardName = guard.fullName;
    final task = todayTask;

    ReportHistoryItem history(
      int daysAgo,
      String floor,
      int slots,
      int scanned,
      int total,
      int endH,
      int endM,
    ) => ReportHistoryItem(
      date: day(daysAgo),
      floorName: floor,
      slotCount: slots,
      scanned: scanned,
      total: total,
      startTime: day(daysAgo, 20, 0),
      endTime: day(daysAgo, endH, endM),
    );

    final todayReport = ReportModel(
      floorName: task.floorName,
      date: day(0),
      visitType: task.visitType,
      entries: [
        for (final c in task.slots.expand((s) => s.checkpoints))
          ReportEntry(
            checkpoint: c,
            scannedBy: c.isScanned ? guardName : null,
            status: c.isScanned ? ScanStatus.onTime : ScanStatus.pending,
          ),
      ],
      earlier: [history(1, '2nd Floor, Block B', 3, 11, 11, 21, 28)],
    );

    switch (range) {
      case ReportRange.today:
        return todayReport;
      case ReportRange.yesterday:
        CheckpointModel done(int id, String name, int h, int m) => CheckpointModel(
          id: id,
          name: name,
          qrCode: 'QR-$id',
          isScanned: true,
          scannedAt: day(1, h, m),
        );
        return ReportModel(
          floorName: '2nd Floor · Block B',
          date: day(1),
          visitType: VisitType.multiple,
          entries: [
            ReportEntry(
              checkpoint: done(11, 'North Wall', 20, 3),
              scannedBy: guardName,
              status: ScanStatus.onTime,
            ),
            ReportEntry(
              checkpoint: done(12, 'East Wall', 20, 9),
              scannedBy: guardName,
              status: ScanStatus.onTime,
            ),
            ReportEntry(
              checkpoint: done(13, 'South Wall', 20, 41),
              scannedBy: guardName,
              status: ScanStatus.late,
            ),
            ReportEntry(
              checkpoint: done(14, 'West Wall', 20, 47),
              scannedBy: guardName,
              status: ScanStatus.onTime,
            ),
          ],
          earlier: [history(2, '1st Floor, Block A', 1, 4, 4, 20, 52)],
        );
      case ReportRange.week:
        return ReportModel(
          floorName: todayReport.floorName,
          date: todayReport.date,
          visitType: todayReport.visitType,
          entries: todayReport.entries,
          earlier: [
            history(1, '2nd Floor, Block B', 3, 11, 11, 21, 28),
            history(2, '1st Floor, Block A', 1, 4, 4, 20, 52),
            history(3, '2nd Floor, Block B', 3, 10, 11, 21, 40),
          ],
        );
    }
  }
}

import '../data/models/scan_log_model.dart';
import '../data/repositories/task_repository.dart';
import 'base_provider.dart';

class ScannerProvider extends BaseProvider {
  final TaskRepository _repo;

  ScannerProvider(this._repo);

  ScanLogModel? lastLog;

  /// Called when a QR code is detected by the camera.
  Future<ScanLogModel?> submitScan({
    required int taskId,
    required int checkpointId,
    int? slotId,
    required String qrCode,
  }) async {
    lastLog = await run(() => _repo.scanCheckpoint(
          taskId: taskId,
          checkpointId: checkpointId,
          slotId: slotId,
          qrCode: qrCode,
        ));
    return lastLog;
  }
}

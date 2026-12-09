import '../../core/network/api_endpoints.dart';
import '../../core/network/api_service.dart';
import '../models/scan_log_model.dart';
import '../models/task_model.dart';

class TaskRepository {
  final ApiService _api;

  TaskRepository(this._api);

  Future<TaskModel> getTodayTask() async {
    final res = await _api.get(ApiEndpoints.todayTask);
    return TaskModel.fromJson(res['data'] as Map<String, dynamic>);
  }

  Future<ScanLogModel> scanCheckpoint({
    required int taskId,
    required int checkpointId,
    int? slotId,
    required String qrCode,
  }) async {
    final res = await _api.post(ApiEndpoints.scanCheckpoint, data: {
      'task_id': taskId,
      'slot_id': slotId,
      'checkpoint_id': checkpointId,
      'qr_code': qrCode,
      'scanned_at': DateTime.now().toIso8601String(),
    });
    return ScanLogModel.fromJson(res['data'] as Map<String, dynamic>);
  }
}

import '../../core/network/api_endpoints.dart';
import '../../core/network/api_service.dart';
import 'package:uuid/uuid.dart';

import '../models/duty_model.dart';
import '../models/scan_history_model.dart';
import '../models/scan_result_model.dart';
import '../models/today_model.dart';

class DutyRepository {
  final ApiService _api;

  DutyRepository(this._api);

  /// GET guard/today: current duty, the open visit, the next one, recent.
  Future<TodayModel> getToday() async {
    final res = await _api.get(ApiEndpoints.today);
    return TodayModel.fromJson(res as Map<String, dynamic>);
  }

  /// GET guard/duties: today's and upcoming duties (summary only).
  Future<List<DutyModel>> getDuties() async {
    final res = await _api.get(ApiEndpoints.duties);
    return ((res['data'] as List?) ?? const [])
        .map((e) => DutyModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// GET guard/duties/{id}: the duty with its rounds and visits.
  Future<DutyModel> getDuty(String id) async {
    final res = await _api.get(ApiEndpoints.duty(id));
    return DutyModel.fromJson(res['data'] as Map<String, dynamic>);
  }

  /// GET guard/history: the guard's scans, newest first.
  Future<ScanHistoryPage> getHistory({int page = 1, int pageSize = 20}) async {
    final res = await _api.get(
      ApiEndpoints.history,
      query: {'page': page, 'pageSize': pageSize},
    );
    return ScanHistoryPage.fromJson(res as Map<String, dynamic>);
  }

  static const _uuid = Uuid();

  /// POST guard/scans with the QR token read by the camera. Every call gets a
  /// fresh requestId (UUID v4) so the server can spot duplicate submits.
  Future<ScanResultModel> submitScan({required String visitId, required String qrToken}) async {
    final res = await _api.post(
      ApiEndpoints.scans,
      data: {'visitId': visitId, 'qrToken': qrToken, 'requestId': _uuid.v4()},
    );
    return ScanResultModel.fromJson(res as Map<String, dynamic>);
  }
}

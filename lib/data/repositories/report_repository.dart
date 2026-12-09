import '../../core/network/api_endpoints.dart';
import '../../core/network/api_service.dart';
import '../models/scan_log_model.dart';

class ReportRepository {
  final ApiService _api;

  ReportRepository(this._api);

  /// [range]: today / yesterday / week
  Future<List<ScanLogModel>> getReport({String range = 'today'}) async {
    final res = await _api.get(ApiEndpoints.report, query: {'range': range});
    return (res['data'] as List)
        .map((e) => ScanLogModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}

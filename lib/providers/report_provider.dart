import '../data/mock/mock_data.dart';
import '../data/models/report_model.dart';
import '../data/models/scan_log_model.dart';
import '../data/repositories/report_repository.dart';
import 'base_provider.dart';

class ReportProvider extends BaseProvider {
  final ReportRepository _repo;

  ReportProvider(this._repo);

  List<ScanLogModel> logs = [];
  ReportModel? report;
  ReportRange range = ReportRange.today;

  Future<void> load({ReportRange? newRange}) async {
    if (newRange != null) range = newRange;
    logs = await run(() => _repo.getReport(range: range.apiValue)) ?? [];
  }

  /// Static data until the API is ready.
  void loadMock([ReportRange? newRange]) {
    if (newRange != null) range = newRange;
    report = MockData.report(range);
    notifyListeners();
  }
}

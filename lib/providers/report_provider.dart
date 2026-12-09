import '../data/models/scan_log_model.dart';
import '../data/repositories/report_repository.dart';
import 'base_provider.dart';

class ReportProvider extends BaseProvider {
  final ReportRepository _repo;

  ReportProvider(this._repo);

  List<ScanLogModel> logs = [];
  String range = 'today';

  Future<void> load({String? newRange}) async {
    if (newRange != null) range = newRange;
    logs = await run(() => _repo.getReport(range: range)) ?? [];
  }
}

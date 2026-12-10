import '../data/models/scan_result_model.dart';
import '../data/repositories/duty_repository.dart';
import 'base_provider.dart';

class ScannerProvider extends BaseProvider {
  final DutyRepository _repo;

  ScannerProvider(this._repo);

  ScanResultModel? lastResult;

  bool get sessionExpired => errorStatus == 401;

  /// Sends the QR token read by the camera for [visitId] (POST guard/scans).
  Future<ScanResultModel?> submitScan({required String visitId, required String qrToken}) async {
    lastResult = await run(() => _repo.submitScan(visitId: visitId, qrToken: qrToken));
    return lastResult;
  }

  void clearError() {
    if (error != null) setState(ViewState.idle);
  }
}

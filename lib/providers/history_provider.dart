import '../data/models/scan_history_model.dart';
import '../data/repositories/duty_repository.dart';
import 'base_provider.dart';

/// Scan history (GET guard/history), loaded page by page.
class HistoryProvider extends BaseProvider {
  final DutyRepository _repo;

  HistoryProvider(this._repo);

  static const pageSize = 20;

  final List<ScanHistoryModel> items = [];
  int _page = 0;
  int _total = 0;
  bool _loaded = false;
  bool _loadingMore = false;

  bool get hasLoaded => _loaded;
  bool get loadingMore => _loadingMore;
  bool get hasMore => items.length < _total;
  bool get sessionExpired => errorStatus == 401;

  /// First page (also used by pull-to-refresh).
  Future<void> load() async {
    final res = await run(() => _repo.getHistory(page: 1, pageSize: pageSize));
    if (res != null) {
      items
        ..clear()
        ..addAll(res.items);
      _page = 1;
      _total = res.total;
    }
    _loaded = true;
    notifyListeners();
  }

  /// Next page when the list nears its end.
  Future<void> loadMore() async {
    if (_loadingMore || isLoading || !hasMore) return;
    _loadingMore = true;
    notifyListeners();
    final res = await run(() => _repo.getHistory(page: _page + 1, pageSize: pageSize));
    if (res != null) {
      items.addAll(res.items);
      _page = res.page;
      _total = res.total;
    }
    _loadingMore = false;
    notifyListeners();
  }
}

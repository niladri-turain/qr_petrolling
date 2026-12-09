import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/report_repository.dart';
import '../../data/repositories/task_repository.dart';
import '../../providers/auth_provider.dart';
import '../../providers/dashboard_provider.dart';
import '../../providers/report_provider.dart';
import '../../providers/scanner_provider.dart';
import '../network/api_service.dart';
import '../network/dio_client.dart';
import '../services/storage_service.dart';

final GetIt sl = GetIt.instance;

Future<void> setupServiceLocator() async {
  // External
  final prefs = await SharedPreferences.getInstance();
  sl.registerLazySingleton<SharedPreferences>(() => prefs);

  // Core
  sl.registerLazySingleton<StorageService>(() => StorageService(sl()));
  sl.registerLazySingleton<Dio>(() => DioClient.create(sl()));
  sl.registerLazySingleton<ApiService>(() => ApiService(sl()));

  // Repositories
  sl.registerLazySingleton<AuthRepository>(() => AuthRepository(sl(), sl()));
  sl.registerLazySingleton<TaskRepository>(() => TaskRepository(sl()));
  sl.registerLazySingleton<ReportRepository>(() => ReportRepository(sl()));

  // Providers (factory = new instance each time it is requested)
  sl.registerFactory<AuthProvider>(() => AuthProvider(sl()));
  sl.registerFactory<DashboardProvider>(() => DashboardProvider(sl()));
  sl.registerFactory<ScannerProvider>(() => ScannerProvider(sl()));
  sl.registerFactory<ReportProvider>(() => ReportProvider(sl()));
}

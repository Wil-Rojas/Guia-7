import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import '../network/dio_client.dart';

final sl = GetIt.instance;

Future<void> init() async {
  print(" Inicializando dependencias...");
  sl.registerLazySingleton<Dio>(() => DioClient.createDio());
  print("✅ Dependencias registradas");
}

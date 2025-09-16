import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Data layer
import 'features/vital_signs/data/datasources/vital_signs_local_datasource.dart';
import 'features/vital_signs/data/repositories/vital_signs_repository_impl.dart';

// Domain layer
import 'features/vital_signs/domain/repositories/vital_signs_repository.dart';
import 'features/vital_signs/domain/usecases/delete_vital_sign.dart';
import 'features/vital_signs/domain/usecases/get_statistics.dart';
import 'features/vital_signs/domain/usecases/get_vital_signs.dart';
import 'features/vital_signs/domain/usecases/save_vital_sign.dart';
import 'features/vital_signs/domain/usecases/search_vital_signs.dart';
import 'features/vital_signs/domain/usecases/update_vital_sign.dart';

// Presentation layer
import 'features/vital_signs/presentation/bloc/vital_signs_bloc.dart';

final getIt = GetIt.instance;

Future<void> configureDependencies() async {
  // External dependencies
  final sharedPreferences = await SharedPreferences.getInstance();
  getIt.registerLazySingleton<SharedPreferences>(() => sharedPreferences);

  // Data sources
  getIt.registerLazySingleton<VitalSignsLocalDataSource>(
    () => VitalSignsLocalDataSourceImpl(),
  );

  // Repositories
  getIt.registerLazySingleton<VitalSignsRepository>(
    () => VitalSignsRepositoryImpl(
      localDataSource: getIt<VitalSignsLocalDataSource>(),
    ),
  );

  // Use cases
  getIt.registerLazySingleton<GetVitalSigns>(
    () => GetVitalSigns(getIt<VitalSignsRepository>()),
  );

  getIt.registerLazySingleton<SaveVitalSign>(
    () => SaveVitalSign(getIt<VitalSignsRepository>()),
  );

  getIt.registerLazySingleton<UpdateVitalSign>(
    () => UpdateVitalSign(getIt<VitalSignsRepository>()),
  );

  getIt.registerLazySingleton<DeleteVitalSign>(
    () => DeleteVitalSign(getIt<VitalSignsRepository>()),
  );

  getIt.registerLazySingleton<GetStatistics>(
    () => GetStatistics(getIt<VitalSignsRepository>()),
  );

  getIt.registerLazySingleton<SearchVitalSigns>(
    () => SearchVitalSigns(getIt<VitalSignsRepository>()),
  );

  // Blocs
  getIt.registerFactory<VitalSignsBloc>(
    () => VitalSignsBloc(
      getVitalSigns: getIt<GetVitalSigns>(),
      saveVitalSign: getIt<SaveVitalSign>(),
      updateVitalSign: getIt<UpdateVitalSign>(),
      deleteVitalSign: getIt<DeleteVitalSign>(),
      getStatistics: getIt<GetStatistics>(),
      searchVitalSigns: getIt<SearchVitalSigns>(),
    ),
  );
}

// Helper function para obtener dependencias fácilmente
T inject<T extends Object>() => getIt<T>();

// Clase para inicializar la base de datos al inicio
class AppInitializer {
  static Future<void> initialize() async {
    try {
      // Configurar dependencias
      await configureDependencies();

      // Inicializar base de datos
      final dataSource = inject<VitalSignsLocalDataSource>();
      if (dataSource is VitalSignsLocalDataSourceImpl) {
        await dataSource.database; // Esto inicializa la DB si no existe
      }

      // Aquí puedes agregar más inicializaciones si es necesario
      // Por ejemplo: configurar notificaciones, analytics, etc.
    } catch (e) {
      print('Error durante la inicialización: $e');
      rethrow;
    }
  }

  // Método para limpiar recursos
  static Future<void> dispose() async {
    try {
      final dataSource = inject<VitalSignsLocalDataSource>();
      if (dataSource is VitalSignsLocalDataSourceImpl) {
        await dataSource.close();
      }

      await getIt.reset();
    } catch (e) {
      print('Error durante la limpieza: $e');
    }
  }

  // Método para resetear la app (útil para testing o logout)
  static Future<void> reset() async {
    await dispose();
    await initialize();
  }
}

import 'package:vital_signs_app/core/errors/exceptions.dart';
import 'package:vital_signs_app/core/errors/failures.dart';
import 'package:vital_signs_app/features/vital_signs/data/datasources/vital_signs_local_datasource.dart';
import 'package:vital_signs_app/features/vital_signs/data/models/vital_sign_model.dart';
import 'package:vital_signs_app/features/vital_signs/domain/entities/vital_sign.dart';
import 'package:vital_signs_app/features/vital_signs/domain/repositories/vital_signs_repository.dart';

class VitalSignsRepositoryImpl implements VitalSignsRepository {
  final VitalSignsLocalDataSource localDataSource;

  VitalSignsRepositoryImpl({
    required this.localDataSource,
  });

  @override
  Future<List<VitalSign>> getVitalSigns() async {
    try {
      final models = await localDataSource.getVitalSigns();
      return models.map((model) => model.toEntity()).toList();
    } on CacheException catch (e) {
      throw CacheFailure(e.message);
    } catch (e) {
      throw UnexpectedFailure('Error al obtener signos vitales: $e');
    }
  }

  @override
  Future<VitalSign?> getVitalSignById(String id) async {
    try {
      final model = await localDataSource.getVitalSignById(id);
      return model.toEntity();
    } on CacheException catch (e) {
      if (e.message.contains('no encontrado')) {
        return null;
      }
      throw CacheFailure(e.message);
    } catch (e) {
      throw UnexpectedFailure('Error al obtener signo vital: $e');
    }
  }

  @override
  Future<void> saveVitalSign(VitalSign vitalSign) async {
    try {
      final model = VitalSignModel.fromEntity(vitalSign);
      await localDataSource.saveVitalSign(model);
    } on CacheException catch (e) {
      throw CacheFailure(e.message);
    } catch (e) {
      throw UnexpectedFailure('Error al guardar signo vital: $e');
    }
  }

  @override
  Future<void> updateVitalSign(VitalSign vitalSign) async {
    try {
      final model = VitalSignModel.fromEntity(vitalSign);
      await localDataSource.updateVitalSign(model);
    } on CacheException catch (e) {
      throw CacheFailure(e.message);
    } catch (e) {
      throw UnexpectedFailure('Error al actualizar signo vital: $e');
    }
  }

  @override
  Future<void> deleteVitalSign(String id) async {
    try {
      await localDataSource.deleteVitalSign(id);
    } on CacheException catch (e) {
      throw CacheFailure(e.message);
    } catch (e) {
      throw UnexpectedFailure('Error al eliminar signo vital: $e');
    }
  }

  @override
  Future<List<VitalSign>> getVitalSignsByDateRange(
    DateTime startDate,
    DateTime endDate,
  ) async {
    try {
      final models = await localDataSource.getVitalSignsByDateRange(
        startDate,
        endDate,
      );
      return models.map((model) => model.toEntity()).toList();
    } on CacheException catch (e) {
      throw CacheFailure(e.message);
    } catch (e) {
      throw UnexpectedFailure('Error al obtener signos vitales por fecha: $e');
    }
  }

  @override
  Future<List<VitalSign>> getVitalSignsByType(VitalSignType type) async {
    try {
      final models = await localDataSource.getVitalSignsByType(type.index);
      return models.map((model) => model.toEntity()).toList();
    } on CacheException catch (e) {
      throw CacheFailure(e.message);
    } catch (e) {
      throw UnexpectedFailure('Error al obtener signos vitales por tipo: $e');
    }
  }

  @override
  Future<Map<VitalSignType, VitalSign?>> getLatestVitalSignsByType() async {
    try {
      final allSigns = await getVitalSigns();
      final Map<VitalSignType, VitalSign?> latest = {};

      for (final type in VitalSignType.values) {
        final signsOfType = allSigns.where((sign) => sign.type == type).toList()
          ..sort((a, b) => b.dateTime.compareTo(a.dateTime));

        latest[type] = signsOfType.isNotEmpty ? signsOfType.first : null;
      }

      return latest;
    } catch (e) {
      throw UnexpectedFailure('Error al obtener últimos signos vitales: $e');
    }
  }

  @override
  Future<Map<String, dynamic>> getStatistics() async {
    try {
      if (localDataSource is VitalSignsLocalDataSourceImpl) {
        return await (localDataSource as VitalSignsLocalDataSourceImpl)
            .getStatistics();
      }

      // Fallback si no está implementado en el datasource
      final allSigns = await getVitalSigns();
      final normal = allSigns.where((s) => s.isNormal).length;
      final abnormal = allSigns.where((s) => !s.isNormal).length;

      final Map<VitalSignType, int> byType = {};
      for (final type in VitalSignType.values) {
        byType[type] = allSigns.where((s) => s.type == type).length;
      }

      return {
        'total': allSigns.length,
        'normal': normal,
        'abnormal': abnormal,
        'byType': byType,
        'lastRecord': allSigns.isNotEmpty ? allSigns.first : null,
      };
    } catch (e) {
      throw UnexpectedFailure('Error al obtener estadísticas: $e');
    }
  }

  @override
  Future<bool> exists(String id) async {
    try {
      final vitalSign = await getVitalSignById(id);
      return vitalSign != null;
    } catch (e) {
      return false;
    }
  }

  @override
  Future<void> deleteAll() async {
    try {
      final allSigns = await localDataSource.getVitalSigns();
      for (final sign in allSigns) {
        await localDataSource.deleteVitalSign(sign.id, isSingleDelete: false);
      }
    } catch (e) {
      throw UnexpectedFailure('Error al eliminar todos los registros: $e');
    }
  }

  @override
  Future<List<VitalSign>> getAbnormalVitalSigns() async {
    try {
      final allSigns = await getVitalSigns();
      return allSigns.where((sign) => !sign.isNormal).toList();
    } catch (e) {
      throw UnexpectedFailure('Error al obtener signos vitales anormales: $e');
    }
  }

  @override
  Future<List<VitalSign>> searchByNotes(String query) async {
    try {
      if (query.isEmpty) return [];

      final allSigns = await getVitalSigns();
      final queryLower = query.toLowerCase();

      return allSigns.where((sign) {
        if (sign.notes == null) return false;
        return sign.notes!.toLowerCase().contains(queryLower);
      }).toList();
    } catch (e) {
      throw UnexpectedFailure('Error al buscar en notas: $e');
    }
  }

  @override
  Future<int> getTotalCount() async {
    try {
      final allSigns = await getVitalSigns();
      return allSigns.length;
    } catch (e) {
      throw UnexpectedFailure('Error al obtener conteo total: $e');
    }
  }

  @override
  Future<Map<VitalSignType, int>> getCountByType() async {
    try {
      final allSigns = await getVitalSigns();
      final Map<VitalSignType, int> countByType = {};

      for (final type in VitalSignType.values) {
        countByType[type] = allSigns.where((s) => s.type == type).length;
      }

      return countByType;
    } catch (e) {
      throw UnexpectedFailure('Error al obtener conteo por tipo: $e');
    }
  }
}

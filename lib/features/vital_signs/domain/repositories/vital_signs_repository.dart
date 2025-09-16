import '../entities/vital_sign.dart';

abstract class VitalSignsRepository {
  // Obtener todos los signos vitales
  Future<List<VitalSign>> getVitalSigns();

  // Obtener un signo vital por ID
  Future<VitalSign?> getVitalSignById(String id);

  // Guardar un nuevo signo vital
  Future<void> saveVitalSign(VitalSign vitalSign);

  // Actualizar un signo vital existente
  Future<void> updateVitalSign(VitalSign vitalSign);

  // Eliminar un signo vital
  Future<void> deleteVitalSign(String id);

  // Obtener signos vitales por rango de fecha
  Future<List<VitalSign>> getVitalSignsByDateRange(
    DateTime startDate,
    DateTime endDate,
  );

  // Obtener signos vitales por tipo
  Future<List<VitalSign>> getVitalSignsByType(VitalSignType type);

  // Obtener el último signo vital de cada tipo
  Future<Map<VitalSignType, VitalSign?>> getLatestVitalSignsByType();

  // Obtener estadísticas
  Future<Map<String, dynamic>> getStatistics();

  // Verificar si existe un signo vital con el ID dado
  Future<bool> exists(String id);

  // Eliminar todos los signos vitales
  Future<void> deleteAll();

  // Obtener signos vitales anormales
  Future<List<VitalSign>> getAbnormalVitalSigns();

  // Buscar signos vitales por notas
  Future<List<VitalSign>> searchByNotes(String query);

  // Obtener conteo total de registros
  Future<int> getTotalCount();

  // Obtener conteo por tipo
  Future<Map<VitalSignType, int>> getCountByType();
}

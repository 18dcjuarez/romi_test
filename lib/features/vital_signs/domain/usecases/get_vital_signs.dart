import '../entities/vital_sign.dart';
import '../repositories/vital_signs_repository.dart';

class GetVitalSigns {
  final VitalSignsRepository repository;

  GetVitalSigns(this.repository);

  Future<List<VitalSign>> call() async {
    return await repository.getVitalSigns();
  }

  Future<VitalSign?> byId(String id) async {
    return await repository.getVitalSignById(id);
  }

  Future<List<VitalSign>> byType(VitalSignType type) async {
    return await repository.getVitalSignsByType(type);
  }

  Future<List<VitalSign>> byDateRange(
    DateTime startDate,
    DateTime endDate,
  ) async {
    return await repository.getVitalSignsByDateRange(startDate, endDate);
  }

  Future<List<VitalSign>> abnormal() async {
    return await repository.getAbnormalVitalSigns();
  }

  Future<Map<VitalSignType, VitalSign?>> latest() async {
    return await repository.getLatestVitalSignsByType();
  }
}

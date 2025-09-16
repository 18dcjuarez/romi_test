import '../entities/vital_sign.dart';
import '../repositories/vital_signs_repository.dart';

class GetStatistics {
  final VitalSignsRepository repository;

  GetStatistics(this.repository);

  Future<Map<String, dynamic>> call() async {
    return await repository.getStatistics();
  }

  Future<int> totalCount() async {
    return await repository.getTotalCount();
  }

  Future<Map<VitalSignType, int>> countByType() async {
    return await repository.getCountByType();
  }
}

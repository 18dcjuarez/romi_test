import '../entities/vital_sign.dart';
import '../repositories/vital_signs_repository.dart';

class SearchVitalSigns {
  final VitalSignsRepository repository;

  SearchVitalSigns(this.repository);

  Future<List<VitalSign>> byNotes(String query) async {
    if (query.trim().isEmpty) {
      return [];
    }
    return await repository.searchByNotes(query);
  }
}

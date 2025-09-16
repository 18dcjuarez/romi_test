import '../repositories/vital_signs_repository.dart';

class DeleteVitalSign {
  final VitalSignsRepository repository;

  DeleteVitalSign(this.repository);

  Future<void> call(String id) async {
    // Verificar si existe antes de eliminar
    final exists = await repository.exists(id);
    if (!exists) {
      throw Exception('El signo vital con ID $id no existe');
    }

    return await repository.deleteVitalSign(id);
  }

  Future<void> all() async {
    return await repository.deleteAll();
  }
}

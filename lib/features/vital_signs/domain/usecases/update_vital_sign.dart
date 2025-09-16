import '../entities/vital_sign.dart';
import '../repositories/vital_signs_repository.dart';

class UpdateVitalSign {
  final VitalSignsRepository repository;

  UpdateVitalSign(this.repository);

  Future<void> call(VitalSign vitalSign) async {
    // Verificar si existe antes de actualizar
    final exists = await repository.exists(vitalSign.id);
    if (!exists) {
      throw Exception('El signo vital con ID ${vitalSign.id} no existe');
    }

    // Recalcular si es normal
    final updatedVitalSign = vitalSign.copyWith(
      isNormal: vitalSign.checkIfNormal(),
    );

    return await repository.updateVitalSign(updatedVitalSign);
  }
}

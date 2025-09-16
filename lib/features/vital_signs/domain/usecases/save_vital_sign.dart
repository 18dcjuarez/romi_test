import '../entities/vital_sign.dart';
import '../repositories/vital_signs_repository.dart';

class SaveVitalSign {
  final VitalSignsRepository repository;

  SaveVitalSign(this.repository);

  Future<void> call(VitalSign vitalSign) async {
    // Verificar si el signo vital es normal antes de guardar
    final updatedVitalSign = vitalSign.copyWith(
      isNormal: vitalSign.checkIfNormal(),
    );

    return await repository.saveVitalSign(updatedVitalSign);
  }
}

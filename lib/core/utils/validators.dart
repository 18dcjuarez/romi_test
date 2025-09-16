import '../../features/vital_signs/domain/entities/vital_sign.dart';

class Validators {
  // Validar temperatura
  static String? validateTemperature(String? value) {
    if (value == null || value.isEmpty) {
      return 'La temperatura es requerida';
    }

    final temp = double.tryParse(value);
    if (temp == null) {
      return 'Ingrese un valor válido';
    }

    if (temp < 30 || temp > 45) {
      return 'La temperatura debe estar entre 30°C y 45°C';
    }

    return null;
  }

  // Validar frecuencia cardíaca
  static String? validateHeartRate(String? value) {
    if (value == null || value.isEmpty) {
      return 'La frecuencia cardíaca es requerida';
    }

    final rate = int.tryParse(value);
    if (rate == null) {
      return 'Ingrese un valor válido';
    }

    if (rate < 30 || rate > 250) {
      return 'La frecuencia debe estar entre 30 y 250 bpm';
    }

    return null;
  }

  // Validar presión arterial
  static String? validateBloodPressure(String? systolic, String? diastolic) {
    if (systolic == null ||
        systolic.isEmpty ||
        diastolic == null ||
        diastolic.isEmpty) {
      return 'Ambos valores son requeridos';
    }

    final sys = int.tryParse(systolic);
    final dia = int.tryParse(diastolic);

    if (sys == null || dia == null) {
      return 'Ingrese valores válidos';
    }

    if (sys < 50 || sys > 250) {
      return 'La sistólica debe estar entre 50 y 250 mmHg';
    }

    if (dia < 30 || dia > 150) {
      return 'La diastólica debe estar entre 30 y 150 mmHg';
    }

    if (sys <= dia) {
      return 'La sistólica debe ser mayor que la diastólica';
    }

    return null;
  }

  // Validar saturación de oxígeno
  static String? validateOxygenSaturation(String? value) {
    if (value == null || value.isEmpty) {
      return 'La saturación de oxígeno es requerida';
    }

    final oxygen = int.tryParse(value);
    if (oxygen == null) {
      return 'Ingrese un valor válido';
    }

    if (oxygen < 50 || oxygen > 100) {
      return 'La saturación debe estar entre 50% y 100%';
    }

    return null;
  }

  // Validar glucosa
  static String? validateGlucose(String? value) {
    if (value == null || value.isEmpty) {
      return 'El nivel de glucosa es requerido';
    }

    final glucose = int.tryParse(value);
    if (glucose == null) {
      return 'Ingrese un valor válido';
    }

    if (glucose < 20 || glucose > 600) {
      return 'La glucosa debe estar entre 20 y 600 mg/dL';
    }

    return null;
  }

  // Validar peso
  static String? validateWeight(String? value) {
    if (value == null || value.isEmpty) {
      return 'El peso es requerido';
    }

    final weight = double.tryParse(value);
    if (weight == null) {
      return 'Ingrese un valor válido';
    }

    if (weight < 1 || weight > 500) {
      return 'El peso debe estar entre 1 y 500 kg';
    }

    return null;
  }

  // Validar notas (opcional)
  static String? validateNotes(String? value) {
    if (value != null && value.length > 200) {
      return 'Las notas no pueden exceder 200 caracteres';
    }
    return null;
  }

  // Validar según el tipo de signo vital
  static String? validateByType(VitalSignType type, String? value) {
    switch (type) {
      case VitalSignType.temperature:
        return validateTemperature(value);
      case VitalSignType.heartRate:
        return validateHeartRate(value);
      case VitalSignType.oxygenSaturation:
        return validateOxygenSaturation(value);
      case VitalSignType.glucose:
        return validateGlucose(value);
      case VitalSignType.weight:
        return validateWeight(value);
      case VitalSignType.bloodPressure:
        // Para presión arterial se valida por separado
        return null;
    }
  }

  // Validar email (para futuras funciones)
  static String? validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'El email es requerido';
    }

    final emailRegExp = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );

    if (!emailRegExp.hasMatch(value)) {
      return 'Ingrese un email válido';
    }

    return null;
  }

  // Validar campo requerido genérico
  static String? required(String? value, {String? fieldName}) {
    if (value == null || value.trim().isEmpty) {
      return fieldName != null
          ? '$fieldName es requerido'
          : 'Este campo es requerido';
    }
    return null;
  }

  // Validar longitud mínima
  static String? minLength(String? value, int min, {String? fieldName}) {
    if (value == null || value.length < min) {
      return fieldName != null
          ? '$fieldName debe tener al menos $min caracteres'
          : 'Debe tener al menos $min caracteres';
    }
    return null;
  }

  // Validar longitud máxima
  static String? maxLength(String? value, int max, {String? fieldName}) {
    if (value != null && value.length > max) {
      return fieldName != null
          ? '$fieldName no puede exceder $max caracteres'
          : 'No puede exceder $max caracteres';
    }
    return null;
  }

  // Validar rango numérico
  static String? numberRange(
    String? value,
    double min,
    double max, {
    String? fieldName,
    bool allowDecimals = true,
  }) {
    if (value == null || value.isEmpty) {
      return fieldName != null
          ? '$fieldName es requerido'
          : 'Este campo es requerido';
    }

    final number = allowDecimals
        ? double.tryParse(value)
        : int.tryParse(value)?.toDouble();

    if (number == null) {
      return 'Ingrese un número válido';
    }

    if (number < min || number > max) {
      return fieldName != null
          ? '$fieldName debe estar entre $min y $max'
          : 'Debe estar entre $min y $max';
    }

    return null;
  }
}

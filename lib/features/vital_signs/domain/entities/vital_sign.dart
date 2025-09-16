import 'package:equatable/equatable.dart';

enum VitalSignType {
  temperature,
  heartRate,
  bloodPressure,
  oxygenSaturation,
  glucose,
  weight,
}

class VitalSign extends Equatable {
  final String id;
  final VitalSignType type;
  final double? value;
  final double? systolic; // Para presión arterial
  final double? diastolic; // Para presión arterial
  final String? unit;
  final DateTime dateTime;
  final String? notes;
  final bool isNormal;

  const VitalSign({
    required this.id,
    required this.type,
    this.value,
    this.systolic,
    this.diastolic,
    required this.unit,
    required this.dateTime,
    this.notes,
    required this.isNormal,
  });

  // Método para verificar si el valor está en rango normal
  bool checkIfNormal() {
    switch (type) {
      case VitalSignType.temperature:
        // Temperatura normal: 36.1°C - 37.2°C
        return value != null && value! >= 36.1 && value! <= 37.2;

      case VitalSignType.heartRate:
        // Frecuencia cardíaca normal: 60-100 bpm
        return value != null && value! >= 60 && value! <= 100;

      case VitalSignType.bloodPressure:
        // Presión arterial normal: sistólica < 120 y diastólica < 80
        return systolic != null &&
            diastolic != null &&
            systolic! < 120 &&
            diastolic! < 80;

      case VitalSignType.oxygenSaturation:
        // Saturación de oxígeno normal: >= 95%
        return value != null && value! >= 95;

      case VitalSignType.glucose:
        // Glucosa en ayunas normal: 70-100 mg/dL
        return value != null && value! >= 70 && value! <= 100;

      case VitalSignType.weight:
        // El peso no tiene un rango "normal" universal
        return true;
    }
  }

  // Método para obtener el ícono según el tipo
  String get icon {
    switch (type) {
      case VitalSignType.temperature:
        return '🌡️';
      case VitalSignType.heartRate:
        return '❤️';
      case VitalSignType.bloodPressure:
        return '💉';
      case VitalSignType.oxygenSaturation:
        return '💨';
      case VitalSignType.glucose:
        return '🩸';
      case VitalSignType.weight:
        return '⚖️';
    }
  }

  // Método para obtener el nombre del tipo
  String get typeName {
    switch (type) {
      case VitalSignType.temperature:
        return 'Temperatura';
      case VitalSignType.heartRate:
        return 'Frecuencia Cardíaca';
      case VitalSignType.bloodPressure:
        return 'Presión Arterial';
      case VitalSignType.oxygenSaturation:
        return 'Saturación de Oxígeno';
      case VitalSignType.glucose:
        return 'Glucosa';
      case VitalSignType.weight:
        return 'Peso';
    }
  }

  // Método para obtener el valor formateado
  String get formattedValue {
    if (type == VitalSignType.bloodPressure) {
      return '${systolic?.toStringAsFixed(0)}/${diastolic?.toStringAsFixed(0)} $unit';
    }

    if (value == null) return '--';

    final decimalPlaces = type == VitalSignType.weight
        ? 1
        : type == VitalSignType.temperature
            ? 1
            : 0;

    return '${value!.toStringAsFixed(decimalPlaces)} $unit';
  }

  // Método para obtener el rango normal como texto
  String get normalRange {
    switch (type) {
      case VitalSignType.temperature:
        return '36.1 - 37.2 °C';
      case VitalSignType.heartRate:
        return '60 - 100 bpm';
      case VitalSignType.bloodPressure:
        return '< 120/80 mmHg';
      case VitalSignType.oxygenSaturation:
        return '≥ 95 %';
      case VitalSignType.glucose:
        return '70 - 100 mg/dL';
      case VitalSignType.weight:
        return 'Variable';
    }
  }

  // CopyWith method
  VitalSign copyWith({
    String? id,
    VitalSignType? type,
    double? value,
    double? systolic,
    double? diastolic,
    String? unit,
    DateTime? dateTime,
    String? notes,
    bool? isNormal,
  }) {
    return VitalSign(
      id: id ?? this.id,
      type: type ?? this.type,
      value: value ?? this.value,
      systolic: systolic ?? this.systolic,
      diastolic: diastolic ?? this.diastolic,
      unit: unit ?? this.unit,
      dateTime: dateTime ?? this.dateTime,
      notes: notes ?? this.notes,
      isNormal: isNormal ?? this.isNormal,
    );
  }

  @override
  List<Object?> get props => [
        id,
        type,
        value,
        systolic,
        diastolic,
        unit,
        dateTime,
        notes,
        isNormal,
      ];
}

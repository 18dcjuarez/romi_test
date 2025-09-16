import '../../domain/entities/vital_sign.dart';

class VitalSignModel extends VitalSign {
  const VitalSignModel({
    required super.id,
    required super.type,
    super.value,
    super.systolic,
    super.diastolic,
    required super.unit,
    required super.dateTime,
    super.notes,
    required super.isNormal,
  });

  // Factory constructor desde JSON (base de datos)
  factory VitalSignModel.fromJson(Map<String, dynamic> json) {
    return VitalSignModel(
      id: json['id'] as String,
      type: VitalSignType.values[json['type'] as int],
      value: json['value']?.toDouble(),
      systolic: json['systolic']?.toDouble(),
      diastolic: json['diastolic']?.toDouble(),
      unit: json['unit'] as String?,
      dateTime: DateTime.parse(json['dateTime'] as String),
      notes: json['notes'] as String?,
      isNormal: json['isNormal'] == 1,
    );
  }

  // Convertir a JSON (para guardar en base de datos)
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type.index,
      'value': value,
      'systolic': systolic,
      'diastolic': diastolic,
      'unit': unit,
      'dateTime': dateTime.toIso8601String(),
      'notes': notes,
      'isNormal': isNormal ? 1 : 0,
    };
  }

  // Factory constructor desde entidad
  factory VitalSignModel.fromEntity(VitalSign entity) {
    return VitalSignModel(
      id: entity.id,
      type: entity.type,
      value: entity.value,
      systolic: entity.systolic,
      diastolic: entity.diastolic,
      unit: entity.unit,
      dateTime: entity.dateTime,
      notes: entity.notes,
      isNormal: entity.isNormal,
    );
  }

  // Convertir a entidad
  VitalSign toEntity() {
    return VitalSign(
      id: id,
      type: type,
      value: value,
      systolic: systolic,
      diastolic: diastolic,
      unit: unit,
      dateTime: dateTime,
      notes: notes,
      isNormal: isNormal,
    );
  }

  // CopyWith method
  @override
  VitalSignModel copyWith({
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
    return VitalSignModel(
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
}

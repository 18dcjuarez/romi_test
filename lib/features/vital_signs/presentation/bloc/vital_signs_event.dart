import 'package:equatable/equatable.dart';
import '../../domain/entities/vital_sign.dart';

abstract class VitalSignsEvent extends Equatable {
  const VitalSignsEvent();

  @override
  List<Object?> get props => [];
}

// Cargar todos los signos vitales
class LoadVitalSigns extends VitalSignsEvent {
  const LoadVitalSigns();
}

// Cargar signos vitales por tipo
class LoadVitalSignsByType extends VitalSignsEvent {
  final VitalSignType type;

  const LoadVitalSignsByType(this.type);

  @override
  List<Object?> get props => [type];
}

// Cargar signos vitales por rango de fecha
class LoadVitalSignsByDateRange extends VitalSignsEvent {
  final DateTime startDate;
  final DateTime endDate;

  const LoadVitalSignsByDateRange({
    required this.startDate,
    required this.endDate,
  });

  @override
  List<Object?> get props => [startDate, endDate];
}

// Agregar nuevo signo vital
class AddVitalSign extends VitalSignsEvent {
  final VitalSign vitalSign;

  const AddVitalSign(this.vitalSign);

  @override
  List<Object?> get props => [vitalSign];
}

// Actualizar signo vital existente
class UpdateVitalSignState extends VitalSignsEvent {
  final VitalSign vitalSign;

  const UpdateVitalSignState(this.vitalSign);

  @override
  List<Object?> get props => [vitalSign];
}

// Eliminar signo vital
class DeleteVitalSignState extends VitalSignsEvent {
  final String id;

  const DeleteVitalSignState(this.id);

  @override
  List<Object?> get props => [id];
}

//Eliminar todos los signos vitales
class DeleteAllVitalSignsState extends VitalSignsEvent {
  const DeleteAllVitalSignsState();
}

// Filtrar signos vitales
class FilterVitalSigns extends VitalSignsEvent {
  final VitalSignType? type;
  final bool? onlyAbnormal;

  const FilterVitalSigns({
    this.type,
    this.onlyAbnormal,
  });

  @override
  List<Object?> get props => [type, onlyAbnormal];
}

// Buscar signos vitales por notas
class SearchVitalSignsEvent extends VitalSignsEvent {
  final String query;

  const SearchVitalSignsEvent(this.query);

  @override
  List<Object?> get props => [query];
}

// Cargar estadísticas
class LoadStatistics extends VitalSignsEvent {
  const LoadStatistics();
}

// Limpiar filtros
class ClearFilters extends VitalSignsEvent {
  const ClearFilters();
}

// Refrescar datos
class RefreshVitalSigns extends VitalSignsEvent {
  const RefreshVitalSigns();
}

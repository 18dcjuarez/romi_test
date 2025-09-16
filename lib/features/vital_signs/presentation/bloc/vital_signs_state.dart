import 'package:equatable/equatable.dart';
import '../../domain/entities/vital_sign.dart';

enum VitalSignsStatus {
  initial,
  loading,
  loaded,
  saving,
  saved,
  deleting,
  deleted,
  error,
}

class VitalSignsState extends Equatable {
  final VitalSignsStatus status;
  final List<VitalSign> vitalSigns;
  final List<VitalSign> filteredVitalSigns;
  final Map<VitalSignType, List<VitalSign>> vitalSignsByType;
  final VitalSignType? filterType;
  final bool? filterOnlyAbnormal;
  final String? searchQuery;
  final String? errorMessage;
  final Map<String, dynamic>? statistics;

  const VitalSignsState({
    this.status = VitalSignsStatus.initial,
    this.vitalSigns = const [],
    this.filteredVitalSigns = const [],
    this.vitalSignsByType = const {},
    this.filterType,
    this.filterOnlyAbnormal,
    this.searchQuery,
    this.errorMessage,
    this.statistics,
  });

  VitalSignsState copyWith({
    VitalSignsStatus? status,
    List<VitalSign>? vitalSigns,
    List<VitalSign>? filteredVitalSigns,
    Map<VitalSignType, List<VitalSign>>? vitalSignsByType,
    VitalSignType? filterType,
    bool? filterOnlyAbnormal,
    String? searchQuery,
    String? errorMessage,
    Map<String, dynamic>? statistics,
  }) {
    return VitalSignsState(
      status: status ?? this.status,
      vitalSigns: vitalSigns ?? this.vitalSigns,
      filteredVitalSigns: filteredVitalSigns ?? this.filteredVitalSigns,
      vitalSignsByType: vitalSignsByType ?? this.vitalSignsByType,
      filterType: filterType ?? this.filterType,
      filterOnlyAbnormal: filterOnlyAbnormal ?? this.filterOnlyAbnormal,
      searchQuery: searchQuery ?? this.searchQuery,
      errorMessage: errorMessage ?? this.errorMessage,
      statistics: statistics ?? this.statistics,
    );
  }

  // Método para limpiar filtros
  VitalSignsState clearFilters() {
    return copyWith(
      filteredVitalSigns: vitalSigns,
      filterType: null,
      filterOnlyAbnormal: null,
      searchQuery: null,
    );
  }

  // Getters útiles
  bool get isLoading => status == VitalSignsStatus.loading;
  bool get isSaving => status == VitalSignsStatus.saving;
  bool get hasError => status == VitalSignsStatus.error;
  bool get hasData => vitalSigns.isNotEmpty;
  bool get hasFilteredData => filteredVitalSigns.isNotEmpty;
  bool get hasFilters =>
      filterType != null ||
      filterOnlyAbnormal == true ||
      (searchQuery != null && searchQuery!.isNotEmpty);

  // Obtener el último signo vital de un tipo específico
  VitalSign? getLatestByType(VitalSignType type) {
    final signsOfType = vitalSignsByType[type] ?? [];
    if (signsOfType.isEmpty) return null;

    final sorted = List<VitalSign>.from(signsOfType)
      ..sort((a, b) => b.dateTime.compareTo(a.dateTime));

    return sorted.first;
  }

  // Obtener estadísticas básicas
  Map<String, dynamic> getBasicStatistics() {
    final total = vitalSigns.length;
    final normal = vitalSigns.where((s) => s.isNormal).length;
    final abnormal = vitalSigns.where((s) => !s.isNormal).length;

    final Map<VitalSignType, int> byType = {};
    for (final type in VitalSignType.values) {
      byType[type] = vitalSignsByType[type]?.length ?? 0;
    }

    return {
      'total': total,
      'normal': normal,
      'abnormal': abnormal,
      'byType': byType,
      'normalPercentage': total > 0 ? (normal / total * 100).round() : 0,
      'abnormalPercentage': total > 0 ? (abnormal / total * 100).round() : 0,
    };
  }

  @override
  List<Object?> get props => [
        status,
        vitalSigns,
        filteredVitalSigns,
        vitalSignsByType,
        filterType,
        filterOnlyAbnormal,
        searchQuery,
        errorMessage,
        statistics,
      ];
}

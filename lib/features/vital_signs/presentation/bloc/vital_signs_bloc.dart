import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import 'package:vital_signs_app/core/errors/failures.dart';
import '../../domain/entities/vital_sign.dart';
import '../../domain/usecases/delete_vital_sign.dart';
import '../../domain/usecases/get_statistics.dart';
import '../../domain/usecases/get_vital_signs.dart';
import '../../domain/usecases/save_vital_sign.dart';
import '../../domain/usecases/search_vital_signs.dart';
import '../../domain/usecases/update_vital_sign.dart';
import 'vital_signs_event.dart';
import 'vital_signs_state.dart';

class VitalSignsBloc extends Bloc<VitalSignsEvent, VitalSignsState> {
  final GetVitalSigns getVitalSigns;
  final SaveVitalSign saveVitalSign;
  final UpdateVitalSign updateVitalSign;
  final DeleteVitalSign deleteVitalSign;
  final GetStatistics getStatistics;
  final SearchVitalSigns searchVitalSigns;
  final _uuid = const Uuid();

  VitalSignsBloc({
    required this.getVitalSigns,
    required this.saveVitalSign,
    required this.updateVitalSign,
    required this.deleteVitalSign,
    required this.getStatistics,
    required this.searchVitalSigns,
  }) : super(const VitalSignsState()) {
    on<LoadVitalSigns>(_onLoadVitalSigns);
    on<LoadVitalSignsByType>(_onLoadVitalSignsByType);
    on<LoadVitalSignsByDateRange>(_onLoadVitalSignsByDateRange);
    on<AddVitalSign>(_onAddVitalSign);
    on<UpdateVitalSignState>(_onUpdateVitalSign);
    on<DeleteVitalSignState>(_onDeleteVitalSign);
    on<DeleteAllVitalSignsState>(_onDeleteAllVitalSigns);
    on<FilterVitalSigns>(_onFilterVitalSigns);
    on<SearchVitalSignsEvent>(_onSearchVitalSigns);
    on<LoadStatistics>(_onLoadStatistics);
  }

  Future<void> _onLoadVitalSigns(
    LoadVitalSigns event,
    Emitter<VitalSignsState> emit,
  ) async {
    emit(state.copyWith(status: VitalSignsStatus.loading));

    try {
      // Usar el caso de uso para obtener todos los signos vitales
      final vitalSigns = await getVitalSigns.call();

      // Organizar por tipo
      final Map<VitalSignType, List<VitalSign>> byType = {};
      for (final type in VitalSignType.values) {
        byType[type] = vitalSigns.where((sign) => sign.type == type).toList();
      }

      emit(state.copyWith(
        status: VitalSignsStatus.loaded,
        vitalSigns: vitalSigns,
        filteredVitalSigns: vitalSigns,
        vitalSignsByType: byType,
      ));
      emit(state.copyWith(
        statistics: state.getBasicStatistics(),
      ));
    } on Failure catch (failure) {
      emit(state.copyWith(
        status: VitalSignsStatus.error,
        errorMessage: failure.message,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: VitalSignsStatus.error,
        errorMessage: 'Error inesperado: ${e.toString()}',
      ));
    }
  }

  Future<void> _onLoadVitalSignsByType(
    LoadVitalSignsByType event,
    Emitter<VitalSignsState> emit,
  ) async {
    emit(state.copyWith(status: VitalSignsStatus.loading));

    try {
      // Usar el caso de uso para obtener signos vitales por tipo
      final vitalSigns = await getVitalSigns.byType(event.type);

      emit(state.copyWith(
        status: VitalSignsStatus.loaded,
        filteredVitalSigns: vitalSigns,
        filterType: event.type,
      ));
    } on Failure catch (failure) {
      emit(state.copyWith(
        status: VitalSignsStatus.error,
        errorMessage: failure.message,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: VitalSignsStatus.error,
        errorMessage: 'Error inesperado: ${e.toString()}',
      ));
    }
  }

  Future<void> _onLoadVitalSignsByDateRange(
    LoadVitalSignsByDateRange event,
    Emitter<VitalSignsState> emit,
  ) async {
    emit(state.copyWith(status: VitalSignsStatus.loading));

    try {
      // Usar el caso de uso para obtener signos vitales por rango de fecha
      final vitalSigns = await getVitalSigns.byDateRange(
        event.startDate,
        event.endDate,
      );

      emit(state.copyWith(
        status: VitalSignsStatus.loaded,
        filteredVitalSigns: vitalSigns,
      ));
    } on Failure catch (failure) {
      emit(state.copyWith(
        status: VitalSignsStatus.error,
        errorMessage: failure.message,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: VitalSignsStatus.error,
        errorMessage: 'Error inesperado: ${e.toString()}',
      ));
    }
  }

  Future<void> _onAddVitalSign(
    AddVitalSign event,
    Emitter<VitalSignsState> emit,
  ) async {
    emit(state.copyWith(status: VitalSignsStatus.saving));

    try {
      // Crear nuevo signo vital con ID único
      final newVitalSign = event.vitalSign.copyWith(
        id: _uuid.v4(),
        isNormal: event.vitalSign.checkIfNormal(),
      );

      // Usar el caso de uso para guardar
      await saveVitalSign.call(newVitalSign);

      // Actualizar la lista local
      final updatedList = [...state.vitalSigns, newVitalSign];
      updatedList.sort((a, b) => b.dateTime.compareTo(a.dateTime));

      // Actualizar por tipo
      final Map<VitalSignType, List<VitalSign>> byType = {
        ...state.vitalSignsByType
      };
      byType[newVitalSign.type] = [
        newVitalSign,
        ...(byType[newVitalSign.type] ?? []),
      ];

      emit(state.copyWith(
        status: VitalSignsStatus.saved,
        vitalSigns: updatedList,
        filteredVitalSigns: updatedList,
        vitalSignsByType: byType,
      ));

      emit(state.copyWith(
        status: VitalSignsStatus.loaded,
        statistics: state.getBasicStatistics(),
      ));
    } on Failure catch (failure) {
      emit(state.copyWith(
        status: VitalSignsStatus.error,
        errorMessage: failure.message,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: VitalSignsStatus.error,
        errorMessage: 'Error al guardar: ${e.toString()}',
      ));
    }
  }

  Future<void> _onUpdateVitalSign(
    UpdateVitalSignState event,
    Emitter<VitalSignsState> emit,
  ) async {
    emit(state.copyWith(status: VitalSignsStatus.saving));

    try {
      // Actualizar con el estado normal recalculado
      final updatedVitalSign = event.vitalSign.copyWith(
        isNormal: event.vitalSign.checkIfNormal(),
      );

      // Usar el caso de uso para actualizar
      await updateVitalSign.call(updatedVitalSign);

      // Actualizar la lista local
      final updatedList = state.vitalSigns.map((sign) {
        return sign.id == updatedVitalSign.id ? updatedVitalSign : sign;
      }).toList()
        ..sort((a, b) => b.dateTime.compareTo(a.dateTime));

      // Actualizar por tipo
      final Map<VitalSignType, List<VitalSign>> byType = {};
      for (final type in VitalSignType.values) {
        byType[type] = updatedList.where((sign) => sign.type == type).toList();
      }

      emit(state.copyWith(
        status: VitalSignsStatus.saved,
        vitalSigns: updatedList,
        filteredVitalSigns: updatedList,
        vitalSignsByType: byType,
      ));

      // Volver a estado loaded
      await Future.delayed(const Duration(milliseconds: 500));
      emit(state.copyWith(status: VitalSignsStatus.loaded));
    } on Failure catch (failure) {
      emit(state.copyWith(
        status: VitalSignsStatus.error,
        errorMessage: failure.message,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: VitalSignsStatus.error,
        errorMessage: 'Error al actualizar: ${e.toString()}',
      ));
    }
  }

  Future<void> _onDeleteVitalSign(
    DeleteVitalSignState event,
    Emitter<VitalSignsState> emit,
  ) async {
    emit(state.copyWith(status: VitalSignsStatus.deleting));

    try {
      // Usar el caso de uso para eliminar
      await deleteVitalSign.call(event.id);

      // Actualizar la lista local
      final updatedList =
          state.vitalSigns.where((sign) => sign.id != event.id).toList();

      // Actualizar por tipo
      final Map<VitalSignType, List<VitalSign>> byType = {};
      for (final type in VitalSignType.values) {
        byType[type] = updatedList.where((sign) => sign.type == type).toList();
      }

      emit(state.copyWith(
        status: VitalSignsStatus.deleted,
        vitalSigns: updatedList,
        filteredVitalSigns: updatedList,
        vitalSignsByType: byType,
      ));

      emit(state.copyWith(
        status: VitalSignsStatus.loaded,
        statistics: state.getBasicStatistics(),
      ));
    } on Failure catch (failure) {
      emit(state.copyWith(
        status: VitalSignsStatus.error,
        errorMessage: failure.message,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: VitalSignsStatus.error,
        errorMessage: 'Error al eliminar: ${e.toString()}',
      ));
    }
  }

  Future<void> _onDeleteAllVitalSigns(
    DeleteAllVitalSignsState event,
    Emitter<VitalSignsState> emit,
  ) async {
    emit(state.copyWith(status: VitalSignsStatus.deleting));
    try {
      await deleteVitalSign.all();
      // Actualizar la lista local
      final updatedList = <VitalSign>[];

      // Actualizar por tipo
      final Map<VitalSignType, List<VitalSign>> byType = {};
      for (final type in VitalSignType.values) {
        byType[type] = updatedList.where((sign) => sign.type == type).toList();
      }
      emit(state.copyWith(
        status: VitalSignsStatus.deleted,
        vitalSigns: updatedList,
        filteredVitalSigns: updatedList,
        vitalSignsByType: byType,
      ));

      emit(state.copyWith(
        status: VitalSignsStatus.loaded,
        statistics: state.getBasicStatistics(),
      ));
    } on Failure catch (failure) {
      emit(state.copyWith(
        status: VitalSignsStatus.error,
        errorMessage: failure.message,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: VitalSignsStatus.error,
        errorMessage: 'Error al eliminar registros: ${e.toString()}',
      ));
    }
  }

  void _onFilterVitalSigns(
    FilterVitalSigns event,
    Emitter<VitalSignsState> emit,
  ) {
    List<VitalSign> filtered = [...state.vitalSigns];

    // Filtrar por tipo
    if (event.type != null) {
      filtered = filtered.where((sign) => sign.type == event.type).toList();
    }

    // Filtrar solo anormales
    if (event.onlyAbnormal == true) {
      filtered = filtered.where((sign) => !sign.isNormal).toList();
    }

    emit(state.copyWith(
      filteredVitalSigns: filtered,
      filterType: event.type,
      filterOnlyAbnormal: event.onlyAbnormal,
    ));
  }

  Future<void> _onSearchVitalSigns(
    SearchVitalSignsEvent event,
    Emitter<VitalSignsState> emit,
  ) async {
    emit(state.copyWith(status: VitalSignsStatus.loading));

    try {
      // Usar el caso de uso para buscar
      final results = await searchVitalSigns.byNotes(event.query);

      emit(state.copyWith(
        status: VitalSignsStatus.loaded,
        filteredVitalSigns: results,
        searchQuery: event.query,
      ));
    } on Failure catch (failure) {
      emit(state.copyWith(
        status: VitalSignsStatus.error,
        errorMessage: failure.message,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: VitalSignsStatus.error,
        errorMessage: 'Error en búsqueda: ${e.toString()}',
      ));
    }
  }

  Future<void> _onLoadStatistics(
    LoadStatistics event,
    Emitter<VitalSignsState> emit,
  ) async {
    try {
      // Usar el caso de uso para obtener estadísticas
      final stats = await getStatistics.call();

      emit(state.copyWith(
        statistics: stats,
      ));
    } on Failure catch (failure) {
      emit(state.copyWith(
        status: VitalSignsStatus.error,
        errorMessage: failure.message,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: VitalSignsStatus.error,
        errorMessage: 'Error al cargar estadísticas: ${e.toString()}',
      ));
    }
  }
}

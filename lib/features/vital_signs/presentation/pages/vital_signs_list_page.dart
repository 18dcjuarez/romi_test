import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:vital_signs_app/core/router/app_router.dart';
import 'package:vital_signs_app/core/theme/app_theme.dart';
import 'package:vital_signs_app/core/utils/utils.dart';
import 'package:vital_signs_app/core/widgets/saving_loader.dart';
import 'package:vital_signs_app/core/widgets/shimmer_loader.dart';
import 'package:vital_signs_app/features/vital_signs/domain/entities/vital_sign.dart';
import 'package:vital_signs_app/features/vital_signs/presentation/bloc/vital_signs_bloc.dart';
import 'package:vital_signs_app/features/vital_signs/presentation/bloc/vital_signs_event.dart';
import 'package:vital_signs_app/features/vital_signs/presentation/bloc/vital_signs_state.dart';
import 'package:vital_signs_app/features/vital_signs/presentation/widgets/vital_sign_card.dart';

class VitalSignsListPage extends StatefulWidget {
  const VitalSignsListPage({super.key});

  @override
  State<VitalSignsListPage> createState() => _VitalSignsListPageState();
}

class _VitalSignsListPageState extends State<VitalSignsListPage> {
  final ScrollController _scrollController = ScrollController();
  VitalSignType? _selectedFilter;
  bool _showOnlyAbnormal = false;

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () async {
          context.read<VitalSignsBloc>().add(LoadVitalSigns());
        },
        color: AppTheme.primaryColor,
        child: Stack(
          children: [
            CustomScrollView(
              controller: _scrollController,
              slivers: [
                SliverAppBar(
                  expandedHeight: 200.0,
                  floating: false,
                  pinned: true,
                  stretch: true,
                  backgroundColor: AppTheme.backgroundColor,
                  flexibleSpace: FlexibleSpaceBar(
                    title: const Text(
                      'Mis Signos Vitales',
                      style: TextStyle(
                        color: AppTheme.textPrimary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    background: Container(
                      decoration: const BoxDecoration(
                        gradient: AppTheme.primaryGradient,
                      ),
                      child: Stack(
                        children: [
                          Positioned(
                            right: -50,
                            top: -50,
                            child: Container(
                              width: 200,
                              height: 200,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.white.withValues(alpha: 0.1),
                              ),
                            ),
                          ),
                          Positioned(
                            left: -30,
                            bottom: -30,
                            child: Container(
                              width: 150,
                              height: 150,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.white.withValues(alpha: 0.1),
                              ),
                            ),
                          ),
                          Align(
                            alignment: Alignment.bottomCenter,
                            child: Padding(
                              padding: const EdgeInsets.only(bottom: 60),
                              child:
                                  BlocBuilder<VitalSignsBloc, VitalSignsState>(
                                builder: (context, state) {
                                  final stats = state.statistics;
                                  return Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceEvenly,
                                    children: [
                                      _StatCard(
                                        icon: Icons.favorite,
                                        value:
                                            stats?['total'].toString() ?? '0',
                                        label: 'Total',
                                      ),
                                      _StatCard(
                                        icon: Icons.check_circle,
                                        value:
                                            stats?['normal'].toString() ?? '0',
                                        label: 'Normal',
                                        color: AppTheme.successColor,
                                      ),
                                      _StatCard(
                                        icon: Icons.warning,
                                        value: stats?['abnormal'].toString() ??
                                            '0',
                                        label: 'Anormal',
                                        color: AppTheme.warningColor,
                                      ),
                                    ],
                                  );
                                },
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  actions: [
                    IconButton(
                      icon: const Icon(Icons.filter_list),
                      onPressed: _showFilterDialog,
                    ),
                    IconButton(
                      icon: const Icon(Icons.insights),
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Estadísticas próximamente'),
                          ),
                        );
                      },
                    ),
                    IconButton(
                      icon: const Icon(Icons.folder_delete_rounded),
                      onPressed: () => showDialog(
                        context: context,
                        builder: (dialogContext) {
                          return AlertDialog(
                            title: const Text(
                              '¡Se eliminaran TODOS los registros!',
                              textAlign: TextAlign.center,
                            ),
                            content: const Text(
                                '¿Estas seguro que deseas eliminar TODOS los registros?'),
                            actions: [
                              TextButton(
                                onPressed: () {
                                  Navigator.pop(dialogContext);
                                },
                                child: const Text('Cancelar'),
                              ),
                              ElevatedButton(
                                onPressed: () {
                                  context
                                      .read<VitalSignsBloc>()
                                      .add(DeleteAllVitalSignsState());
                                  context.pop();
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppTheme.errorColor,
                                ),
                                child: const Text('Eliminar'),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  ],
                ),
                SliverToBoxAdapter(
                  child: Container(
                    height: 50,
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      children: [
                        FilterChip(
                          label: const Text('Todos'),
                          selected: _selectedFilter == null,
                          onSelected: (selected) {
                            setState(() {
                              _selectedFilter = null;
                            });
                            _applyFilter();
                          },
                        ),
                        const SizedBox(width: 8),
                        ...VitalSignType.values.map((type) {
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: FilterChip(
                              label: Text(_getTypeName(type)),
                              selected: _selectedFilter == type,
                              avatar: Text(Utils.getTypeEmoji(type)),
                              onSelected: (selected) {
                                setState(() {
                                  _selectedFilter = selected ? type : null;
                                });
                                _applyFilter();
                              },
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.warning_amber,
                          size: 20,
                          color: AppTheme.warningColor,
                        ),
                        const SizedBox(width: 8),
                        const Text('Solo valores anormales'),
                        const Spacer(),
                        Switch(
                          value: _showOnlyAbnormal,
                          onChanged: (value) {
                            setState(() {
                              _showOnlyAbnormal = value;
                            });
                            _applyFilter();
                          },
                          activeColor: AppTheme.primaryColor,
                        ),
                      ],
                    ),
                  ),
                ),
                BlocBuilder<VitalSignsBloc, VitalSignsState>(
                  builder: (context, state) {
                    if (state.status == VitalSignsStatus.loading) {
                      return SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) => const VitalSignCardShimmer(),
                          childCount: 5,
                        ),
                      );
                    }

                    if (state.status == VitalSignsStatus.error) {
                      return SliverFillRemaining(
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.error_outline,
                                size: 64,
                                color: AppTheme.errorColor,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'Error al cargar los datos',
                                style:
                                    Theme.of(context).textTheme.headlineSmall,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                state.errorMessage ?? 'Error desconocido',
                                style: Theme.of(context).textTheme.bodyMedium,
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 24),
                              ElevatedButton(
                                onPressed: () {
                                  context
                                      .read<VitalSignsBloc>()
                                      .add(LoadVitalSigns());
                                },
                                child: const Text('Reintentar'),
                              ),
                            ],
                          ),
                        ),
                      );
                    }

                    final vitalSigns = state.filteredVitalSigns;

                    if (vitalSigns.isEmpty) {
                      return SliverFillRemaining(
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                _selectedFilter != null || _showOnlyAbnormal
                                    ? Icons.filter_alt_off
                                    : Icons.health_and_safety,
                                size: 80,
                                color: Colors.grey.shade400,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                _selectedFilter != null || _showOnlyAbnormal
                                    ? 'No hay registros con los filtros aplicados'
                                    : 'No hay signos vitales registrados',
                                style: Theme.of(context)
                                    .textTheme
                                    .headlineSmall
                                    ?.copyWith(
                                      color: AppTheme.textSecondary,
                                    ),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                _selectedFilter != null || _showOnlyAbnormal
                                    ? 'Intenta cambiar los filtros'
                                    : 'Comienza agregando tu primer registro',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(
                                      color: AppTheme.textTertiary,
                                    ),
                              ),
                              if (_selectedFilter == null &&
                                  !_showOnlyAbnormal) ...[
                                const SizedBox(height: 24),
                                ElevatedButton.icon(
                                  onPressed: () {
                                    context.navigateToAddVitalSign();
                                  },
                                  icon: const Icon(Icons.add),
                                  label: const Text('Agregar registro'),
                                ),
                              ],
                            ],
                          ),
                        ),
                      );
                    }

                    return SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final vitalSign = vitalSigns[index];
                          return VitalSignCard(
                            vitalSign: vitalSign,
                            onTap: () {
                              context.navigateToVitalSignDetail(vitalSign);
                            },
                            onDelete: () {
                              _showDeleteConfirmation(context, vitalSign);
                            },
                          );
                        },
                        childCount: vitalSigns.length,
                      ),
                    );
                  },
                ),
                const SliverPadding(padding: EdgeInsets.only(bottom: 80)),
              ],
            ),
            BlocBuilder<VitalSignsBloc, VitalSignsState>(
              builder: (context, state) {
                if (state.status == VitalSignsStatus.deleting) {
                  return const ModernLoadingIndicator(
                    text: 'Eliminando registro...',
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ],
        ),
      ),
      floatingActionButton: _buildSpeedDial(context),
    );
  }

  Widget _buildSpeedDial(BuildContext context) {
    return ElevatedButton.icon(
      onPressed: () {
        _showAddOptions(context);
      },
      icon: const Icon(
        Icons.add,
        color: Colors.white,
      ),
      label: const Text('Agregar'),
    );
  }

  void _showAddOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppTheme.radiusLarge),
        ),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(AppTheme.spacingMedium),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: AppTheme.spacingMedium),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Text(
                  'Selecciona el tipo de medición',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: AppTheme.spacingMedium),
                ...VitalSignType.values.map((type) {
                  return ListTile(
                    leading: CircleAvatar(
                      backgroundColor:
                          Utils.getTypeColor(type).withValues(alpha: 0.2),
                      child: Text(
                        Utils.getTypeEmoji(type),
                        style: const TextStyle(fontSize: 24),
                      ),
                    ),
                    title: Text(_getTypeName(type)),
                    subtitle: Text(_getTypeDescription(type)),
                    onTap: () {
                      Navigator.pop(context);
                      context.navigateToAddVitalSign(type);
                    },
                  );
                }),
                const SizedBox(height: AppTheme.spacingMedium),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showFilterDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Filtros'),
          content: StatefulBuilder(
            builder: (context, setDialogState) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Tipo de signo vital'),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      ChoiceChip(
                        label: const Text('Todos'),
                        selected: _selectedFilter == null,
                        onSelected: (selected) {
                          setDialogState(() {
                            _selectedFilter = null;
                          });
                        },
                      ),
                      ...VitalSignType.values.map((type) {
                        return ChoiceChip(
                          label: Text(_getTypeName(type)),
                          selected: _selectedFilter == type,
                          onSelected: (selected) {
                            setDialogState(() {
                              _selectedFilter = selected ? type : null;
                            });
                          },
                        );
                      }),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SwitchListTile(
                    title: const Text('Solo valores anormales'),
                    value: _showOnlyAbnormal,
                    onChanged: (value) {
                      setDialogState(() {
                        _showOnlyAbnormal = value;
                      });
                    },
                  ),
                ],
              );
            },
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                setState(() {});
                _applyFilter();
              },
              child: const Text('Aplicar'),
            ),
          ],
        );
      },
    );
  }

  void _applyFilter() {
    context.read<VitalSignsBloc>().add(
          FilterVitalSigns(
            type: _selectedFilter,
            onlyAbnormal: _showOnlyAbnormal,
          ),
        );
  }

  void _showDeleteConfirmation(BuildContext context, VitalSign vitalSign) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Confirmar eliminación'),
          content: Text(
            '¿Estás seguro de que deseas eliminar este registro de ${vitalSign.typeName}?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () {
                context
                    .read<VitalSignsBloc>()
                    .add(DeleteVitalSignState(vitalSign.id));
                Navigator.pop(dialogContext);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Registro eliminado'),
                    backgroundColor: AppTheme.errorColor,
                    duration: Duration(seconds: 1),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.errorColor,
              ),
              child: const Text('Eliminar'),
            ),
          ],
        );
      },
    );
  }

  String _getTypeName(VitalSignType type) {
    switch (type) {
      case VitalSignType.temperature:
        return 'Temperatura';
      case VitalSignType.heartRate:
        return 'F. Cardíaca';
      case VitalSignType.bloodPressure:
        return 'Presión';
      case VitalSignType.oxygenSaturation:
        return 'Oxígeno';
      case VitalSignType.glucose:
        return 'Glucosa';
      case VitalSignType.weight:
        return 'Peso';
    }
  }

  String _getTypeDescription(VitalSignType type) {
    switch (type) {
      case VitalSignType.temperature:
        return 'Temperatura corporal';
      case VitalSignType.heartRate:
        return 'Frecuencia cardíaca';
      case VitalSignType.bloodPressure:
        return 'Presión arterial';
      case VitalSignType.oxygenSaturation:
        return 'Saturación de oxígeno';
      case VitalSignType.glucose:
        return 'Nivel de glucosa';
      case VitalSignType.weight:
        return 'Peso corporal';
    }
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color? color;

  const _StatCard({
    required this.icon,
    required this.value,
    required this.label,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppTheme.spacingMedium,
        vertical: AppTheme.spacingSmall,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            color: color ?? Colors.white,
            size: 24,
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.9),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

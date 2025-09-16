import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:vital_signs_app/core/router/app_router.dart';
import 'package:vital_signs_app/core/utils/utils.dart';
import 'package:vital_signs_app/features/vital_signs/presentation/widgets/vital_sign_mini_card.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/vital_sign.dart';
import '../bloc/vital_signs_bloc.dart';
import '../bloc/vital_signs_event.dart';
import '../bloc/vital_signs_state.dart';

class VitalSignDetailPage extends StatelessWidget {
  final VitalSign vitalSign;

  const VitalSignDetailPage({
    super.key,
    required this.vitalSign,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: CustomScrollView(
        slivers: [
          // SliverAppBar con imagen de fondo
          SliverAppBar(
            expandedHeight: 220,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Utils.getTypeColor(vitalSign.type),
                      Utils.getTypeColor(vitalSign.type).withValues(alpha: 0.6),
                    ],
                  ),
                ),
                child: SafeArea(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        vitalSign.icon,
                        style: const TextStyle(fontSize: 64),
                      ),
                      Text(
                        vitalSign.typeName,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius:
                              BorderRadius.circular(AppTheme.radiusLarge),
                        ),
                        child: Text(
                          vitalSign.formattedValue,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.edit),
                onPressed: () {
                  _showEditDialog(context);
                },
              ),
              IconButton(
                icon: const Icon(Icons.delete),
                onPressed: () {
                  _showDeleteConfirmation(context);
                },
              ),
            ],
          ),

          // Contenido principal
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(AppTheme.spacingMedium),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Estado del valor
                  _buildStatusCard(context),

                  const SizedBox(height: AppTheme.spacingMedium),

                  // Información detallada
                  _buildInfoCard(context),

                  const SizedBox(height: AppTheme.spacingMedium),

                  // Notas
                  if (vitalSign.notes != null && vitalSign.notes!.isNotEmpty)
                    _buildNotesCard(context),

                  const SizedBox(height: AppTheme.spacingLarge),

                  // Historial reciente del mismo tipo
                  _buildRecentHistory(context),

                  const SizedBox(height: AppTheme.spacingLarge),

                  // Estadísticas
                  _buildStatistics(context),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusCard(BuildContext context) {
    final isNormal = vitalSign.isNormal;
    final statusColor =
        isNormal ? AppTheme.successColor : AppTheme.warningColor;
    final statusIcon = isNormal ? Icons.check_circle : Icons.warning;
    final statusText = isNormal ? 'Valor Normal' : 'Valor Anormal';

    return Card(
      child: Container(
        padding: const EdgeInsets.all(AppTheme.spacingMedium),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
          border: Border.all(
            color: statusColor..withValues(alpha: 0.3),
            width: 1.5,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: statusColor.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                statusIcon,
                color: statusColor,
                size: 32,
              ),
            ),
            const SizedBox(width: AppTheme.spacingMedium),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    statusText,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: statusColor,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Rango normal: ${vitalSign.normalRange}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppTheme.textSecondary,
                        ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spacingMedium),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Información del Registro',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: AppTheme.spacingMedium),
            _buildInfoRow(
              context,
              icon: Icons.calendar_today,
              label: 'Fecha',
              value: DateFormat('EEEE, dd MMMM yyyy', 'es_ES')
                  .format(vitalSign.dateTime),
            ),
            const Divider(),
            _buildInfoRow(
              context,
              icon: Icons.access_time,
              label: 'Hora',
              value: DateFormat('HH:mm').format(vitalSign.dateTime),
            ),
            const Divider(),
            _buildInfoRow(
              context,
              icon: Icons.straighten,
              label: 'Unidad',
              value: vitalSign.unit ?? '--',
            ),
            if (vitalSign.type == VitalSignType.bloodPressure) ...[
              const Divider(),
              _buildInfoRow(
                context,
                icon: Icons.arrow_upward,
                label: 'Sistólica',
                value:
                    '${vitalSign.systolic?.toStringAsFixed(0) ?? '--'} ${vitalSign.unit}',
              ),
              const Divider(),
              _buildInfoRow(
                context,
                icon: Icons.arrow_downward,
                label: 'Diastólica',
                value:
                    '${vitalSign.diastolic?.toStringAsFixed(0) ?? '--'} ${vitalSign.unit}',
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        spacing: AppTheme.spacingXLarge,
        children: [
          Flexible(
            flex: 4,
            child: Row(
              spacing: AppTheme.spacingSmall,
              children: [
                Icon(
                  icon,
                  size: 20,
                  color: AppTheme.textTertiary,
                ),
                Text(
                  label,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppTheme.textSecondary,
                      ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 8,
            child: Text(
              value,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotesCard(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spacingMedium),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.note_alt,
                  size: 20,
                  color: AppTheme.textSecondary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Notas',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
            const SizedBox(height: AppTheme.spacingSmall),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.backgroundColor,
                borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
              ),
              child: Text(
                vitalSign.notes!,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentHistory(BuildContext context) {
    return BlocBuilder<VitalSignsBloc, VitalSignsState>(
      builder: (context, state) {
        final recentSigns = state.vitalSigns
            .where((sign) =>
                sign.type == vitalSign.type && sign.id != vitalSign.id)
            .take(5)
            .toList();

        if (recentSigns.isEmpty) {
          return const SizedBox.shrink();
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Historial Reciente',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                TextButton(
                  onPressed: () {
                    // Filtrar por tipo y volver a la lista
                    context.read<VitalSignsBloc>().add(
                          FilterVitalSigns(type: vitalSign.type),
                        );
                    context.pop();
                  },
                  child: const Text('Ver todos'),
                ),
              ],
            ),
            const SizedBox(height: AppTheme.spacingSmall),
            SizedBox(
              height: 80,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: recentSigns.length,
                itemBuilder: (context, index) {
                  final sign = recentSigns[index];
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: VitalSignMiniCard(
                      vitalSign: sign,
                      onTap: () {
                        context.navigateAndReplaceVitalSignDetail(sign);
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildStatistics(BuildContext context) {
    return BlocBuilder<VitalSignsBloc, VitalSignsState>(
      builder: (context, state) {
        final signsOfType = state.vitalSigns
            .where((sign) => sign.type == vitalSign.type)
            .toList();

        if (signsOfType.length < 2) {
          return const SizedBox.shrink();
        }

        // Calcular estadísticas básicas
        final values = signsOfType
            .where((sign) => sign.value != null)
            .map((sign) => sign.value!)
            .toList();

        if (values.isEmpty) {
          return const SizedBox.shrink();
        }

        values.sort();
        final min = values.first;
        final max = values.last;
        final avg = values.reduce((a, b) => a + b) / values.length;
        final normalCount = signsOfType.where((s) => s.isNormal).length;
        final abnormalCount = signsOfType.where((s) => !s.isNormal).length;

        return Card(
          child: Padding(
            padding: const EdgeInsets.all(AppTheme.spacingMedium),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Estadísticas de ${vitalSign.typeName}',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: AppTheme.spacingMedium),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildStatItem(
                      context,
                      label: 'Mínimo',
                      value: '${min.toStringAsFixed(1)} ${vitalSign.unit}',
                      color: AppTheme.infoColor,
                    ),
                    _buildStatItem(
                      context,
                      label: 'Promedio',
                      value: '${avg.toStringAsFixed(1)} ${vitalSign.unit}',
                      color: AppTheme.primaryColor,
                    ),
                    _buildStatItem(
                      context,
                      label: 'Máximo',
                      value: '${max.toStringAsFixed(1)} ${vitalSign.unit}',
                      color: AppTheme.warningColor,
                    ),
                  ],
                ),
                const SizedBox(height: AppTheme.spacingMedium),
                const Divider(),
                const SizedBox(height: AppTheme.spacingMedium),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildCountItem(
                      context,
                      label: 'Normales',
                      count: normalCount,
                      total: signsOfType.length,
                      color: AppTheme.successColor,
                    ),
                    _buildCountItem(
                      context,
                      label: 'Anormales',
                      count: abnormalCount,
                      total: signsOfType.length,
                      color: AppTheme.warningColor,
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildStatItem(
    BuildContext context, {
    required String label,
    required String value,
    required Color color,
  }) {
    return Column(
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppTheme.textSecondary,
              ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: color,
                fontWeight: FontWeight.bold,
              ),
        ),
      ],
    );
  }

  Widget _buildCountItem(
    BuildContext context, {
    required String label,
    required int count,
    required int total,
    required Color color,
  }) {
    final percentage =
        total > 0 ? (count / total * 100).toStringAsFixed(0) : '0';

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 24,
        vertical: 12,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
      ),
      child: Column(
        children: [
          Text(
            '$count',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w600,
                ),
          ),
          Text(
            '$percentage%',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: color.withValues(alpha: 0.8),
                ),
          ),
        ],
      ),
    );
  }

  void _showEditDialog(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Función de edición próximamente'),
        backgroundColor: AppTheme.infoColor,
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context) {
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
                context.pop();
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
}

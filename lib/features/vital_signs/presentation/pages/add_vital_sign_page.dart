import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import 'package:vital_signs_app/core/theme/app_theme.dart';
import 'package:vital_signs_app/core/utils/utils.dart';
import 'package:vital_signs_app/core/widgets/error_widget.dart';
import 'package:vital_signs_app/core/widgets/saving_loader.dart';
import 'package:vital_signs_app/features/vital_signs/domain/entities/vital_sign.dart';
import 'package:vital_signs_app/features/vital_signs/presentation/bloc/vital_signs_bloc.dart';
import 'package:vital_signs_app/features/vital_signs/presentation/bloc/vital_signs_event.dart';
import 'package:vital_signs_app/features/vital_signs/presentation/bloc/vital_signs_state.dart';

class AddVitalSignPage extends StatefulWidget {
  final VitalSignType? preselectedType;

  const AddVitalSignPage({
    super.key,
    this.preselectedType,
  });

  @override
  State<AddVitalSignPage> createState() => _AddVitalSignPageState();
}

class _AddVitalSignPageState extends State<AddVitalSignPage> {
  final _formKey = GlobalKey<FormState>();
  final _uuid = const Uuid();

  // Controllers
  final _valueController = TextEditingController();
  final _systolicController = TextEditingController();
  final _diastolicController = TextEditingController();
  final _notesController = TextEditingController();

  // Variables del formulario
  late VitalSignType _selectedType;
  DateTime _selectedDateTime = DateTime.now();
  String _unit = '';

  @override
  void initState() {
    super.initState();
    _selectedType = widget.preselectedType ?? VitalSignType.temperature;
    _unit = Utils.getUnit(_selectedType);
  }

  @override
  void dispose() {
    _valueController.dispose();
    _systolicController.dispose();
    _diastolicController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<VitalSignsBloc, VitalSignsState>(
      listener: (context, state) {
        if (state.status == VitalSignsStatus.saved) {
          ErrorSnackBar.showSuccess(
            context,
            'Signo vital guardado exitosamente',
          );
          context.pop();
        } else if (state.status == VitalSignsStatus.error) {
          ErrorSnackBar.show(
            context,
            state.errorMessage ?? 'Error al guardar',
          );
        }
      },
      child: Stack(
        children: [
          Scaffold(
            backgroundColor: AppTheme.backgroundColor,
            appBar: AppBar(
              title: const Text('Agregar Signo Vital'),
              backgroundColor: AppTheme.backgroundColor,
              elevation: 0,
            ),
            body: SafeArea(
              child: Form(
                key: _formKey,
                child: CustomScrollView(
                  slivers: [
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.all(AppTheme.spacingMedium),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Selector de tipo
                            Text(
                              'Tipo de medición',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                            const SizedBox(height: AppTheme.spacingSmall),
                            _buildTypeSelector(),

                            const SizedBox(height: AppTheme.spacingLarge),

                            // Campos de entrada según el tipo
                            _buildInputFields(),

                            const SizedBox(height: AppTheme.spacingLarge),

                            // Selector de fecha y hora
                            Text(
                              'Fecha y hora',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                            const SizedBox(height: AppTheme.spacingSmall),
                            _buildDateTimeSelector(),

                            const SizedBox(height: AppTheme.spacingLarge),

                            // Campo de notas
                            Text(
                              'Notas (opcional)',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                            const SizedBox(height: AppTheme.spacingSmall),
                            TextFormField(
                              controller: _notesController,
                              decoration: const InputDecoration(
                                hintText: 'Agregar observaciones...',
                                prefixIcon: Icon(Icons.note_alt_outlined),
                              ),
                              maxLines: 3,
                              maxLength: 200,
                            ),

                            const SizedBox(height: AppTheme.spacingLarge),

                            // Información de rangos normales
                            _buildNormalRangeInfo(),

                            const SizedBox(height: AppTheme.spacingXLarge),

                            // Botones de acción
                            Row(
                              children: [
                                Expanded(
                                  flex: 2,
                                  child: OutlinedButton(
                                    onPressed: () => context.pop(),
                                    child: const Text('Cancelar'),
                                  ),
                                ),
                                const SizedBox(width: AppTheme.spacingMedium),
                                Expanded(
                                  flex: 2,
                                  child: ElevatedButton.icon(
                                    onPressed: _saveVitalSign,
                                    icon: const Icon(
                                      Icons.save,
                                      color: AppTheme.whiteColor,
                                    ),
                                    label: const Text('Guardar'),
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: AppTheme.spacingLarge),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          BlocBuilder<VitalSignsBloc, VitalSignsState>(
            builder: (context, state) {
              if (state.status == VitalSignsStatus.saving) {
                return const ModernLoadingIndicator(
                  text: 'Guardando registro...',
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ],
      ),
    );
  }

  Widget _buildTypeSelector() {
    return SizedBox(
      height: 120,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: VitalSignType.values.length,
        itemBuilder: (context, index) {
          final type = VitalSignType.values[index];
          final isSelected = _selectedType == type;

          return GestureDetector(
            onTap: () {
              setState(() {
                _selectedType = type;
                _unit = Utils.getUnit(type);
                _valueController.clear();
                _systolicController.clear();
                _diastolicController.clear();
              });
            },
            child: Container(
              width: 100,
              margin: const EdgeInsets.only(right: AppTheme.spacingSmall),
              decoration: BoxDecoration(
                color: isSelected
                    ? Utils.getTypeColor(type).withValues(alpha: 0.1)
                    : Colors.white,
                borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
                border: Border.all(
                  color: isSelected
                      ? Utils.getTypeColor(type)
                      : Colors.grey.shade300,
                  width: isSelected ? 2 : 1,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    Utils.getTypeEmoji(type),
                    style: const TextStyle(fontSize: 32),
                  ),
                  const SizedBox(height: AppTheme.spacingSmall),
                  Text(
                    Utils.getValueLabel(type),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight:
                          isSelected ? FontWeight.w600 : FontWeight.w400,
                      color: isSelected
                          ? Utils.getTypeColor(type)
                          : AppTheme.textSecondary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildInputFields() {
    if (_selectedType == VitalSignType.bloodPressure) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Presión arterial',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: AppTheme.spacingSmall),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: _systolicController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(3),
                  ],
                  decoration: InputDecoration(
                    labelText: 'Sistólica',
                    hintText: '120',
                    suffixText: _unit,
                    prefixIcon: const Icon(Icons.arrow_upward),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Requerido';
                    }
                    final num = int.tryParse(value);
                    if (num == null || num < 50 || num > 250) {
                      return 'Valor inválido';
                    }
                    return null;
                  },
                ),
              ),
              const SizedBox(width: AppTheme.spacingMedium),
              Expanded(
                child: TextFormField(
                  controller: _diastolicController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(3),
                  ],
                  decoration: InputDecoration(
                    labelText: 'Diastólica',
                    hintText: '80',
                    suffixText: _unit,
                    prefixIcon: const Icon(Icons.arrow_downward),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Requerido';
                    }
                    final num = int.tryParse(value);
                    if (num == null || num < 30 || num > 150) {
                      return 'Valor inválido';
                    }
                    return null;
                  },
                ),
              ),
            ],
          ),
        ],
      );
    } else {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Valor',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: AppTheme.spacingSmall),
          TextFormField(
            controller: _valueController,
            keyboardType: Utils.getKeyboardType(_selectedType),
            inputFormatters: Utils.getInputFormatters(_selectedType),
            decoration: InputDecoration(
              labelText: Utils.getValueLabel(_selectedType),
              hintText: Utils.getValueHint(_selectedType),
              suffixText: _unit,
              prefixIcon: Icon(Utils.getValueIcon(_selectedType)),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Este campo es requerido';
              }
              final num = double.tryParse(value);
              if (num == null) {
                return 'Ingrese un valor válido';
              }
              if (!Utils.isValueInValidRange(num, _selectedType)) {
                return 'Valor fuera del rango válido';
              }
              return null;
            },
          ),
        ],
      );
    }
  }

  Widget _buildDateTimeSelector() {
    return InkWell(
      onTap: _selectDateTime,
      child: Container(
        padding: const EdgeInsets.all(AppTheme.spacingMedium),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Row(
          children: [
            const Icon(Icons.calendar_today, color: AppTheme.primaryColor),
            const SizedBox(width: AppTheme.spacingMedium),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    DateFormat('EEEE, dd MMMM yyyy', 'es_ES')
                        .format(_selectedDateTime),
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    DateFormat('HH:mm').format(_selectedDateTime),
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppTheme.textSecondary,
                        ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.edit, color: AppTheme.textTertiary, size: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildNormalRangeInfo() {
    final VitalSign tempSign = VitalSign(
      id: '',
      type: _selectedType,
      value: 0,
      unit: _unit,
      dateTime: DateTime.now(),
      isNormal: true,
    );

    return Container(
      padding: const EdgeInsets.all(AppTheme.spacingMedium),
      decoration: BoxDecoration(
        color: AppTheme.infoColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
        border: Border.all(
          color: AppTheme.infoColor.withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.info_outline,
            color: AppTheme.infoColor,
            size: 20,
          ),
          const SizedBox(width: AppTheme.spacingSmall),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Rango normal',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.infoColor,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  tempSign.normalRange,
                  style: TextStyle(
                    fontSize: 14,
                    color: AppTheme.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _selectDateTime() async {
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: _selectedDateTime,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppTheme.primaryColor,
              onPrimary: Colors.white,
              onSurface: AppTheme.textPrimary,
            ),
          ),
          child: child!,
        );
      },
    );

    if (pickedDate != null) {
      final TimeOfDay? pickedTime = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(_selectedDateTime),
        builder: (context, child) {
          return Theme(
            data: Theme.of(context).copyWith(
              colorScheme: const ColorScheme.light(
                primary: AppTheme.primaryColor,
                onPrimary: Colors.white,
                onSurface: AppTheme.textPrimary,
              ),
            ),
            child: child!,
          );
        },
      );

      if (pickedTime != null) {
        setState(() {
          _selectedDateTime = DateTime(
            pickedDate.year,
            pickedDate.month,
            pickedDate.day,
            pickedTime.hour,
            pickedTime.minute,
          );
        });
      }
    }
  }

  void _saveVitalSign() {
    if (_formKey.currentState!.validate()) {
      double? value;
      double? systolic;
      double? diastolic;

      if (_selectedType == VitalSignType.bloodPressure) {
        systolic = double.tryParse(_systolicController.text);
        diastolic = double.tryParse(_diastolicController.text);
      } else {
        value = double.tryParse(_valueController.text);
      }

      final vitalSign = VitalSign(
        id: _uuid.v4(),
        type: _selectedType,
        value: value,
        systolic: systolic,
        diastolic: diastolic,
        unit: _unit,
        dateTime: _selectedDateTime,
        notes: _notesController.text.isEmpty ? null : _notesController.text,
        isNormal: true, // Se calculará en el bloc
      );

      context.read<VitalSignsBloc>().add(AddVitalSign(vitalSign));
    }
  }
}

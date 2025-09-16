// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:vital_signs_app/core/utils/utils.dart';
// import '../../../../core/theme/app_theme.dart';
// import '../../../../core/utils/validators.dart';
// import '../../domain/entities/vital_sign.dart';

// class VitalSignForm extends StatefulWidget {
//   final VitalSignType type;
//   final Function(Map<String, dynamic>) onSubmit;
//   final VitalSign? initialValue;
//   final bool isEditing;

//   const VitalSignForm({
//     super.key,
//     required this.type,
//     required this.onSubmit,
//     this.initialValue,
//     this.isEditing = false,
//   });

//   @override
//   State<VitalSignForm> createState() => _VitalSignFormState();
// }

// class _VitalSignFormState extends State<VitalSignForm> {
//   final _formKey = GlobalKey<FormState>();
//   late TextEditingController _valueController;
//   late TextEditingController _systolicController;
//   late TextEditingController _diastolicController;
//   late TextEditingController _notesController;
//   late DateTime _selectedDateTime;

//   @override
//   void initState() {
//     super.initState();
//     _initializeControllers();
//   }

//   void _initializeControllers() {
//     if (widget.initialValue != null) {
//       _valueController = TextEditingController(
//         text: widget.initialValue!.value?.toString() ?? '',
//       );
//       _systolicController = TextEditingController(
//         text: widget.initialValue!.systolic?.toString() ?? '',
//       );
//       _diastolicController = TextEditingController(
//         text: widget.initialValue!.diastolic?.toString() ?? '',
//       );
//       _notesController = TextEditingController(
//         text: widget.initialValue!.notes ?? '',
//       );
//       _selectedDateTime = widget.initialValue!.dateTime;
//     } else {
//       _valueController = TextEditingController();
//       _systolicController = TextEditingController();
//       _diastolicController = TextEditingController();
//       _notesController = TextEditingController();
//       _selectedDateTime = DateTime.now();
//     }
//   }

//   @override
//   void dispose() {
//     _valueController.dispose();
//     _systolicController.dispose();
//     _diastolicController.dispose();
//     _notesController.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Form(
//       key: _formKey,
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.stretch,
//         children: [
//           _buildValueInput(),
//           const SizedBox(height: AppTheme.spacingMedium),
//           _buildDateTimeSelector(),
//           const SizedBox(height: AppTheme.spacingMedium),
//           _buildNotesInput(),
//           const SizedBox(height: AppTheme.spacingLarge),
//           _buildSubmitButton(),
//         ],
//       ),
//     );
//   }

//   Widget _buildValueInput() {
//     if (widget.type == VitalSignType.bloodPressure) {
//       return _buildBloodPressureInput();
//     }

//     return TextFormField(
//       controller: _valueController,
//       keyboardType: Utils.getKeyboardType(widget.type),
//       inputFormatters: Utils.getInputFormatters(widget.type),
//       decoration: InputDecoration(
//         labelText: Utils.getValueLabel(widget.type),
//         hintText: Utils.getValueHint(widget.type),
//         suffixText: Utils.getUnit(widget.type),
//         prefixIcon: Icon(Utils.getValueIcon(widget.type)),
//       ),
//       validator: (value) => Validators.validateByType(widget.type, value),
//     );
//   }

//   Widget _buildBloodPressureInput() {
//     return Row(
//       children: [
//         Expanded(
//           child: TextFormField(
//             controller: _systolicController,
//             keyboardType: TextInputType.number,
//             inputFormatters: [
//               FilteringTextInputFormatter.digitsOnly,
//               LengthLimitingTextInputFormatter(3),
//             ],
//             decoration: InputDecoration(
//               labelText: 'Sistólica',
//               hintText: '120',
//               suffixText: 'mmHg',
//               prefixIcon: const Icon(Icons.arrow_upward),
//             ),
//             validator: (value) {
//               if (value == null || value.isEmpty) {
//                 return 'Requerido';
//               }
//               final num = int.tryParse(value);
//               if (num == null || num < 50 || num > 250) {
//                 return 'Valor inválido';
//               }
//               return null;
//             },
//           ),
//         ),
//         const SizedBox(width: AppTheme.spacingMedium),
//         Expanded(
//           child: TextFormField(
//             controller: _diastolicController,
//             keyboardType: TextInputType.number,
//             inputFormatters: [
//               FilteringTextInputFormatter.digitsOnly,
//               LengthLimitingTextInputFormatter(3),
//             ],
//             decoration: InputDecoration(
//               labelText: 'Diastólica',
//               hintText: '80',
//               suffixText: 'mmHg',
//               prefixIcon: const Icon(Icons.arrow_downward),
//             ),
//             validator: (value) {
//               if (value == null || value.isEmpty) {
//                 return 'Requerido';
//               }
//               final num = int.tryParse(value);
//               if (num == null || num < 30 || num > 150) {
//                 return 'Valor inválido';
//               }

//               // Validar que sea menor que sistólica
//               final sys = int.tryParse(_systolicController.text);
//               if (sys != null && num >= sys) {
//                 return 'Debe ser menor que sistólica';
//               }

//               return null;
//             },
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildDateTimeSelector() {
//     return InkWell(
//       onTap: _selectDateTime,
//       child: InputDecorator(
//         decoration: const InputDecoration(
//           labelText: 'Fecha y hora',
//           prefixIcon: Icon(Icons.calendar_today),
//         ),
//         child: Row(
//           mainAxisAlignment: MainAxisAlignment.spaceBetween,
//           children: [
//             Text(
//               Utils.formatDateTime2(_selectedDateTime),
//               style: Theme.of(context).textTheme.bodyLarge,
//             ),
//             const Icon(Icons.edit, size: 18),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildNotesInput() {
//     return TextFormField(
//       controller: _notesController,
//       decoration: const InputDecoration(
//         labelText: 'Notas (opcional)',
//         hintText: 'Agregar observaciones...',
//         prefixIcon: Icon(Icons.note_alt_outlined),
//         alignLabelWithHint: true,
//       ),
//       maxLines: 3,
//       maxLength: 200,
//       validator: Validators.validateNotes,
//     );
//   }

//   Widget _buildSubmitButton() {
//     return ElevatedButton.icon(
//       onPressed: _handleSubmit,
//       icon: Icon(widget.isEditing ? Icons.save : Icons.add),
//       label: Text(widget.isEditing ? 'Guardar cambios' : 'Agregar registro'),
//       style: ElevatedButton.styleFrom(
//         padding: const EdgeInsets.symmetric(vertical: AppTheme.spacingMedium),
//       ),
//     );
//   }

//   Future<void> _selectDateTime() async {
//     final DateTime? pickedDate = await showDatePicker(
//       context: context,
//       initialDate: _selectedDateTime,
//       firstDate: DateTime(2020),
//       lastDate: DateTime.now(),
//       builder: (context, child) {
//         return Theme(
//           data: Theme.of(context).copyWith(
//             colorScheme: const ColorScheme.light(
//               primary: AppTheme.primaryColor,
//             ),
//           ),
//           child: child!,
//         );
//       },
//     );

//     if (pickedDate != null) {
//       final TimeOfDay? pickedTime = await showTimePicker(
//         context: context,
//         initialTime: TimeOfDay.fromDateTime(_selectedDateTime),
//         builder: (context, child) {
//           return Theme(
//             data: Theme.of(context).copyWith(
//               colorScheme: const ColorScheme.light(
//                 primary: AppTheme.primaryColor,
//               ),
//             ),
//             child: child!,
//           );
//         },
//       );

//       if (pickedTime != null) {
//         setState(() {
//           _selectedDateTime = DateTime(
//             pickedDate.year,
//             pickedDate.month,
//             pickedDate.day,
//             pickedTime.hour,
//             pickedTime.minute,
//           );
//         });
//       }
//     }
//   }

//   void _handleSubmit() {
//     if (_formKey.currentState!.validate()) {
//       final Map<String, dynamic> data = {
//         'type': widget.type,
//         'dateTime': _selectedDateTime,
//         'notes': _notesController.text.isEmpty ? null : _notesController.text,
//         'unit': Utils.getUnit(widget.type),
//       };

//       if (widget.type == VitalSignType.bloodPressure) {
//         data['systolic'] = double.tryParse(_systolicController.text);
//         data['diastolic'] = double.tryParse(_diastolicController.text);
//       } else {
//         data['value'] = double.tryParse(_valueController.text);
//       }

//       widget.onSubmit(data);
//     }
//   }
// }

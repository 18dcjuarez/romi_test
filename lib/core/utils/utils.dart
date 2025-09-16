import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:vital_signs_app/core/theme/app_theme.dart';
import 'package:vital_signs_app/features/vital_signs/domain/entities/vital_sign.dart';

class Utils {
  static Color getTypeColor(VitalSignType type) {
    switch (type) {
      case VitalSignType.temperature:
        return AppTheme.temperatureColor;
      case VitalSignType.heartRate:
        return AppTheme.heartRateColor;
      case VitalSignType.bloodPressure:
        return AppTheme.bloodPressureColor;
      case VitalSignType.oxygenSaturation:
        return AppTheme.oxygenColor;
      case VitalSignType.glucose:
        return AppTheme.glucoseColor;
      case VitalSignType.weight:
        return AppTheme.weightColor;
    }
  }

  static Color getValueColor(bool isNormal) {
    if (isNormal) {
      return AppTheme.successColor;
    } else {
      return AppTheme.warningColor;
    }
  }

  static String formatDateTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inDays == 0) {
      if (difference.inHours == 0) {
        if (difference.inMinutes == 0) {
          return 'Hace un momento';
        }
        return 'Hace ${difference.inMinutes} min';
      }
      return 'Hoy, ${DateFormat('HH:mm').format(dateTime)}';
    } else if (difference.inDays == 1) {
      return 'Ayer, ${DateFormat('HH:mm').format(dateTime)}';
    } else if (difference.inDays < 7) {
      return '${DateFormat('EEEE', 'es_ES').format(dateTime)}, ${DateFormat('HH:mm').format(dateTime)}';
    } else {
      return DateFormat('dd/MM/yyyy HH:mm').format(dateTime);
    }
  }

  static String formatDateTime2(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inDays == 0) {
      return 'Hoy, ${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
    } else if (difference.inDays == 1) {
      return 'Ayer, ${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
    } else {
      return '${dateTime.day}/${dateTime.month}/${dateTime.year} ${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
    }
  }

  static String getUnit(VitalSignType type) {
    switch (type) {
      case VitalSignType.temperature:
        return '°C';
      case VitalSignType.heartRate:
        return 'bpm';
      case VitalSignType.bloodPressure:
        return 'mmHg';
      case VitalSignType.oxygenSaturation:
        return '%';
      case VitalSignType.glucose:
        return 'mg/dL';
      case VitalSignType.weight:
        return 'kg';
    }
  }

  static IconData getValueIcon(VitalSignType type) {
    switch (type) {
      case VitalSignType.temperature:
        return Icons.thermostat;
      case VitalSignType.heartRate:
        return Icons.favorite;
      case VitalSignType.oxygenSaturation:
        return Icons.air;
      case VitalSignType.glucose:
        return Icons.water_drop;
      case VitalSignType.weight:
        return Icons.monitor_weight;
      default:
        return Icons.show_chart;
    }
  }

  static String getTypeEmoji(VitalSignType type) {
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

  static String getValueHint(VitalSignType type) {
    switch (type) {
      case VitalSignType.temperature:
        return '36.5';
      case VitalSignType.heartRate:
        return '70';
      case VitalSignType.oxygenSaturation:
        return '98';
      case VitalSignType.glucose:
        return '90';
      case VitalSignType.weight:
        return '70.5';
      default:
        return '';
    }
  }

  static String getValueLabel(VitalSignType type) {
    switch (type) {
      case VitalSignType.temperature:
        return 'Temperatura';
      case VitalSignType.heartRate:
        return 'Pulsaciones por minuto';
      case VitalSignType.bloodPressure:
        return 'Presión arterial';
      case VitalSignType.oxygenSaturation:
        return 'Saturación de oxígeno';
      case VitalSignType.glucose:
        return 'Nivel de glucosa';
      case VitalSignType.weight:
        return 'Peso';
    }
  }

  static List<TextInputFormatter> getInputFormatters(VitalSignType type) {
    switch (type) {
      case VitalSignType.temperature:
      case VitalSignType.weight:
        return [
          FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,1}')),
          LengthLimitingTextInputFormatter(5),
        ];
      case VitalSignType.heartRate:
      case VitalSignType.oxygenSaturation:
      case VitalSignType.glucose:
        return [
          FilteringTextInputFormatter.digitsOnly,
          LengthLimitingTextInputFormatter(3),
        ];
      default:
        return [];
    }
  }

  static TextInputType getKeyboardType(VitalSignType type) {
    if (type == VitalSignType.temperature || type == VitalSignType.weight) {
      return const TextInputType.numberWithOptions(decimal: true);
    }
    return TextInputType.number;
  }

  static bool isValueInValidRange(double value, VitalSignType type) {
    switch (type) {
      case VitalSignType.temperature:
        return value >= 30 && value <= 45;
      case VitalSignType.heartRate:
        return value >= 30 && value <= 250;
      case VitalSignType.oxygenSaturation:
        return value >= 50 && value <= 100;
      case VitalSignType.glucose:
        return value >= 20 && value <= 600;
      case VitalSignType.weight:
        return value >= 1 && value <= 500;
      default:
        return true;
    }
  }
}

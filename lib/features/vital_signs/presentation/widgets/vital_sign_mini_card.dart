import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:vital_signs_app/core/theme/app_theme.dart';
import 'package:vital_signs_app/features/vital_signs/domain/entities/vital_sign.dart';

class VitalSignMiniCard extends StatelessWidget {
  final VitalSign vitalSign;
  final VoidCallback? onTap;

  const VitalSignMiniCard({
    super.key,
    required this.vitalSign,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
      child: Container(
        padding: const EdgeInsets.all(AppTheme.spacingSmall),
        decoration: BoxDecoration(
          color: AppTheme.surfaceColor,
          borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
          border: Border.all(
            color: Colors.grey.shade200,
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              vitalSign.icon,
              style: const TextStyle(fontSize: 20),
            ),
            const SizedBox(width: AppTheme.spacingSmall),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  vitalSign.formattedValue,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: vitalSign.isNormal
                        ? AppTheme.textPrimary
                        : AppTheme.warningColor,
                  ),
                ),
                Text(
                  DateFormat('dd/MM HH:mm').format(vitalSign.dateTime),
                  style: TextStyle(
                    fontSize: 10,
                    color: AppTheme.textTertiary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:vital_signs_app/core/theme/app_theme.dart';
import 'package:vital_signs_app/core/utils/utils.dart';
import 'package:vital_signs_app/features/vital_signs/domain/entities/vital_sign.dart';

class VitalSignCard extends StatelessWidget {
  final VitalSign vitalSign;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;
  final bool showActions;

  const VitalSignCard({
    super.key,
    required this.vitalSign,
    this.onTap,
    this.onDelete,
    this.showActions = true,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(
        horizontal: AppTheme.spacingMedium,
        vertical: AppTheme.spacingSmall,
      ),
      elevation: 5,
      shadowColor: AppTheme.blackColor.withValues(alpha: 0.5),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
        child: Container(
          padding: const EdgeInsets.all(AppTheme.spacingMedium),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
            border: Border.all(
              color: vitalSign.isNormal
                  ? Colors.transparent
                  : AppTheme.warningColor.withValues(alpha: 0.6),
              width: 2.5,
            ),
          ),
          child: Row(
            spacing: AppTheme.spacingMedium,
            children: [
              Column(
                spacing: AppTheme.spacingSmall,
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: Utils.getTypeColor(vitalSign.type)
                          .withValues(alpha: 0.1),
                      borderRadius:
                          BorderRadius.circular(AppTheme.radiusMedium),
                    ),
                    child: Center(
                      child: Text(
                        vitalSign.icon,
                        style: const TextStyle(fontSize: 28),
                      ),
                    ),
                  ),
                  if (!vitalSign.isNormal)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.warningColor.withValues(alpha: 0.1),
                        borderRadius:
                            BorderRadius.circular(AppTheme.radiusSmall),
                      ),
                      child: const Text(
                        'Anormal',
                        style: TextStyle(
                          color: AppTheme.warningColor,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                ],
              ),
              Expanded(
                child: Column(
                  spacing: AppTheme.spacingXSmall,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      vitalSign.typeName,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    Row(
                      spacing: AppTheme.spacingXSmall,
                      children: [
                        Icon(
                          Icons.access_time,
                          size: 14,
                          color: AppTheme.textTertiary,
                        ),
                        Text(
                          Utils.formatDateTime(vitalSign.dateTime),
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: AppTheme.textTertiary,
                                  ),
                        ),
                      ],
                    ),
                    if (vitalSign.notes != null &&
                        vitalSign.notes!.isNotEmpty) ...[
                      Row(
                        spacing: AppTheme.spacingXSmall,
                        children: [
                          Icon(
                            Icons.note,
                            size: 14,
                            color: AppTheme.textTertiary,
                          ),
                          Expanded(
                            child: Text(
                              vitalSign.notes!,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                    color: AppTheme.textSecondary,
                                  ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: Utils.getValueColor(vitalSign.isNormal)
                          .withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
                    ),
                    child: Text(
                      vitalSign.formattedValue,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Utils.getValueColor(vitalSign.isNormal),
                      ),
                    ),
                  ),
                  if (showActions) ...[
                    const SizedBox(height: 4),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (onDelete != null)
                          IconButton(
                            icon: const Icon(Icons.delete_outline),
                            iconSize: 20,
                            color: AppTheme.textTertiary,
                            onPressed: onDelete,
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(
                              minWidth: 32,
                              minHeight: 32,
                            ),
                          ),
                        Icon(
                          Icons.chevron_right,
                          size: 20,
                          color: AppTheme.textTertiary,
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

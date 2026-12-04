import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

class AdminPanelHeader extends StatelessWidget {
  const AdminPanelHeader(
      {super.key,
      required this.open,
      required this.onTap,
      required this.isDark,
      required this.subtitle});
  final bool open, isDark;
  final VoidCallback onTap;
  final String subtitle;

  @override
  Widget build(BuildContext context) => Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(children: [
              Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                      color: AppColors.green500.withValues(alpha: .13),
                      borderRadius: BorderRadius.circular(12)),
                  child: const Icon(Icons.admin_panel_settings_outlined,
                      size: 21, color: AppColors.green500)),
              const SizedBox(width: 11),
              Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    Text('Painel administrativo',
                        style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: isDark
                                ? AppColors.slate100
                                : AppColors.slate900)),
                    const SizedBox(height: 2),
                    Text(subtitle,
                        style: TextStyle(
                            fontSize: 11,
                            color: isDark
                                ? AppColors.slate400
                                : AppColors.slate500)),
                  ])),
              Icon(
                  open
                      ? Icons.keyboard_arrow_up_rounded
                      : Icons.keyboard_arrow_down_rounded,
                  color: isDark ? AppColors.slate400 : AppColors.slate500),
            ]),
          ),
        ),
      );
}

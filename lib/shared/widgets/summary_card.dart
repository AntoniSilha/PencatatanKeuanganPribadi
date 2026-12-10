import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

class SummaryCard extends StatelessWidget {
  const SummaryCard({
    super.key,
    required this.title,
    required this.amount,
    required this.icon,
    required this.accentColor,
    required this.backgroundColor,
    this.isPrimary = false,
  });

  final String title;
  final String amount;
  final IconData icon;
  final Color accentColor;
  final Color backgroundColor;
  final bool isPrimary;

  @override
  Widget build(BuildContext context) {
    final titleColor = isPrimary ? Colors.white70 : AppColors.textSecondary;
    final amountColor = isPrimary ? Colors.white : AppColors.textPrimary;
    final iconBackground = isPrimary
        ? Colors.white.withValues(alpha: 0.16)
        : accentColor.withValues(alpha: 0.12);
    final iconColor = isPrimary ? Colors.white : accentColor;

    return Container(
      padding: EdgeInsets.all(isPrimary ? 20 : 16),
      decoration: BoxDecoration(
        color: isPrimary ? null : backgroundColor,
        gradient: isPrimary
            ? const LinearGradient(
                colors: <Color>[AppColors.balance, AppColors.balanceDark],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              )
            : null,
        borderRadius: BorderRadius.circular(20),
        border: isPrimary ? null : Border.all(color: AppColors.border),
        boxShadow: isPrimary
            ? <BoxShadow>[
                BoxShadow(
                  color: AppColors.balance.withValues(alpha: 0.22),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ]
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: iconBackground,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: iconColor, size: 19),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: titleColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: isPrimary ? 18 : 14),
          SizedBox(
            width: double.infinity,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                amount,
                style: TextStyle(
                  color: amountColor,
                  fontSize: isPrimary ? 30 : 19,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.4,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class PasswordStrengthIndicator extends StatelessWidget {
  final String password;

  const PasswordStrengthIndicator({
    super.key,
    required this.password,
  });

  @override
  Widget build(BuildContext context) {
    final strength = _calculatePasswordStrength(password);
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: 1.h),
        Row(
          children: [
            Expanded(
              child: Container(
                height: 0.5.h,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(2),
                  color: colorScheme.outline.withValues(alpha: 0.2),
                ),
                child: FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: strength.progress,
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(2),
                      color: strength.color,
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(width: 3.w),
            Text(
              strength.label,
              style: GoogleFonts.inter(
                fontSize: 10.sp,
                fontWeight: FontWeight.w500,
                color: strength.color,
              ),
            ),
          ],
        ),
        SizedBox(height: 1.h),
        _buildRequirements(context),
      ],
    );
  }

  Widget _buildRequirements(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final requirements = [
      _RequirementItem(
        text: 'Mínimo 8 caracteres',
        isMet: password.length >= 8,
      ),
      _RequirementItem(
        text: 'Una letra mayúscula',
        isMet: password.contains(RegExp(r'[A-Z]')),
      ),
      _RequirementItem(
        text: 'Un número',
        isMet: password.contains(RegExp(r'[0-9]')),
      ),
    ];

    return Column(
      children: requirements.map((requirement) {
        return Padding(
          padding: EdgeInsets.only(bottom: 0.5.h),
          child: Row(
            children: [
              CustomIconWidget(
                iconName: requirement.isMet
                    ? 'check_circle'
                    : 'radio_button_unchecked',
                color: requirement.isMet
                    ? AppTheme.lightTheme.colorScheme.tertiary
                    : colorScheme.outline,
                size: 12,
              ),
              SizedBox(width: 2.w),
              Text(
                requirement.text,
                style: GoogleFonts.inter(
                  fontSize: 10.sp,
                  fontWeight: FontWeight.w400,
                  color: requirement.isMet
                      ? colorScheme.onSurface
                      : colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  _PasswordStrength _calculatePasswordStrength(String password) {
    if (password.isEmpty) {
      return _PasswordStrength(
        progress: 0.0,
        label: '',
        color: Colors.transparent,
      );
    }

    int score = 0;
    if (password.length >= 8) score++;
    if (password.contains(RegExp(r'[A-Z]'))) score++;
    if (password.contains(RegExp(r'[0-9]'))) score++;
    if (password.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'))) score++;

    switch (score) {
      case 0:
      case 1:
        return _PasswordStrength(
          progress: 0.25,
          label: 'Débil',
          color: AppTheme.lightTheme.colorScheme.error,
        );
      case 2:
        return _PasswordStrength(
          progress: 0.5,
          label: 'Regular',
          color: AppTheme.lightTheme.colorScheme.error.withValues(alpha: 0.7),
        );
      case 3:
        return _PasswordStrength(
          progress: 0.75,
          label: 'Buena',
          color: Colors.orange,
        );
      case 4:
        return _PasswordStrength(
          progress: 1.0,
          label: 'Fuerte',
          color: AppTheme.lightTheme.colorScheme.tertiary,
        );
      default:
        return _PasswordStrength(
          progress: 0.0,
          label: '',
          color: Colors.transparent,
        );
    }
  }
}

class _PasswordStrength {
  final double progress;
  final String label;
  final Color color;

  _PasswordStrength({
    required this.progress,
    required this.label,
    required this.color,
  });
}

class _RequirementItem {
  final String text;
  final bool isMet;

  _RequirementItem({
    required this.text,
    required this.isMet,
  });
}

import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

class RegistrationLinkWidget extends StatelessWidget {
  final VoidCallback? onRegisterTap;

  const RegistrationLinkWidget({
    super.key,
    this.onRegisterTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: EdgeInsets.symmetric(vertical: 2.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            '¿Nuevo usuario? ',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w400,
            ),
          ),
          GestureDetector(
            onTap: onRegisterTap ??
                () {
                  Navigator.pushNamed(context, '/registration-screen');
                },
            child: Text(
              'Registrarse',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.primary,
                fontWeight: FontWeight.w600,
                decoration: TextDecoration.underline,
                decorationColor: colorScheme.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

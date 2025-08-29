import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import '../../widgets/custom_icon_widget.dart';
import './widgets/country_code_picker.dart';
import './widgets/password_strength_indicator.dart';
import './widgets/terms_conditions_modal.dart';

class RegistrationScreen extends StatefulWidget {
  const RegistrationScreen({super.key});

  @override
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _fullNameController = TextEditingController();
  final _phoneController = TextEditingController();

  final _emailFocusNode = FocusNode();
  final _passwordFocusNode = FocusNode();
  final _confirmPasswordFocusNode = FocusNode();
  final _fullNameFocusNode = FocusNode();
  final _phoneFocusNode = FocusNode();

  bool _isPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;
  bool _acceptedTerms = false;
  bool _isLoading = false;
  String _selectedCountryCode = '+34';

  // Validation states
  bool _emailValid = false;
  bool _passwordValid = false;
  bool _confirmPasswordValid = false;
  bool _fullNameValid = false;
  bool _phoneValid = false;

  // Error messages
  String? _emailError;
  String? _passwordError;
  String? _confirmPasswordError;
  String? _fullNameError;
  String? _phoneError;

  @override
  void initState() {
    super.initState();
    _setupListeners();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _fullNameController.dispose();
    _phoneController.dispose();
    _emailFocusNode.dispose();
    _passwordFocusNode.dispose();
    _confirmPasswordFocusNode.dispose();
    _fullNameFocusNode.dispose();
    _phoneFocusNode.dispose();
    super.dispose();
  }

  void _setupListeners() {
    _emailController.addListener(_validateEmail);
    _passwordController.addListener(_validatePassword);
    _confirmPasswordController.addListener(_validateConfirmPassword);
    _fullNameController.addListener(_validateFullName);
    _phoneController.addListener(_validatePhone);
  }

  void _validateEmail() {
    final email = _emailController.text.trim();
    setState(() {
      if (email.isEmpty) {
        _emailValid = false;
        _emailError = null;
      } else if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(email)) {
        _emailValid = false;
        _emailError = 'Ingrese un email válido';
      } else {
        _emailValid = true;
        _emailError = null;
      }
    });
  }

  void _validatePassword() {
    final password = _passwordController.text;
    setState(() {
      if (password.isEmpty) {
        _passwordValid = false;
        _passwordError = null;
      } else if (password.length < 8) {
        _passwordValid = false;
        _passwordError = 'La contraseña debe tener al menos 8 caracteres';
      } else if (!password.contains(RegExp(r'[A-Z]'))) {
        _passwordValid = false;
        _passwordError = 'Debe contener al menos una letra mayúscula';
      } else if (!password.contains(RegExp(r'[0-9]'))) {
        _passwordValid = false;
        _passwordError = 'Debe contener al menos un número';
      } else {
        _passwordValid = true;
        _passwordError = null;
      }
    });

    // Re-validate confirm password when password changes
    if (_confirmPasswordController.text.isNotEmpty) {
      _validateConfirmPassword();
    }
  }

  void _validateConfirmPassword() {
    final confirmPassword = _confirmPasswordController.text;
    final password = _passwordController.text;

    setState(() {
      if (confirmPassword.isEmpty) {
        _confirmPasswordValid = false;
        _confirmPasswordError = null;
      } else if (confirmPassword != password) {
        _confirmPasswordValid = false;
        _confirmPasswordError = 'Las contraseñas no coinciden';
      } else {
        _confirmPasswordValid = true;
        _confirmPasswordError = null;
      }
    });
  }

  void _validateFullName() {
    final fullName = _fullNameController.text.trim();
    setState(() {
      if (fullName.isEmpty) {
        _fullNameValid = false;
        _fullNameError = null;
      } else if (fullName.length < 2) {
        _fullNameValid = false;
        _fullNameError = 'El nombre debe tener al menos 2 caracteres';
      } else if (!RegExp(r'^[a-zA-ZáéíóúÁÉÍÓÚñÑ\s]+$').hasMatch(fullName)) {
        _fullNameValid = false;
        _fullNameError = 'Solo se permiten letras y espacios';
      } else {
        _fullNameValid = true;
        _fullNameError = null;
      }
    });
  }

  void _validatePhone() {
    final phone = _phoneController.text.trim();
    setState(() {
      if (phone.isEmpty) {
        _phoneValid = false;
        _phoneError = null;
      } else if (phone.length < 9) {
        _phoneValid = false;
        _phoneError = 'El número debe tener al menos 9 dígitos';
      } else if (!RegExp(r'^[0-9]+$').hasMatch(phone)) {
        _phoneValid = false;
        _phoneError = 'Solo se permiten números';
      } else {
        _phoneValid = true;
        _phoneError = null;
      }
    });
  }

  bool get _isFormValid {
    return _emailValid &&
        _passwordValid &&
        _confirmPasswordValid &&
        _fullNameValid &&
        _phoneValid &&
        _acceptedTerms;
  }

  Future<void> _handleRegistration() async {
    if (!_isFormValid) return;

    setState(() {
      _isLoading = true;
    });

    try {
      // Simulate Supabase registration
      await Future.delayed(const Duration(seconds: 2));

      // Simulate different error scenarios for demonstration
      final email = _emailController.text.trim().toLowerCase();

      if (email == 'test@existing.com') {
        throw Exception('EMAIL_ALREADY_EXISTS');
      } else if (email == 'weak@password.com') {
        throw Exception('WEAK_PASSWORD');
      } else if (email == 'network@error.com') {
        throw Exception('NETWORK_ERROR');
      }

      // Success - navigate to appointment dashboard
      if (mounted) {
        HapticFeedback.lightImpact();
        Navigator.pushNamedAndRemoveUntil(
          context,
          '/appointment-dashboard',
          (route) => false,
        );
      }
    } catch (e) {
      if (mounted) {
        HapticFeedback.heavyImpact();
        _showErrorDialog(_getErrorMessage(e.toString()));
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  String _getErrorMessage(String error) {
    if (error.contains('EMAIL_ALREADY_EXISTS')) {
      return 'Este email ya está registrado. Intente con otro email o inicie sesión.';
    } else if (error.contains('WEAK_PASSWORD')) {
      return 'La contraseña es muy débil. Por favor, elija una contraseña más segura.';
    } else if (error.contains('NETWORK_ERROR')) {
      return 'Error de conexión. Verifique su conexión a internet e intente nuevamente.';
    } else {
      return 'Ocurrió un error inesperado. Por favor, intente nuevamente.';
    }
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Error de Registro',
          style: GoogleFonts.inter(
            fontSize: 14.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
        content: Text(
          message,
          style: GoogleFonts.inter(
            fontSize: 12.sp,
            fontWeight: FontWeight.w400,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Entendido',
              style: GoogleFonts.inter(
                fontSize: 12.sp,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showTermsAndConditions() async {
    final accepted = await TermsConditionsModal.show(context);
    if (accepted == true) {
      setState(() {
        _acceptedTerms = true;
      });
      HapticFeedback.selectionClick();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      body: SafeArea(
        child: Column(
          children: [
            // App Bar
            Container(
              padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      padding: EdgeInsets.all(2.w),
                      decoration: BoxDecoration(
                        color: colorScheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: CustomIconWidget(
                        iconName: 'arrow_back',
                        color: colorScheme.onSurface,
                        size: 20,
                      ),
                    ),
                  ),
                  SizedBox(width: 4.w),
                  Text(
                    'Crear Cuenta',
                    style: GoogleFonts.inter(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
                      color: colorScheme.onSurface,
                    ),
                  ),
                ],
              ),
            ),

            // Form Content
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 4.w),
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: 2.h),

                      // Welcome text
                      Text(
                        'Bienvenido a AppointmentBooker',
                        style: GoogleFonts.inter(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.w700,
                          color: colorScheme.onSurface,
                        ),
                      ),
                      SizedBox(height: 1.h),
                      Text(
                        'Crea tu cuenta para comenzar a gestionar tus citas de manera eficiente',
                        style: GoogleFonts.inter(
                          fontSize: 11.sp,
                          fontWeight: FontWeight.w400,
                          color: colorScheme.onSurfaceVariant,
                          height: 1.4,
                        ),
                      ),

                      SizedBox(height: 4.h),

                      // Full Name Field
                      Text(
                        'Nombre Completo',
                        style: GoogleFonts.inter(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w500,
                          color: colorScheme.onSurface,
                        ),
                      ),
                      SizedBox(height: 1.h),
                      TextFormField(
                        controller: _fullNameController,
                        focusNode: _fullNameFocusNode,
                        textCapitalization: TextCapitalization.words,
                        keyboardType: TextInputType.name,
                        textInputAction: TextInputAction.next,
                        onFieldSubmitted: (_) => _emailFocusNode.requestFocus(),
                        decoration: InputDecoration(
                          hintText: 'Ingrese su nombre completo',
                          errorText: _fullNameError,
                          prefixIcon: Padding(
                            padding: EdgeInsets.all(3.w),
                            child: CustomIconWidget(
                              iconName: 'person',
                              color: _fullNameFocusNode.hasFocus
                                  ? colorScheme.primary
                                  : colorScheme.onSurfaceVariant,
                              size: 20,
                            ),
                          ),
                          suffixIcon: _fullNameValid
                              ? Padding(
                                  padding: EdgeInsets.all(3.w),
                                  child: CustomIconWidget(
                                    iconName: 'check_circle',
                                    color: colorScheme.tertiary,
                                    size: 20,
                                  ),
                                )
                              : null,
                        ),
                      ),

                      SizedBox(height: 3.h),

                      // Email Field
                      Text(
                        'Correo Electrónico',
                        style: GoogleFonts.inter(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w500,
                          color: colorScheme.onSurface,
                        ),
                      ),
                      SizedBox(height: 1.h),
                      TextFormField(
                        controller: _emailController,
                        focusNode: _emailFocusNode,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        onFieldSubmitted: (_) =>
                            _passwordFocusNode.requestFocus(),
                        decoration: InputDecoration(
                          hintText: 'ejemplo@correo.com',
                          errorText: _emailError,
                          prefixIcon: Padding(
                            padding: EdgeInsets.all(3.w),
                            child: CustomIconWidget(
                              iconName: 'email',
                              color: _emailFocusNode.hasFocus
                                  ? colorScheme.primary
                                  : colorScheme.onSurfaceVariant,
                              size: 20,
                            ),
                          ),
                          suffixIcon: _emailValid
                              ? Padding(
                                  padding: EdgeInsets.all(3.w),
                                  child: CustomIconWidget(
                                    iconName: 'check_circle',
                                    color: colorScheme.tertiary,
                                    size: 20,
                                  ),
                                )
                              : null,
                        ),
                      ),

                      SizedBox(height: 3.h),

                      // Phone Field
                      Text(
                        'Número de Teléfono',
                        style: GoogleFonts.inter(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w500,
                          color: colorScheme.onSurface,
                        ),
                      ),
                      SizedBox(height: 1.h),
                      Row(
                        children: [
                          CountryCodePicker(
                            selectedCountryCode: _selectedCountryCode,
                            onChanged: (code) {
                              setState(() {
                                _selectedCountryCode = code;
                              });
                            },
                          ),
                          SizedBox(width: 3.w),
                          Expanded(
                            child: TextFormField(
                              controller: _phoneController,
                              focusNode: _phoneFocusNode,
                              keyboardType: TextInputType.phone,
                              textInputAction: TextInputAction.next,
                              onFieldSubmitted: (_) =>
                                  _passwordFocusNode.requestFocus(),
                              decoration: InputDecoration(
                                hintText: '123 456 789',
                                errorText: _phoneError,
                                prefixIcon: Padding(
                                  padding: EdgeInsets.all(3.w),
                                  child: CustomIconWidget(
                                    iconName: 'phone',
                                    color: _phoneFocusNode.hasFocus
                                        ? colorScheme.primary
                                        : colorScheme.onSurfaceVariant,
                                    size: 20,
                                  ),
                                ),
                                suffixIcon: _phoneValid
                                    ? Padding(
                                        padding: EdgeInsets.all(3.w),
                                        child: CustomIconWidget(
                                          iconName: 'check_circle',
                                          color: colorScheme.tertiary,
                                          size: 20,
                                        ),
                                      )
                                    : null,
                              ),
                            ),
                          ),
                        ],
                      ),

                      SizedBox(height: 3.h),

                      // Password Field
                      Text(
                        'Contraseña',
                        style: GoogleFonts.inter(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w500,
                          color: colorScheme.onSurface,
                        ),
                      ),
                      SizedBox(height: 1.h),
                      TextFormField(
                        controller: _passwordController,
                        focusNode: _passwordFocusNode,
                        obscureText: !_isPasswordVisible,
                        textInputAction: TextInputAction.next,
                        onFieldSubmitted: (_) =>
                            _confirmPasswordFocusNode.requestFocus(),
                        decoration: InputDecoration(
                          hintText: 'Ingrese su contraseña',
                          errorText: _passwordError,
                          prefixIcon: Padding(
                            padding: EdgeInsets.all(3.w),
                            child: CustomIconWidget(
                              iconName: 'lock',
                              color: _passwordFocusNode.hasFocus
                                  ? colorScheme.primary
                                  : colorScheme.onSurfaceVariant,
                              size: 20,
                            ),
                          ),
                          suffixIcon: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (_passwordValid)
                                Padding(
                                  padding: EdgeInsets.only(right: 1.w),
                                  child: CustomIconWidget(
                                    iconName: 'check_circle',
                                    color: colorScheme.tertiary,
                                    size: 20,
                                  ),
                                ),
                              GestureDetector(
                                onTap: () {
                                  setState(() {
                                    _isPasswordVisible = !_isPasswordVisible;
                                  });
                                },
                                child: Padding(
                                  padding: EdgeInsets.all(3.w),
                                  child: CustomIconWidget(
                                    iconName: _isPasswordVisible
                                        ? 'visibility_off'
                                        : 'visibility',
                                    color: colorScheme.onSurfaceVariant,
                                    size: 20,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      // Password Strength Indicator
                      if (_passwordController.text.isNotEmpty)
                        PasswordStrengthIndicator(
                          password: _passwordController.text,
                        ),

                      SizedBox(height: 3.h),

                      // Confirm Password Field
                      Text(
                        'Confirmar Contraseña',
                        style: GoogleFonts.inter(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w500,
                          color: colorScheme.onSurface,
                        ),
                      ),
                      SizedBox(height: 1.h),
                      TextFormField(
                        controller: _confirmPasswordController,
                        focusNode: _confirmPasswordFocusNode,
                        obscureText: !_isConfirmPasswordVisible,
                        textInputAction: TextInputAction.done,
                        onFieldSubmitted: (_) => _handleRegistration(),
                        decoration: InputDecoration(
                          hintText: 'Confirme su contraseña',
                          errorText: _confirmPasswordError,
                          prefixIcon: Padding(
                            padding: EdgeInsets.all(3.w),
                            child: CustomIconWidget(
                              iconName: 'lock',
                              color: _confirmPasswordFocusNode.hasFocus
                                  ? colorScheme.primary
                                  : colorScheme.onSurfaceVariant,
                              size: 20,
                            ),
                          ),
                          suffixIcon: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (_confirmPasswordValid)
                                Padding(
                                  padding: EdgeInsets.only(right: 1.w),
                                  child: CustomIconWidget(
                                    iconName: 'check_circle',
                                    color: colorScheme.tertiary,
                                    size: 20,
                                  ),
                                ),
                              GestureDetector(
                                onTap: () {
                                  setState(() {
                                    _isConfirmPasswordVisible =
                                        !_isConfirmPasswordVisible;
                                  });
                                },
                                child: Padding(
                                  padding: EdgeInsets.all(3.w),
                                  child: CustomIconWidget(
                                    iconName: _isConfirmPasswordVisible
                                        ? 'visibility_off'
                                        : 'visibility',
                                    color: colorScheme.onSurfaceVariant,
                                    size: 20,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      SizedBox(height: 4.h),

                      // Terms and Conditions Checkbox
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          GestureDetector(
                            onTap: () {
                              if (_acceptedTerms) {
                                setState(() {
                                  _acceptedTerms = false;
                                });
                              } else {
                                _showTermsAndConditions();
                              }
                            },
                            child: Container(
                              width: 20,
                              height: 20,
                              decoration: BoxDecoration(
                                color: _acceptedTerms
                                    ? colorScheme.primary
                                    : Colors.transparent,
                                border: Border.all(
                                  color: _acceptedTerms
                                      ? colorScheme.primary
                                      : colorScheme.outline,
                                  width: 2,
                                ),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: _acceptedTerms
                                  ? CustomIconWidget(
                                      iconName: 'check',
                                      color: colorScheme.onPrimary,
                                      size: 14,
                                    )
                                  : null,
                            ),
                          ),
                          SizedBox(width: 3.w),
                          Expanded(
                            child: GestureDetector(
                              onTap: _showTermsAndConditions,
                              child: RichText(
                                text: TextSpan(
                                  style: GoogleFonts.inter(
                                    fontSize: 11.sp,
                                    fontWeight: FontWeight.w400,
                                    color: colorScheme.onSurfaceVariant,
                                  ),
                                  children: [
                                    const TextSpan(text: 'Acepto los '),
                                    TextSpan(
                                      text: 'Términos y Condiciones',
                                      style: GoogleFonts.inter(
                                        fontSize: 11.sp,
                                        fontWeight: FontWeight.w500,
                                        color: colorScheme.primary,
                                        decoration: TextDecoration.underline,
                                      ),
                                    ),
                                    const TextSpan(
                                        text: ' de AppointmentBooker'),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),

                      SizedBox(height: 4.h),

                      // Register Button
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _isFormValid && !_isLoading
                              ? _handleRegistration
                              : null,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _isFormValid
                                ? colorScheme.primary
                                : colorScheme.outline.withValues(alpha: 0.3),
                            foregroundColor: _isFormValid
                                ? colorScheme.onPrimary
                                : colorScheme.onSurfaceVariant,
                            padding: EdgeInsets.symmetric(vertical: 2.h),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: _isFormValid ? 2 : 0,
                          ),
                          child: _isLoading
                              ? SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      colorScheme.onPrimary,
                                    ),
                                  ),
                                )
                              : Text(
                                  'Crear Cuenta',
                                  style: GoogleFonts.inter(
                                    fontSize: 12.sp,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                        ),
                      ),

                      SizedBox(height: 3.h),

                      // Login Link
                      Center(
                        child: GestureDetector(
                          onTap: () =>
                              Navigator.pushNamed(context, '/login-screen'),
                          child: RichText(
                            text: TextSpan(
                              style: GoogleFonts.inter(
                                fontSize: 11.sp,
                                fontWeight: FontWeight.w400,
                                color: colorScheme.onSurfaceVariant,
                              ),
                              children: [
                                const TextSpan(text: '¿Ya tienes una cuenta? '),
                                TextSpan(
                                  text: 'Iniciar Sesión',
                                  style: GoogleFonts.inter(
                                    fontSize: 11.sp,
                                    fontWeight: FontWeight.w600,
                                    color: colorScheme.primary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                      SizedBox(height: 4.h),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

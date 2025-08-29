import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import './widgets/appointment_summary_widget.dart';
import './widgets/date_time_selection_widget.dart';
import './widgets/service_selection_widget.dart';
import './widgets/step_progress_indicator_widget.dart';

class NewAppointmentBooking extends StatefulWidget {
  const NewAppointmentBooking({super.key});

  @override
  State<NewAppointmentBooking> createState() => _NewAppointmentBookingState();
}

class _NewAppointmentBookingState extends State<NewAppointmentBooking> {
  int _currentStep = 1;
  final int _totalSteps = 3;
  bool _isLoading = false;

  // Form data
  String? _selectedService;
  DateTime? _selectedDate;
  String? _selectedTime;
  String _reason = '';

  final List<String> _stepTitles = ['Servicio', 'Fecha y Hora', 'Confirmar'];

  void _nextStep() {
    if (_currentStep < _totalSteps) {
      setState(() {
        _currentStep++;
      });
      HapticFeedback.lightImpact();
    }
  }

  void _previousStep() {
    if (_currentStep > 1) {
      setState(() {
        _currentStep--;
      });
      HapticFeedback.lightImpact();
    }
  }

  void _onServiceSelected(String serviceId) {
    setState(() {
      _selectedService = serviceId;
    });
    HapticFeedback.selectionClick();

    // Auto-advance to next step after selection
    Future.delayed(const Duration(milliseconds: 300), () {
      _nextStep();
    });
  }

  void _onDateSelected(DateTime date) {
    setState(() {
      _selectedDate = date;
      _selectedTime = null; // Reset time when date changes
    });
    HapticFeedback.selectionClick();
  }

  void _onTimeSelected(String time) {
    setState(() {
      _selectedTime = time;
    });
    HapticFeedback.selectionClick();

    // Auto-advance to next step after both date and time are selected
    if (_selectedDate != null && _selectedTime != null) {
      Future.delayed(const Duration(milliseconds: 300), () {
        _nextStep();
      });
    }
  }

  void _onReasonChanged(String reason) {
    setState(() {
      _reason = reason;
    });
  }

  Future<void> _confirmAppointment() async {
    if (_selectedService == null ||
        _selectedDate == null ||
        _selectedTime == null) {
      Fluttertoast.showToast(
        msg: "Por favor completa todos los campos requeridos",
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
        backgroundColor: AppTheme.lightTheme.colorScheme.error,
        textColor: Colors.white,
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      // Simulate API call to create appointment
      await Future.delayed(const Duration(seconds: 2));

      // Simulate scheduling notification 15 minutes before appointment
      await _scheduleNotification();

      HapticFeedback.heavyImpact();

      // Show success dialog
      if (mounted) {
        _showSuccessDialog();
      }
    } catch (e) {
      // Handle error
      Fluttertoast.showToast(
        msg: "Error al crear la cita. Inténtalo de nuevo.",
        toastLength: Toast.LENGTH_LONG,
        gravity: ToastGravity.BOTTOM,
        backgroundColor: AppTheme.lightTheme.colorScheme.error,
        textColor: Colors.white,
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _scheduleNotification() async {
    // Simulate notification scheduling
    final appointmentDateTime = DateTime(
      _selectedDate!.year,
      _selectedDate!.month,
      _selectedDate!.day,
      int.parse(_selectedTime!.split(':')[0]),
      int.parse(_selectedTime!.split(':')[1]),
    );

    final notificationTime =
        appointmentDateTime.subtract(const Duration(minutes: 15));

    // In a real app, you would use flutter_local_notifications here
    print('Notification scheduled for: $notificationTime');
    print(
        'Appointment: $_selectedService at $_selectedTime on ${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}');
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          contentPadding: EdgeInsets.all(6.w),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 20.w,
                height: 20.w,
                decoration: BoxDecoration(
                  color: AppTheme.lightTheme.colorScheme.primary
                      .withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: CustomIconWidget(
                    iconName: 'check_circle',
                    color: AppTheme.lightTheme.colorScheme.primary,
                    size: 10.w,
                  ),
                ),
              ),
              SizedBox(height: 3.h),
              Text(
                '¡Cita confirmada!',
                style: AppTheme.lightTheme.textTheme.headlineSmall?.copyWith(
                  color: AppTheme.lightTheme.colorScheme.onSurface,
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 2.h),
              Text(
                'Tu cita ha sido programada exitosamente. Recibirás una notificación 15 minutos antes.',
                style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                  color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 4.h),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                    Navigator.pushReplacementNamed(
                        context, '/appointment-dashboard');
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.lightTheme.colorScheme.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: EdgeInsets.symmetric(vertical: 2.h),
                  ),
                  child: Text(
                    'Listo',
                    style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  bool _canProceedToNextStep() {
    switch (_currentStep) {
      case 1:
        return _selectedService != null;
      case 2:
        return _selectedDate != null && _selectedTime != null;
      case 3:
        return true;
      default:
        return false;
    }
  }

  Widget _buildCurrentStepContent() {
    switch (_currentStep) {
      case 1:
        return ServiceSelectionWidget(
          selectedService: _selectedService,
          onServiceSelected: _onServiceSelected,
        );
      case 2:
        return DateTimeSelectionWidget(
          selectedDate: _selectedDate,
          selectedTime: _selectedTime,
          onDateSelected: _onDateSelected,
          onTimeSelected: _onTimeSelected,
        );
      case 3:
        return AppointmentSummaryWidget(
          selectedService: _selectedService,
          selectedDate: _selectedDate,
          selectedTime: _selectedTime,
          reason: _reason,
          onReasonChanged: _onReasonChanged,
          onConfirmAppointment: _confirmAppointment,
          isLoading: _isLoading,
        );
      default:
        return const SizedBox.shrink();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: AppTheme.lightTheme.colorScheme.surface,
        elevation: 1,
        leading: IconButton(
          icon: CustomIconWidget(
            iconName: _currentStep == 1 ? 'close' : 'arrow_back',
            color: AppTheme.lightTheme.colorScheme.onSurface,
            size: 6.w,
          ),
          onPressed: () {
            if (_currentStep == 1) {
              Navigator.of(context).pop();
            } else {
              _previousStep();
            }
          },
        ),
        title: Text(
          'Nueva Cita',
          style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
            color: AppTheme.lightTheme.colorScheme.onSurface,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
        surfaceTintColor: Colors.transparent,
      ),
      body: Column(
        children: [
          // Progress Indicator
          StepProgressIndicatorWidget(
            currentStep: _currentStep,
            totalSteps: _totalSteps,
            stepTitles: _stepTitles,
          ),

          // Content
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(4.w),
              child: _buildCurrentStepContent(),
            ),
          ),

          // Bottom Navigation (only for steps 2)
          if (_currentStep == 2 &&
              _selectedDate != null &&
              _selectedTime != null)
            Container(
              padding: EdgeInsets.all(4.w),
              decoration: BoxDecoration(
                color: AppTheme.lightTheme.colorScheme.surface,
                border: Border(
                  top: BorderSide(
                    color: AppTheme.lightTheme.colorScheme.outline
                        .withValues(alpha: 0.2),
                    width: 1,
                  ),
                ),
              ),
              child: SafeArea(
                child: SizedBox(
                  width: double.infinity,
                  height: 7.h,
                  child: ElevatedButton(
                    onPressed: _canProceedToNextStep() ? _nextStep : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.lightTheme.colorScheme.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 2,
                    ),
                    child: Text(
                      'Continuar',
                      style:
                          AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

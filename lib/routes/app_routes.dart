import 'package:flutter/material.dart';
import '../presentation/new_appointment_booking/new_appointment_booking.dart';
import '../presentation/appointment_history/appointment_history.dart';
import '../presentation/login_screen/login_screen.dart';
import '../presentation/appointment_dashboard/appointment_dashboard.dart';
import '../presentation/registration_screen/registration_screen.dart';

class AppRoutes {
  // TODO: Add your routes here
  static const String initial = '/';
  static const String newAppointmentBooking = '/new-appointment-booking';
  static const String appointmentHistory = '/appointment-history';
  static const String login = '/login-screen';
  static const String appointmentDashboard = '/appointment-dashboard';
  static const String registration = '/registration-screen';

  static Map<String, WidgetBuilder> routes = {
    initial: (context) => const LoginScreen(),
    newAppointmentBooking: (context) => const NewAppointmentBooking(),
    appointmentHistory: (context) => const AppointmentHistory(),
    login: (context) => const LoginScreen(),
    appointmentDashboard: (context) => const AppointmentDashboard(),
    registration: (context) => const RegistrationScreen(),
    // TODO: Add your other routes here
  };
}

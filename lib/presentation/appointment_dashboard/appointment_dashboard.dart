import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/app_export.dart';
import './widgets/appointment_card_widget.dart';
import './widgets/appointment_context_menu_widget.dart';
import './widgets/empty_state_widget.dart';
import './widgets/greeting_header_widget.dart';
import './widgets/search_bar_widget.dart';

class AppointmentDashboard extends StatefulWidget {
  const AppointmentDashboard({super.key});

  @override
  State<AppointmentDashboard> createState() => _AppointmentDashboardState();
}

class _AppointmentDashboardState extends State<AppointmentDashboard>
    with TickerProviderStateMixin {
  late TabController _tabController;
  late ScrollController _scrollController;
  bool _isSearchCollapsed = false;
  bool _isRefreshing = false;
  String _searchQuery = '';
  DateTime _lastUpdated = DateTime.now();

  // Mock user data
  final Map<String, dynamic> _userData = {
    "firstName": "María",
    "fullName": "María González",
    "phone": "+34 612 345 678",
    "email": "maria.gonzalez@email.com",
  };

  // Mock appointments data
  final List<Map<String, dynamic>> _appointments = [
    {
      "id": 1,
      "serviceType": "Consulta General",
      "providerName": "Dr. Carlos Mendoza",
      "date": DateTime.now().add(const Duration(days: 2)),
      "time": "10:30",
      "status": "Confirmada",
      "location": "Clínica San Rafael",
      "notes": "Revisión anual de rutina",
    },
    {
      "id": 2,
      "serviceType": "Odontología",
      "providerName": "Dra. Ana Ruiz",
      "date": DateTime.now().add(const Duration(days: 5)),
      "time": "15:00",
      "status": "Pendiente",
      "location": "Centro Dental Sonrisa",
      "notes": "Limpieza dental",
    },
    {
      "id": 3,
      "serviceType": "Cardiología",
      "providerName": "Dr. Luis Fernández",
      "date": DateTime.now().add(const Duration(days: 7)),
      "time": "09:15",
      "status": "Confirmada",
      "location": "Hospital Central",
      "notes": "Control de presión arterial",
    },
    {
      "id": 4,
      "serviceType": "Dermatología",
      "providerName": "Dra. Carmen López",
      "date": DateTime.now().add(const Duration(days: 10)),
      "time": "11:45",
      "status": "Pendiente",
      "location": "Clínica Derma Plus",
      "notes": "Revisión de lunares",
    },
  ];

  List<Map<String, dynamic>> _filteredAppointments = [];
  Map<String, dynamic>? _selectedAppointment;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _scrollController = ScrollController();
    _filteredAppointments = List.from(_appointments);

    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.offset > 100 && !_isSearchCollapsed) {
      setState(() {
        _isSearchCollapsed = true;
      });
    } else if (_scrollController.offset <= 100 && _isSearchCollapsed) {
      setState(() {
        _isSearchCollapsed = false;
      });
    }
  }

  void _onSearchChanged(String query) {
    setState(() {
      _searchQuery = query;
      if (query.isEmpty) {
        _filteredAppointments = List.from(_appointments);
      } else {
        _filteredAppointments = _appointments.where((appointment) {
          final serviceType =
              (appointment['serviceType'] as String? ?? '').toLowerCase();
          final providerName =
              (appointment['providerName'] as String? ?? '').toLowerCase();
          final searchLower = query.toLowerCase();

          return serviceType.contains(searchLower) ||
              providerName.contains(searchLower);
        }).toList();
      }
    });
  }

  Future<void> _onRefresh() async {
    setState(() {
      _isRefreshing = true;
    });

    // Haptic feedback
    HapticFeedback.lightImpact();

    // Simulate API call
    await Future.delayed(const Duration(seconds: 2));

    setState(() {
      _isRefreshing = false;
      _lastUpdated = DateTime.now();
    });

    // Show success feedback
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Citas actualizadas',
            style: GoogleFonts.inter(fontSize: 14.sp),
          ),
          duration: const Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _showAppointmentContextMenu(Map<String, dynamic> appointment) {
    setState(() {
      _selectedAppointment = appointment;
    });

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) => AppointmentContextMenuWidget(
        appointment: appointment,
        onViewDetails: () => _viewAppointmentDetails(appointment),
        onReschedule: () => _rescheduleAppointment(appointment),
        onCancel: () => _cancelAppointment(appointment),
        onDismiss: () {
          Navigator.of(context).pop();
          setState(() {
            _selectedAppointment = null;
          });
        },
      ),
    );
  }

  void _viewAppointmentDetails(Map<String, dynamic> appointment) {
    // Navigate to appointment details
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Viendo detalles de ${appointment['serviceType']}',
          style: GoogleFonts.inter(fontSize: 14.sp),
        ),
      ),
    );
  }

  void _rescheduleAppointment(Map<String, dynamic> appointment) {
    // Navigate to reschedule screen
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Reagendando ${appointment['serviceType']}',
          style: GoogleFonts.inter(fontSize: 14.sp),
        ),
      ),
    );
  }

  void _cancelAppointment(Map<String, dynamic> appointment) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Cancelar Cita',
          style: GoogleFonts.inter(
            fontSize: 18.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
        content: Text(
          '¿Estás seguro de que deseas cancelar tu cita de ${appointment['serviceType']}?',
          style: GoogleFonts.inter(fontSize: 14.sp),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              'No',
              style: GoogleFonts.inter(
                fontSize: 14.sp,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              setState(() {
                final index = _appointments
                    .indexWhere((a) => a['id'] == appointment['id']);
                if (index != -1) {
                  _appointments[index]['status'] = 'Cancelada';
                }
                _onSearchChanged(_searchQuery);
              });

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'Cita cancelada exitosamente',
                    style: GoogleFonts.inter(fontSize: 14.sp),
                  ),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.errorLight,
            ),
            child: Text(
              'Sí, Cancelar',
              style: GoogleFonts.inter(
                fontSize: 14.sp,
                fontWeight: FontWeight.w500,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _navigateToNewAppointment() {
    Navigator.pushNamed(context, '/new-appointment-booking');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            // Tab Bar
            Container(
              color: colorScheme.surface,
              child: TabBar(
                controller: _tabController,
                labelColor: colorScheme.primary,
                unselectedLabelColor: colorScheme.onSurfaceVariant,
                indicatorColor: colorScheme.primary,
                indicatorWeight: 2.0,
                labelStyle: GoogleFonts.inter(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                ),
                unselectedLabelStyle: GoogleFonts.inter(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w400,
                ),
                tabs: const [
                  Tab(text: 'Citas'),
                  Tab(text: 'Historial'),
                  Tab(text: 'Perfil'),
                ],
              ),
            ),

            // Content
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  // Citas Tab
                  _buildAppointmentsTab(),

                  // Historial Tab
                  Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CustomIconWidget(
                          iconName: 'history',
                          color: colorScheme.onSurfaceVariant,
                          size: 48,
                        ),
                        SizedBox(height: 2.h),
                        Text(
                          'Historial de Citas',
                          style: GoogleFonts.inter(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w500,
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                        SizedBox(height: 1.h),
                        TextButton(
                          onPressed: () {
                            Navigator.pushNamed(
                                context, '/appointment-history');
                          },
                          child: Text(
                            'Ver Historial Completo',
                            style: GoogleFonts.inter(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Perfil Tab
                  Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircleAvatar(
                          radius: 15.w,
                          backgroundColor: colorScheme.primaryContainer,
                          child: CustomIconWidget(
                            iconName: 'person',
                            color: colorScheme.primary,
                            size: 48,
                          ),
                        ),
                        SizedBox(height: 2.h),
                        Text(
                          _userData['fullName'] as String? ?? 'Usuario',
                          style: GoogleFonts.inter(
                            fontSize: 18.sp,
                            fontWeight: FontWeight.w600,
                            color: colorScheme.onSurface,
                          ),
                        ),
                        SizedBox(height: 1.h),
                        Text(
                          _userData['email'] as String? ?? '',
                          style: GoogleFonts.inter(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w400,
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                        SizedBox(height: 4.h),
                        SizedBox(
                          width: 60.w,
                          child: OutlinedButton(
                            onPressed: () {
                              Navigator.pushNamedAndRemoveUntil(
                                context,
                                '/login-screen',
                                (route) => false,
                              );
                            },
                            child: Text(
                              'Cerrar Sesión',
                              style: GoogleFonts.inter(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: _tabController.index == 0
          ? FloatingActionButton.extended(
              onPressed: _navigateToNewAppointment,
              icon: CustomIconWidget(
                iconName: 'add',
                color: Colors.white,
                size: 24,
              ),
              label: Text(
                'Nueva Cita',
                style: GoogleFonts.inter(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              backgroundColor: colorScheme.primary,
            )
          : null,
    );
  }

  Widget _buildAppointmentsTab() {
    return Column(
      children: [
        // Greeting Header
        GreetingHeaderWidget(
          userName: _userData['firstName'] as String? ?? '',
          currentDate: DateTime.now(),
        ),

        // Search Bar
        SearchBarWidget(
          hintText: 'Buscar por servicio o médico...',
          onChanged: _onSearchChanged,
          isCollapsed: _isSearchCollapsed,
        ),

        SizedBox(height: 2.h),

        // Last Updated Info
        if (_searchQuery.isEmpty)
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 4.w),
            child: Row(
              children: [
                CustomIconWidget(
                  iconName: 'sync',
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                  size: 16,
                ),
                SizedBox(width: 1.w),
                Text(
                  'Última actualización: ${_formatLastUpdated()}',
                  style: GoogleFonts.inter(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w400,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),

        SizedBox(height: 1.h),

        // Appointments List
        Expanded(
          child: _filteredAppointments.isEmpty
              ? _searchQuery.isNotEmpty
                  ? _buildNoResultsWidget()
                  : EmptyStateWidget(
                      onBookAppointment: _navigateToNewAppointment,
                    )
              : RefreshIndicator(
                  onRefresh: _onRefresh,
                  child: ListView.builder(
                    controller: _scrollController,
                    physics: const AlwaysScrollableScrollPhysics(),
                    itemCount: _filteredAppointments.length,
                    itemBuilder: (context, index) {
                      final appointment = _filteredAppointments[index];
                      return GestureDetector(
                        onLongPress: () =>
                            _showAppointmentContextMenu(appointment),
                        child: AppointmentCardWidget(
                          appointment: appointment,
                          onCancel: () => _cancelAppointment(appointment),
                          onDetails: () => _viewAppointmentDetails(appointment),
                        ),
                      );
                    },
                  ),
                ),
        ),
      ],
    );
  }

  Widget _buildNoResultsWidget() {
    final colorScheme = Theme.of(context).colorScheme;

    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 8.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CustomIconWidget(
              iconName: 'search_off',
              color: colorScheme.onSurfaceVariant,
              size: 48,
            ),
            SizedBox(height: 2.h),
            Text(
              'No se encontraron citas',
              style: GoogleFonts.inter(
                fontSize: 16.sp,
                fontWeight: FontWeight.w600,
                color: colorScheme.onSurface,
              ),
            ),
            SizedBox(height: 1.h),
            Text(
              'Intenta con otros términos de búsqueda',
              style: GoogleFonts.inter(
                fontSize: 14.sp,
                fontWeight: FontWeight.w400,
                color: colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 2.h),
            TextButton(
              onPressed: () => _onSearchChanged(''),
              child: Text(
                'Limpiar búsqueda',
                style: GoogleFonts.inter(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatLastUpdated() {
    final now = DateTime.now();
    final difference = now.difference(_lastUpdated);

    if (difference.inMinutes < 1) {
      return 'Ahora mismo';
    } else if (difference.inMinutes < 60) {
      return 'hace ${difference.inMinutes} min';
    } else if (difference.inHours < 24) {
      return 'hace ${difference.inHours} h';
    } else {
      return '${_lastUpdated.day}/${_lastUpdated.month}/${_lastUpdated.year}';
    }
  }
}
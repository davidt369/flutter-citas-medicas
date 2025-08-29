import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../widgets/custom_app_bar.dart';
import '../../widgets/custom_bottom_bar.dart';
import '../../widgets/custom_tab_bar.dart';
import './widgets/appointment_card_widget.dart';
import './widgets/empty_state_widget.dart';
import './widgets/filter_bottom_sheet_widget.dart';
import './widgets/month_section_header_widget.dart';
import './widgets/search_bar_widget.dart';
import './widgets/skeleton_card_widget.dart';

class AppointmentHistory extends StatefulWidget {
  const AppointmentHistory({super.key});

  @override
  State<AppointmentHistory> createState() => _AppointmentHistoryState();
}

class _AppointmentHistoryState extends State<AppointmentHistory>
    with TickerProviderStateMixin {
  late TabController _tabController;
  late ScrollController _scrollController;

  String _searchQuery = '';
  bool _isLoading = false;
  bool _isLoadingMore = false;
  DateTime _lastSyncTime = DateTime.now();

  Map<String, dynamic> _currentFilters = {
    'status': 'Todas',
    'serviceTypes': <String>[],
    'provider': null,
    'dateRange': null,
  };

  final List<Map<String, dynamic>> _mockAppointments = [
    {
      "id": 1,
      "serviceType": "Consulta General",
      "provider": "Dr. María González",
      "date": DateTime(2024, 1, 15, 10, 30),
      "formattedDate": "15 Ene 2024",
      "time": "10:30",
      "status": "Completada",
      "reason": "Revisión médica general y control de presión arterial",
      "monthYear": "Enero 2024",
    },
    {
      "id": 2,
      "serviceType": "Especialista",
      "provider": "Dr. Carlos Rodríguez",
      "date": DateTime(2024, 1, 8, 14, 0),
      "formattedDate": "8 Ene 2024",
      "time": "14:00",
      "status": "Completada",
      "reason": "Consulta cardiológica de seguimiento",
      "monthYear": "Enero 2024",
    },
    {
      "id": 3,
      "serviceType": "Consulta Virtual",
      "provider": "Dra. Ana Martínez",
      "date": DateTime(2023, 12, 20, 16, 15),
      "formattedDate": "20 Dic 2023",
      "time": "16:15",
      "status": "Cancelada",
      "reason": "Consulta dermatológica por videollamada",
      "monthYear": "Diciembre 2023",
    },
    {
      "id": 4,
      "serviceType": "Examen Médico",
      "provider": "Dr. Luis Fernández",
      "date": DateTime(2023, 12, 12, 9, 0),
      "formattedDate": "12 Dic 2023",
      "time": "09:00",
      "status": "Completada",
      "reason": "Exámenes de laboratorio y análisis de sangre",
      "monthYear": "Diciembre 2023",
    },
    {
      "id": 5,
      "serviceType": "Seguimiento",
      "provider": "Dra. Carmen López",
      "date": DateTime(2023, 11, 28, 11, 45),
      "formattedDate": "28 Nov 2023",
      "time": "11:45",
      "status": "Completada",
      "reason": "Control post-operatorio y revisión de herida",
      "monthYear": "Noviembre 2023",
    },
    {
      "id": 6,
      "serviceType": "Urgencias",
      "provider": "Dr. María González",
      "date": DateTime(2023, 11, 15, 18, 30),
      "formattedDate": "15 Nov 2023",
      "time": "18:30",
      "status": "Completada",
      "reason": "Atención de urgencia por dolor abdominal",
      "monthYear": "Noviembre 2023",
    },
    {
      "id": 7,
      "serviceType": "Consulta General",
      "provider": "Dr. Carlos Rodríguez",
      "date": DateTime(2024, 2, 5, 15, 0),
      "formattedDate": "5 Feb 2024",
      "time": "15:00",
      "status": "Pendiente",
      "reason": "Chequeo médico anual programado",
      "monthYear": "Febrero 2024",
    },
  ];

  List<Map<String, dynamic>> _filteredAppointments = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this, initialIndex: 2);
    _scrollController = ScrollController();
    _scrollController.addListener(_onScroll);
    _filteredAppointments = List.from(_mockAppointments);
    _sortAppointmentsByDate();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      _loadMoreAppointments();
    }
  }

  void _sortAppointmentsByDate() {
    _filteredAppointments.sort(
        (a, b) => (b["date"] as DateTime).compareTo(a["date"] as DateTime));
  }

  Future<void> _loadMoreAppointments() async {
    if (_isLoadingMore) return;

    setState(() {
      _isLoadingMore = true;
    });

    // Simulate loading more data
    await Future.delayed(const Duration(seconds: 2));

    setState(() {
      _isLoadingMore = false;
    });
  }

  Future<void> _refreshAppointments() async {
    setState(() {
      _isLoading = true;
    });

    // Simulate refresh from Supabase
    await Future.delayed(const Duration(seconds: 1));

    setState(() {
      _isLoading = false;
      _lastSyncTime = DateTime.now();
    });
  }

  void _onSearchChanged(String query) {
    setState(() {
      _searchQuery = query;
      _applyFilters();
    });
  }

  void _onFiltersChanged(Map<String, dynamic> filters) {
    setState(() {
      _currentFilters = filters;
      _applyFilters();
    });
  }

  void _applyFilters() {
    List<Map<String, dynamic>> filtered = List.from(_mockAppointments);

    // Apply search filter
    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((appointment) {
        final serviceType =
            (appointment["serviceType"] as String).toLowerCase();
        final provider = (appointment["provider"] as String).toLowerCase();
        final reason = (appointment["reason"] as String? ?? '').toLowerCase();
        final query = _searchQuery.toLowerCase();

        return serviceType.contains(query) ||
            provider.contains(query) ||
            reason.contains(query);
      }).toList();
    }

    // Apply status filter
    if (_currentFilters['status'] != 'Todas') {
      filtered = filtered
          .where((appointment) =>
              appointment["status"] == _currentFilters['status'])
          .toList();
    }

    // Apply service type filter
    final selectedServiceTypes =
        _currentFilters['serviceTypes'] as List<String>;
    if (selectedServiceTypes.isNotEmpty) {
      filtered = filtered
          .where((appointment) =>
              selectedServiceTypes.contains(appointment["serviceType"]))
          .toList();
    }

    // Apply provider filter
    if (_currentFilters['provider'] != null) {
      filtered = filtered
          .where((appointment) =>
              appointment["provider"] == _currentFilters['provider'])
          .toList();
    }

    // Apply date range filter
    final dateRange = _currentFilters['dateRange'] as DateTimeRange?;
    if (dateRange != null) {
      filtered = filtered.where((appointment) {
        final appointmentDate = appointment["date"] as DateTime;
        return appointmentDate
                .isAfter(dateRange.start.subtract(const Duration(days: 1))) &&
            appointmentDate
                .isBefore(dateRange.end.add(const Duration(days: 1)));
      }).toList();
    }

    setState(() {
      _filteredAppointments = filtered;
      _sortAppointmentsByDate();
    });
  }

  void _showFilterBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => FilterBottomSheetWidget(
        currentFilters: _currentFilters,
        onFiltersChanged: _onFiltersChanged,
      ),
    );
  }

  void _clearSearch() {
    setState(() {
      _searchQuery = '';
      _applyFilters();
    });
  }

  void _clearFilters() {
    setState(() {
      _currentFilters = {
        'status': 'Todas',
        'serviceTypes': <String>[],
        'provider': null,
        'dateRange': null,
      };
      _applyFilters();
    });
  }

  Map<String, List<Map<String, dynamic>>> _groupAppointmentsByMonth() {
    final Map<String, List<Map<String, dynamic>>> grouped = {};

    for (final appointment in _filteredAppointments) {
      final monthYear = appointment["monthYear"] as String;
      if (!grouped.containsKey(monthYear)) {
        grouped[monthYear] = [];
      }
      grouped[monthYear]!.add(appointment);
    }

    return grouped;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(
        title: 'Historial de Citas',
        variant: CustomAppBarVariant.withActions,
      ),
      body: Column(
        children: [
          // Tab Bar
          CustomTabBar(
            tabs: const ['Próximas', 'Completadas', 'Historial'],
            controller: _tabController,
            variant: CustomTabBarVariant.pills,
          ),

          // Search Bar
          SearchBarWidget(
            initialQuery: _searchQuery,
            onSearchChanged: _onSearchChanged,
            onFilterTap: _showFilterBottomSheet,
          ),

          // Sync indicator
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
            color: Theme.of(context)
                .colorScheme
                .surfaceContainerHighest
                .withValues(alpha: 0.5),
            child: Text(
              'Última actualización: ${_formatSyncTime(_lastSyncTime)}',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
              textAlign: TextAlign.center,
            ),
          ),

          // Content
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildUpcomingTab(),
                _buildCompletedTab(),
                _buildHistoryTab(),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: const CustomBottomBar(
        currentIndex: 2,
        variant: CustomBottomBarVariant.standard,
      ),
    );
  }

  Widget _buildUpcomingTab() {
    final upcomingAppointments = _filteredAppointments
        .where((appointment) => appointment["status"] == "Pendiente")
        .toList();

    return upcomingAppointments.isEmpty
        ? EmptyStateWidget(
            type: EmptyStateType.noAppointments,
            onActionTap: () =>
                Navigator.pushNamed(context, '/new-appointment-booking'),
          )
        : _buildAppointmentsList(upcomingAppointments);
  }

  Widget _buildCompletedTab() {
    final completedAppointments = _filteredAppointments
        .where((appointment) => appointment["status"] == "Completada")
        .toList();

    return completedAppointments.isEmpty
        ? const EmptyStateWidget(type: EmptyStateType.noFilterResults)
        : _buildAppointmentsList(completedAppointments);
  }

  Widget _buildHistoryTab() {
    if (_filteredAppointments.isEmpty) {
      if (_searchQuery.isNotEmpty) {
        return EmptyStateWidget(
          type: EmptyStateType.noSearchResults,
          searchQuery: _searchQuery,
          onActionTap: _clearSearch,
        );
      } else if (_hasActiveFilters()) {
        return EmptyStateWidget(
          type: EmptyStateType.noFilterResults,
          onActionTap: _clearFilters,
        );
      } else {
        return EmptyStateWidget(
          type: EmptyStateType.noAppointments,
          onActionTap: () =>
              Navigator.pushNamed(context, '/new-appointment-booking'),
        );
      }
    }

    return _buildAppointmentsList(_filteredAppointments);
  }

  Widget _buildAppointmentsList(List<Map<String, dynamic>> appointments) {
    final groupedAppointments = _groupAppointmentsByMonth();

    return RefreshIndicator(
      onRefresh: _refreshAppointments,
      child: CustomScrollView(
        controller: _scrollController,
        slivers: [
          ...groupedAppointments.entries.map((entry) {
            final monthYear = entry.key;
            final monthAppointments = entry.value;

            return SliverList(
              delegate: SliverChildListDelegate([
                MonthSectionHeaderWidget(
                  monthYear: monthYear,
                  appointmentCount: monthAppointments.length,
                ),
                ...monthAppointments.map(
                  (appointment) => AppointmentCardWidget(
                    appointment: appointment,
                    onTap: () => _showAppointmentDetails(appointment),
                    onViewDetails: () => _showAppointmentDetails(appointment),
                    onReschedule: () => _rescheduleAppointment(appointment),
                  ),
                ),
              ]),
            );
          }),

          // Loading more indicator
          if (_isLoadingMore)
            const SliverToBoxAdapter(
              child: Column(
                children: [
                  SkeletonCardWidget(),
                  SkeletonCardWidget(),
                ],
              ),
            ),

          // Bottom padding
          SliverToBoxAdapter(
            child: SizedBox(height: 10.h),
          ),
        ],
      ),
    );
  }

  bool _hasActiveFilters() {
    return _currentFilters['status'] != 'Todas' ||
        (_currentFilters['serviceTypes'] as List).isNotEmpty ||
        _currentFilters['provider'] != null ||
        _currentFilters['dateRange'] != null;
  }

  String _formatSyncTime(DateTime time) {
    final now = DateTime.now();
    final difference = now.difference(time);

    if (difference.inMinutes < 1) {
      return 'Hace unos segundos';
    } else if (difference.inMinutes < 60) {
      return 'Hace ${difference.inMinutes} min';
    } else if (difference.inHours < 24) {
      return 'Hace ${difference.inHours} h';
    } else {
      return '${time.day}/${time.month}/${time.year} ${time.hour}:${time.minute.toString().padLeft(2, '0')}';
    }
  }

  void _showAppointmentDetails(Map<String, dynamic> appointment) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        height: 70.h,
        padding: EdgeInsets.all(4.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Handle bar
            Center(
              child: Container(
                width: 12.w,
                height: 0.5.h,
                decoration: BoxDecoration(
                  color: Theme.of(context)
                      .colorScheme
                      .onSurfaceVariant
                      .withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            SizedBox(height: 3.h),

            // Title
            Text(
              'Detalles de la Cita',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            SizedBox(height: 3.h),

            // Details
            _buildDetailRow('Servicio', appointment["serviceType"] as String),
            _buildDetailRow('Proveedor', appointment["provider"] as String),
            _buildDetailRow('Fecha', appointment["formattedDate"] as String),
            _buildDetailRow('Hora', appointment["time"] as String),
            _buildDetailRow('Estado', appointment["status"] as String),
            if (appointment["reason"] != null)
              _buildDetailRow('Motivo', appointment["reason"] as String),

            const Spacer(),

            // Actions
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cerrar'),
                  ),
                ),
                SizedBox(width: 4.w),
                if (appointment["status"] == "Completada")
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        _rescheduleAppointment(appointment);
                      },
                      child: const Text('Reagendar'),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 1.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 25.w,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }

  void _rescheduleAppointment(Map<String, dynamic> appointment) {
    Navigator.pushNamed(context, '/new-appointment-booking');
  }
}

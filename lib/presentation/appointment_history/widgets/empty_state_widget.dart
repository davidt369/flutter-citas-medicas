import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../widgets/custom_icon_widget.dart';

enum EmptyStateType {
  noAppointments,
  noSearchResults,
  noFilterResults,
}

class EmptyStateWidget extends StatelessWidget {
  final EmptyStateType type;
  final String? searchQuery;
  final VoidCallback? onActionTap;

  const EmptyStateWidget({
    super.key,
    required this.type,
    this.searchQuery,
    this.onActionTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Center(
      child: Padding(
        padding: EdgeInsets.all(8.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 30.w,
              height: 30.w,
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerHighest,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: CustomIconWidget(
                  iconName: _getIconName(),
                  color: colorScheme.onSurfaceVariant.withValues(alpha: 0.6),
                  size: 15.w,
                ),
              ),
            ),
            SizedBox(height: 4.h),
            Text(
              _getTitle(),
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: colorScheme.onSurface,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 2.h),
            Text(
              _getSubtitle(),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            if (_shouldShowAction()) ...[
              SizedBox(height: 4.h),
              ElevatedButton(
                onPressed: onActionTap,
                style: ElevatedButton.styleFrom(
                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
                ),
                child: Text(_getActionText()),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _getIconName() {
    switch (type) {
      case EmptyStateType.noAppointments:
        return 'event_note';
      case EmptyStateType.noSearchResults:
        return 'search_off';
      case EmptyStateType.noFilterResults:
        return 'filter_list_off';
    }
  }

  String _getTitle() {
    switch (type) {
      case EmptyStateType.noAppointments:
        return 'No hay citas';
      case EmptyStateType.noSearchResults:
        return 'Sin resultados';
      case EmptyStateType.noFilterResults:
        return 'No se encontraron citas';
    }
  }

  String _getSubtitle() {
    switch (type) {
      case EmptyStateType.noAppointments:
        return 'Aún no tienes citas programadas.\n¡Agenda tu primera cita!';
      case EmptyStateType.noSearchResults:
        return searchQuery != null && searchQuery!.isNotEmpty
            ? 'No encontramos resultados para "$searchQuery".\nIntenta con otros términos.'
            : 'No encontramos resultados.\nIntenta con otros términos.';
      case EmptyStateType.noFilterResults:
        return 'No hay citas que coincidan con los filtros seleccionados.\nIntenta ajustar los criterios de búsqueda.';
    }
  }

  String _getActionText() {
    switch (type) {
      case EmptyStateType.noAppointments:
        return 'Agendar Cita';
      case EmptyStateType.noSearchResults:
        return 'Limpiar Búsqueda';
      case EmptyStateType.noFilterResults:
        return 'Limpiar Filtros';
    }
  }

  bool _shouldShowAction() {
    return onActionTap != null;
  }
}

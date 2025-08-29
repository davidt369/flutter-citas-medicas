import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../../models/appointment.dart';
import '../../../services/supabase_service.dart';
import '../../new_appointment_booking/new_appointment_booking.dart';

class AppointmentCardWidget extends StatefulWidget {
  final Appointment appointment;
  final VoidCallback? onStatusChanged;

  const AppointmentCardWidget({
    Key? key,
    required this.appointment,
    this.onStatusChanged,
  }) : super(key: key);

  @override
  State<AppointmentCardWidget> createState() => _AppointmentCardWidgetState();
}

class _AppointmentCardWidgetState extends State<AppointmentCardWidget> {
  bool _isLoading = false;

  Color get _statusColor {
    switch (widget.appointment.status) {
      case 'confirmed':
        return Colors.green;
      case 'pending':
        return Colors.orange;
      case 'completed':
        return Colors.blue;
      case 'cancelled':
        return Colors.red;
      case 'no_show':
        return Colors.grey;
      default:
        return Colors.grey;
    }
  }

  IconData get _statusIcon {
    switch (widget.appointment.status) {
      case 'confirmed':
        return Icons.check_circle;
      case 'pending':
        return Icons.schedule;
      case 'completed':
        return Icons.done_all;
      case 'cancelled':
        return Icons.cancel;
      case 'no_show':
        return Icons.person_off;
      default:
        return Icons.help;
    }
  }

  Future<void> _handleCancelAppointment() async {
    if (!widget.appointment.canBeCancelled) {
      _showMessage('This appointment cannot be cancelled', Colors.red);
      return;
    }

    final confirmed = await _showCancellationDialog();
    if (!confirmed) return;

    setState(() {
      _isLoading = true;
    });

    try {
      await SupabaseService.instance.cancelAppointment(widget.appointment.id);

      _showMessage('Appointment cancelled successfully', Colors.green);

      // Notify parent widget about status change
      if (widget.onStatusChanged != null) {
        widget.onStatusChanged!();
      }
    } catch (error) {
      _showMessage(
        error.toString().replaceAll('Exception: ', ''),
        Colors.red,
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<bool> _showCancellationDialog() async {
    return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(
              'Cancel Appointment',
              style: GoogleFonts.inter(
                fontWeight: FontWeight.w600,
              ),
            ),
            content: Text(
              'Are you sure you want to cancel this appointment? This action cannot be undone.',
              style: GoogleFonts.inter(),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: Text(
                  'Keep',
                  style: GoogleFonts.inter(color: Colors.grey),
                ),
              ),
              ElevatedButton(
                onPressed: () => Navigator.of(context).pop(true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                ),
                child: Text(
                  'Cancel',
                  style: GoogleFonts.inter(),
                ),
              ),
            ],
          ),
        ) ??
        false;
  }

  void _showMessage(String message, Color color) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: GoogleFonts.inter(color: Colors.white),
        ),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _handleRescheduleAppointment() {
    if (!widget.appointment.canBeRescheduled) {
      _showMessage('This appointment cannot be rescheduled', Colors.red);
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => NewAppointmentBooking(),
      ),
    ).then((result) {
      if (result == true && widget.onStatusChanged != null) {
        widget.onStatusChanged!();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('MMM dd, yyyy');
    final timeFormat = DateFormat('hh:mm a');

    return Card(
      elevation: 2,
      margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          // Show appointment details
          _showAppointmentDetails();
        },
        child: Padding(
          padding: EdgeInsets.all(4.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header with service name and status
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.appointment.service?.name ?? 'Unknown Service',
                          style: GoogleFonts.inter(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        SizedBox(height: 0.5.h),
                        Text(
                          widget.appointment.serviceProvider?.displayName ??
                              'Unknown Provider',
                          style: GoogleFonts.inter(
                            fontSize: 13.sp,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 2.w,
                      vertical: 0.5.h,
                    ),
                    decoration: BoxDecoration(
                      color: _statusColor.withAlpha(26),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: _statusColor.withAlpha(77),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _statusIcon,
                          size: 12.sp,
                          color: _statusColor,
                        ),
                        SizedBox(width: 1.w),
                        Text(
                          widget.appointment.statusDisplayName,
                          style: GoogleFonts.inter(
                            fontSize: 11.sp,
                            fontWeight: FontWeight.w500,
                            color: _statusColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              SizedBox(height: 2.h),

              // Date and time
              Row(
                children: [
                  Icon(
                    Icons.calendar_today,
                    size: 16.sp,
                    color: Colors.blue,
                  ),
                  SizedBox(width: 2.w),
                  Text(
                    dateFormat.format(widget.appointment.appointmentDateTime),
                    style: GoogleFonts.inter(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w500,
                      color: Colors.black87,
                    ),
                  ),
                  SizedBox(width: 4.w),
                  Icon(
                    Icons.access_time,
                    size: 16.sp,
                    color: Colors.blue,
                  ),
                  SizedBox(width: 2.w),
                  Text(
                    timeFormat.format(widget.appointment.appointmentDateTime),
                    style: GoogleFonts.inter(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w500,
                      color: Colors.black87,
                    ),
                  ),
                ],
              ),

              // Duration and price
              if (widget.appointment.service?.durationMinutes != null ||
                  widget.appointment.totalAmount != null) ...[
                SizedBox(height: 1.h),
                Row(
                  children: [
                    if (widget.appointment.service?.durationMinutes !=
                        null) ...[
                      Icon(
                        Icons.timelapse,
                        size: 16.sp,
                        color: Colors.grey.shade600,
                      ),
                      SizedBox(width: 2.w),
                      Text(
                        widget.appointment.service!.formattedDuration,
                        style: GoogleFonts.inter(
                          fontSize: 13.sp,
                          color: Colors.grey.shade600,
                        ),
                      ),
                      if (widget.appointment.totalAmount != null)
                        SizedBox(width: 4.w),
                    ],
                    if (widget.appointment.totalAmount != null) ...[
                      Icon(
                        Icons.payment,
                        size: 16.sp,
                        color: Colors.green.shade600,
                      ),
                      SizedBox(width: 2.w),
                      Text(
                        '\$${widget.appointment.totalAmount!.toStringAsFixed(2)}',
                        style: GoogleFonts.inter(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w600,
                          color: Colors.green.shade600,
                        ),
                      ),
                    ],
                  ],
                ),
              ],

              // Notes (if available)
              if (widget.appointment.notes != null &&
                  widget.appointment.notes!.isNotEmpty) ...[
                SizedBox(height: 1.h),
                Text(
                  widget.appointment.notes!,
                  style: GoogleFonts.inter(
                    fontSize: 12.sp,
                    color: Colors.grey.shade600,
                    fontStyle: FontStyle.italic,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],

              // Action buttons for upcoming appointments
              if (widget.appointment.isUpcoming) ...[
                SizedBox(height: 2.h),
                Row(
                  children: [
                    if (widget.appointment.canBeRescheduled)
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed:
                              _isLoading ? null : _handleRescheduleAppointment,
                          icon: Icon(
                            Icons.schedule,
                            size: 16.sp,
                          ),
                          label: Text(
                            'Reschedule',
                            style: GoogleFonts.inter(
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.blue,
                            side: BorderSide(color: Colors.blue),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            padding: EdgeInsets.symmetric(vertical: 1.h),
                          ),
                        ),
                      ),
                    if (widget.appointment.canBeRescheduled &&
                        widget.appointment.canBeCancelled)
                      SizedBox(width: 2.w),
                    if (widget.appointment.canBeCancelled)
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed:
                              _isLoading ? null : _handleCancelAppointment,
                          icon: _isLoading
                              ? SizedBox(
                                  width: 12.sp,
                                  height: 12.sp,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                        Colors.white),
                                  ),
                                )
                              : Icon(
                                  Icons.cancel,
                                  size: 16.sp,
                                ),
                          label: Text(
                            _isLoading ? 'Cancelling...' : 'Cancel',
                            style: GoogleFonts.inter(
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            padding: EdgeInsets.symmetric(vertical: 1.h),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  void _showAppointmentDetails() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: EdgeInsets.all(6.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Handle bar
            Center(
              child: Container(
                width: 10.w,
                height: 0.5.h,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),

            SizedBox(height: 3.h),

            // Title
            Text(
              'Appointment Details',
              style: GoogleFonts.inter(
                fontSize: 20.sp,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),

            SizedBox(height: 3.h),

            // Service details
            _buildDetailRow(
              'Service',
              widget.appointment.service?.name ?? 'Unknown Service',
              Icons.medical_services,
            ),

            _buildDetailRow(
              'Provider',
              widget.appointment.serviceProvider?.displayName ??
                  'Unknown Provider',
              Icons.business,
            ),

            _buildDetailRow(
              'Date',
              DateFormat('EEEE, MMMM dd, yyyy')
                  .format(widget.appointment.appointmentDateTime),
              Icons.calendar_today,
            ),

            _buildDetailRow(
              'Time',
              DateFormat('hh:mm a')
                  .format(widget.appointment.appointmentDateTime),
              Icons.access_time,
            ),

            if (widget.appointment.service?.durationMinutes != null)
              _buildDetailRow(
                'Duration',
                widget.appointment.service!.formattedDuration,
                Icons.timelapse,
              ),

            if (widget.appointment.totalAmount != null)
              _buildDetailRow(
                'Total Amount',
                '\$${widget.appointment.totalAmount!.toStringAsFixed(2)}',
                Icons.payment,
              ),

            _buildDetailRow(
              'Status',
              widget.appointment.statusDisplayName,
              _statusIcon,
              valueColor: _statusColor,
            ),

            if (widget.appointment.notes != null &&
                widget.appointment.notes!.isNotEmpty)
              _buildDetailRow(
                'Notes',
                widget.appointment.notes!,
                Icons.note,
                isMultiline: true,
              ),

            SizedBox(height: 4.h),

            // Close button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(vertical: 1.5.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  'Close',
                  style: GoogleFonts.inter(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),

            // Bottom padding for safe area
            SizedBox(height: MediaQuery.of(context).padding.bottom),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(
    String label,
    String value,
    IconData icon, {
    Color? valueColor,
    bool isMultiline = false,
  }) {
    return Padding(
      padding: EdgeInsets.only(bottom: 2.h),
      child: Row(
        crossAxisAlignment:
            isMultiline ? CrossAxisAlignment.start : CrossAxisAlignment.center,
        children: [
          Container(
            width: 8.w,
            height: 8.w,
            decoration: BoxDecoration(
              color: Colors.blue.withAlpha(26),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(
              icon,
              size: 16.sp,
              color: valueColor ?? Colors.blue,
            ),
          ),
          SizedBox(width: 4.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: GoogleFonts.inter(
                    fontSize: 12.sp,
                    color: Colors.grey.shade600,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                SizedBox(height: 0.5.h),
                Text(
                  value,
                  style: GoogleFonts.inter(
                    fontSize: 14.sp,
                    color: valueColor ?? Colors.black87,
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: isMultiline ? null : 2,
                  overflow: isMultiline ? null : TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
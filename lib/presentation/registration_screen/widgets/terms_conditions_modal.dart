import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../widgets/custom_icon_widget.dart';

class TermsConditionsModal extends StatelessWidget {
  const TermsConditionsModal({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      height: 85.h,
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      child: Column(
        children: [
          // Handle bar
          Container(
            margin: EdgeInsets.only(top: 1.h),
            width: 10.w,
            height: 0.5.h,
            decoration: BoxDecoration(
              color: colorScheme.outline.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // Header
          Padding(
            padding: EdgeInsets.all(4.w),
            child: Row(
              children: [
                Text(
                  'Términos y Condiciones',
                  style: GoogleFonts.inter(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                    color: colorScheme.onSurface,
                  ),
                ),
                Spacer(),
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: CustomIconWidget(
                    iconName: 'close',
                    color: colorScheme.onSurfaceVariant,
                    size: 20,
                  ),
                ),
              ],
            ),
          ),

          Divider(
            color: colorScheme.outline.withValues(alpha: 0.2),
            height: 1,
          ),

          // Content
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(4.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSection(
                    context,
                    '1. Aceptación de los Términos',
                    'Al crear una cuenta en AppointmentBooker, usted acepta estar sujeto a estos Términos y Condiciones. Si no está de acuerdo con alguna parte de estos términos, no debe usar nuestra aplicación.',
                  ),
                  _buildSection(
                    context,
                    '2. Uso de la Aplicación',
                    'AppointmentBooker es una plataforma para la gestión y reserva de citas. Usted se compromete a usar la aplicación únicamente para fines legítimos y de acuerdo con estos términos.',
                  ),
                  _buildSection(
                    context,
                    '3. Cuenta de Usuario',
                    'Para usar ciertas funciones de la aplicación, debe crear una cuenta proporcionando información precisa y completa. Usted es responsable de mantener la confidencialidad de su cuenta y contraseña.',
                  ),
                  _buildSection(
                    context,
                    '4. Privacidad y Datos Personales',
                    'Su privacidad es importante para nosotros. Recopilamos y procesamos sus datos personales de acuerdo con nuestra Política de Privacidad. Al usar la aplicación, consiente el procesamiento de sus datos según se describe en dicha política.',
                  ),
                  _buildSection(
                    context,
                    '5. Notificaciones',
                    'Al registrarse, acepta recibir notificaciones push relacionadas con sus citas y el funcionamiento de la aplicación. Puede desactivar estas notificaciones en la configuración de su dispositivo.',
                  ),
                  _buildSection(
                    context,
                    '6. Reserva de Citas',
                    'Las citas están sujetas a disponibilidad. AppointmentBooker se reserva el derecho de cancelar o reprogramar citas en circunstancias excepcionales. Se le notificará con la mayor antelación posible.',
                  ),
                  _buildSection(
                    context,
                    '7. Cancelaciones',
                    'Puede cancelar sus citas a través de la aplicación. Las políticas de cancelación pueden variar según el proveedor de servicios. Se recomienda cancelar con al menos 24 horas de antelación.',
                  ),
                  _buildSection(
                    context,
                    '8. Limitación de Responsabilidad',
                    'AppointmentBooker no será responsable de daños directos, indirectos, incidentales o consecuentes que resulten del uso o la imposibilidad de usar la aplicación.',
                  ),
                  _buildSection(
                    context,
                    '9. Modificaciones',
                    'Nos reservamos el derecho de modificar estos términos en cualquier momento. Las modificaciones entrarán en vigor inmediatamente después de su publicación en la aplicación.',
                  ),
                  _buildSection(
                    context,
                    '10. Contacto',
                    'Si tiene preguntas sobre estos Términos y Condiciones, puede contactarnos a través de la sección de soporte en la aplicación.',
                  ),
                  SizedBox(height: 2.h),
                  Container(
                    padding: EdgeInsets.all(3.w),
                    decoration: BoxDecoration(
                      color: colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        CustomIconWidget(
                          iconName: 'info',
                          color: colorScheme.primary,
                          size: 20,
                        ),
                        SizedBox(width: 3.w),
                        Expanded(
                          child: Text(
                            'Última actualización: 29 de agosto de 2025',
                            style: GoogleFonts.inter(
                              fontSize: 10.sp,
                              fontWeight: FontWeight.w500,
                              color: colorScheme.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 4.h),
                ],
              ),
            ),
          ),

          // Accept button
          Container(
            padding: EdgeInsets.all(4.w),
            decoration: BoxDecoration(
              color: colorScheme.surface,
              border: Border(
                top: BorderSide(
                  color: colorScheme.outline.withValues(alpha: 0.2),
                  width: 1,
                ),
              ),
            ),
            child: SafeArea(
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context, true),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: colorScheme.primary,
                    foregroundColor: colorScheme.onPrimary,
                    padding: EdgeInsets.symmetric(vertical: 2.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    'Acepto los Términos y Condiciones',
                    style: GoogleFonts.inter(
                      fontSize: 12.sp,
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

  Widget _buildSection(BuildContext context, String title, String content) {
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: EdgeInsets.only(bottom: 3.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: GoogleFonts.inter(
              fontSize: 12.sp,
              fontWeight: FontWeight.w600,
              color: colorScheme.onSurface,
            ),
          ),
          SizedBox(height: 1.h),
          Text(
            content,
            style: GoogleFonts.inter(
              fontSize: 11.sp,
              fontWeight: FontWeight.w400,
              color: colorScheme.onSurfaceVariant,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  static Future<bool?> show(BuildContext context) {
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const TermsConditionsModal(),
    );
  }
}

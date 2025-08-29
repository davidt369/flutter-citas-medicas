import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../widgets/custom_icon_widget.dart';

class CountryCodePicker extends StatelessWidget {
  final String selectedCountryCode;
  final ValueChanged<String> onChanged;

  const CountryCodePicker({
    super.key,
    required this.selectedCountryCode,
    required this.onChanged,
  });

  static final List<Map<String, dynamic>> _spanishCountries = [
    {
      'name': 'España',
      'code': '+34',
      'flag': '🇪🇸',
      'countryCode': 'ES',
    },
    {
      'name': 'México',
      'code': '+52',
      'flag': '🇲🇽',
      'countryCode': 'MX',
    },
    {
      'name': 'Argentina',
      'code': '+54',
      'flag': '🇦🇷',
      'countryCode': 'AR',
    },
    {
      'name': 'Colombia',
      'code': '+57',
      'flag': '🇨🇴',
      'countryCode': 'CO',
    },
    {
      'name': 'Chile',
      'code': '+56',
      'flag': '🇨🇱',
      'countryCode': 'CL',
    },
    {
      'name': 'Perú',
      'code': '+51',
      'flag': '🇵🇪',
      'countryCode': 'PE',
    },
    {
      'name': 'Venezuela',
      'code': '+58',
      'flag': '🇻🇪',
      'countryCode': 'VE',
    },
    {
      'name': 'Ecuador',
      'code': '+593',
      'flag': '🇪🇨',
      'countryCode': 'EC',
    },
  ];

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final selectedCountry = _spanishCountries.firstWhere(
      (country) => country['code'] == selectedCountryCode,
      orElse: () => _spanishCountries.first,
    );

    return GestureDetector(
      onTap: () => _showCountryPicker(context),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 2.h),
        decoration: BoxDecoration(
          color: colorScheme.surface,
          border: Border.all(
            color: colorScheme.outline,
            width: 1.0,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              selectedCountry['flag'] as String,
              style: TextStyle(fontSize: 14.sp),
            ),
            SizedBox(width: 2.w),
            Text(
              selectedCountry['code'] as String,
              style: GoogleFonts.inter(
                fontSize: 12.sp,
                fontWeight: FontWeight.w500,
                color: colorScheme.onSurface,
              ),
            ),
            SizedBox(width: 1.w),
            CustomIconWidget(
              iconName: 'keyboard_arrow_down',
              color: colorScheme.onSurfaceVariant,
              size: 16,
            ),
          ],
        ),
      ),
    );
  }

  void _showCountryPicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _CountryPickerModal(
        countries: _spanishCountries,
        selectedCode: selectedCountryCode,
        onSelected: onChanged,
      ),
    );
  }
}

class _CountryPickerModal extends StatefulWidget {
  final List<Map<String, dynamic>> countries;
  final String selectedCode;
  final ValueChanged<String> onSelected;

  const _CountryPickerModal({
    required this.countries,
    required this.selectedCode,
    required this.onSelected,
  });

  @override
  State<_CountryPickerModal> createState() => _CountryPickerModalState();
}

class _CountryPickerModalState extends State<_CountryPickerModal> {
  late List<Map<String, dynamic>> _filteredCountries;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _filteredCountries = widget.countries;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _filterCountries(String query) {
    setState(() {
      if (query.isEmpty) {
        _filteredCountries = widget.countries;
      } else {
        _filteredCountries = widget.countries.where((country) {
          final name = (country['name'] as String).toLowerCase();
          final code = (country['code'] as String).toLowerCase();
          final searchQuery = query.toLowerCase();
          return name.contains(searchQuery) || code.contains(searchQuery);
        }).toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      height: 70.h,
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
                  'Seleccionar país',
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

          // Search field
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 4.w),
            child: TextField(
              controller: _searchController,
              onChanged: _filterCountries,
              decoration: InputDecoration(
                hintText: 'Buscar país...',
                prefixIcon: Padding(
                  padding: EdgeInsets.all(3.w),
                  child: CustomIconWidget(
                    iconName: 'search',
                    color: colorScheme.onSurfaceVariant,
                    size: 20,
                  ),
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: colorScheme.outline),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: colorScheme.outline),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: colorScheme.primary, width: 2),
                ),
              ),
            ),
          ),

          SizedBox(height: 2.h),

          // Countries list
          Expanded(
            child: ListView.separated(
              padding: EdgeInsets.symmetric(horizontal: 4.w),
              itemCount: _filteredCountries.length,
              separatorBuilder: (context, index) => Divider(
                color: colorScheme.outline.withValues(alpha: 0.2),
                height: 1,
              ),
              itemBuilder: (context, index) {
                final country = _filteredCountries[index];
                final isSelected = country['code'] == widget.selectedCode;

                return ListTile(
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 2.w,
                    vertical: 0.5.h,
                  ),
                  leading: Text(
                    country['flag'] as String,
                    style: TextStyle(fontSize: 16.sp),
                  ),
                  title: Text(
                    country['name'] as String,
                    style: GoogleFonts.inter(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w500,
                      color: colorScheme.onSurface,
                    ),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        country['code'] as String,
                        style: GoogleFonts.inter(
                          fontSize: 11.sp,
                          fontWeight: FontWeight.w400,
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                      if (isSelected) ...[
                        SizedBox(width: 2.w),
                        CustomIconWidget(
                          iconName: 'check',
                          color: colorScheme.primary,
                          size: 16,
                        ),
                      ],
                    ],
                  ),
                  onTap: () {
                    widget.onSelected(country['code'] as String);
                    Navigator.pop(context);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

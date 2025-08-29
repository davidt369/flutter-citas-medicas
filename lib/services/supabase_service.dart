import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';


class SupabaseService {
  static SupabaseService? _instance;
  static SupabaseService get instance {
    _instance ??= SupabaseService._internal();
    return _instance!;
  }

  SupabaseService._internal();

  late final SupabaseClient _client;

  SupabaseClient get client => _client;

  static Future<void> initialize() async {
    final supabaseUrl = const String.fromEnvironment('SUPABASE_URL');
    final supabaseAnonKey = const String.fromEnvironment('SUPABASE_ANON_KEY');

    if (supabaseUrl.isEmpty || supabaseAnonKey.isEmpty) {
      throw Exception(
          'SUPABASE_URL and SUPABASE_ANON_KEY must be configured in env.json');
    }

    await Supabase.initialize(
      url: supabaseUrl,
      anonKey: supabaseAnonKey,
      debug: kDebugMode,
    );

    instance._client = Supabase.instance.client;
  }

  // Authentication Methods
  Future<AuthResponse> signUp(String email, String password) async {
    try {
      final response = await _client.auth.signUp(
        email: email,
        password: password,
      );
      return response;
    } catch (error) {
      throw Exception('Sign-up failed: $error');
    }
  }

  Future<AuthResponse> signIn(String email, String password) async {
    try {
      final response = await _client.auth.signInWithPassword(
        email: email,
        password: password,
      );
      return response;
    } catch (error) {
      throw Exception('Sign-in failed: $error');
    }
  }

  Future<void> signOut() async {
    try {
      await _client.auth.signOut();
    } catch (error) {
      throw Exception('Sign-out failed: $error');
    }
  }

  User? get currentUser => _client.auth.currentUser;

  // User Profile Methods
  Future<Map<String, dynamic>?> getUserProfile() async {
    try {
      final userId = currentUser?.id;
      if (userId == null) return null;

      final response = await _client
          .from('user_profiles')
          .select()
          .eq('id', userId)
          .single();

      return response;
    } catch (error) {
      throw Exception('Failed to get user profile: $error');
    }
  }

  Future<Map<String, dynamic>> createUserProfile({
    required String fullName,
    required String phoneNumber,
    String? dateOfBirth,
  }) async {
    try {
      final userId = currentUser?.id;
      if (userId == null) throw Exception('User not authenticated');

      final profileData = {
        'id': userId,
        'email': currentUser!.email!,
        'full_name': fullName,
        'phone_number': phoneNumber,
        'date_of_birth': dateOfBirth,
        'created_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      };

      final response = await _client
          .from('user_profiles')
          .insert(profileData)
          .select()
          .single();

      return response;
    } catch (error) {
      throw Exception('Failed to create user profile: $error');
    }
  }

  Future<Map<String, dynamic>> updateUserProfile({
    String? fullName,
    String? phoneNumber,
    String? dateOfBirth,
  }) async {
    try {
      final userId = currentUser?.id;
      if (userId == null) throw Exception('User not authenticated');

      final updateData = <String, dynamic>{
        'updated_at': DateTime.now().toIso8601String(),
      };

      if (fullName != null) updateData['full_name'] = fullName;
      if (phoneNumber != null) updateData['phone_number'] = phoneNumber;
      if (dateOfBirth != null) updateData['date_of_birth'] = dateOfBirth;

      final response = await _client
          .from('user_profiles')
          .update(updateData)
          .eq('id', userId)
          .select()
          .single();

      return response;
    } catch (error) {
      throw Exception('Failed to update user profile: $error');
    }
  }

  // Service Provider Methods
  Future<List<dynamic>> getServiceProviders() async {
    try {
      final response = await _client
          .from('service_providers')
          .select('*, services!inner(*)')
          .eq('is_active', true)
          .order('name');

      return response;
    } catch (error) {
      throw Exception('Failed to get service providers: $error');
    }
  }

  Future<Map<String, dynamic>?> getServiceProviderById(
      String providerId) async {
    try {
      final response = await _client
          .from('service_providers')
          .select('*, services!inner(*)')
          .eq('id', providerId)
          .eq('is_active', true)
          .single();

      return response;
    } catch (error) {
      throw Exception('Failed to get service provider: $error');
    }
  }

  // Service Methods
  Future<List<dynamic>> getServices() async {
    try {
      final response = await _client
          .from('services')
          .select('*, service_providers!inner(*)')
          .eq('is_active', true)
          .order('name');

      return response;
    } catch (error) {
      throw Exception('Failed to get services: $error');
    }
  }

  Future<List<dynamic>> getServicesByProviderId(String providerId) async {
    try {
      final response = await _client
          .from('services')
          .select()
          .eq('provider_id', providerId)
          .eq('is_active', true)
          .order('name');

      return response;
    } catch (error) {
      throw Exception('Failed to get services: $error');
    }
  }

  // Appointment Methods
  Future<Map<String, dynamic>> createAppointment({
    required String serviceId,
    required String providerId,
    required DateTime appointmentDateTime,
    String? notes,
  }) async {
    try {
      final userId = currentUser?.id;
      if (userId == null) throw Exception('User not authenticated');

      final appointmentData = {
        'user_id': userId,
        'service_id': serviceId,
        'provider_id': providerId,
        'appointment_datetime': appointmentDateTime.toIso8601String(),
        'status': 'pending',
        'notes': notes,
        'created_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      };

      final response = await _client
          .from('appointments')
          .insert(appointmentData)
          .select('*, services(*), service_providers(*)')
          .single();

      return response;
    } catch (error) {
      throw Exception('Failed to create appointment: $error');
    }
  }

  Future<List<dynamic>> getUserAppointments() async {
    try {
      final userId = currentUser?.id;
      if (userId == null) throw Exception('User not authenticated');

      final response = await _client
          .from('appointments')
          .select('*, services(*), service_providers(*)')
          .eq('user_id', userId)
          .order('appointment_datetime', ascending: false);

      return response;
    } catch (error) {
      throw Exception('Failed to get appointments: $error');
    }
  }

  Future<List<dynamic>> getUpcomingAppointments() async {
    try {
      final userId = currentUser?.id;
      if (userId == null) throw Exception('User not authenticated');

      final now = DateTime.now();
      final response = await _client
          .from('appointments')
          .select('*, services(*), service_providers(*)')
          .eq('user_id', userId)
          .gte('appointment_datetime', now.toIso8601String())
          .inFilter(
              'status', ['pending', 'confirmed']).order('appointment_datetime');

      return response;
    } catch (error) {
      throw Exception('Failed to get upcoming appointments: $error');
    }
  }

  Future<Map<String, dynamic>> updateAppointment({
    required String appointmentId,
    DateTime? appointmentDateTime,
    String? status,
    String? notes,
  }) async {
    try {
      final userId = currentUser?.id;
      if (userId == null) throw Exception('User not authenticated');

      final updateData = <String, dynamic>{
        'updated_at': DateTime.now().toIso8601String(),
      };

      if (appointmentDateTime != null) {
        updateData['appointment_datetime'] =
            appointmentDateTime.toIso8601String();
      }
      if (status != null) updateData['status'] = status;
      if (notes != null) updateData['notes'] = notes;

      final response = await _client
          .from('appointments')
          .update(updateData)
          .eq('id', appointmentId)
          .eq('user_id', userId)
          .select('*, services(*), service_providers(*)')
          .single();

      return response;
    } catch (error) {
      throw Exception('Failed to update appointment: $error');
    }
  }

  Future<void> cancelAppointment(String appointmentId) async {
    try {
      final userId = currentUser?.id;
      if (userId == null) throw Exception('User not authenticated');

      await _client
          .from('appointments')
          .update({
            'status': 'cancelled',
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', appointmentId)
          .eq('user_id', userId);
    } catch (error) {
      throw Exception('Failed to cancel appointment: $error');
    }
  }

  // Available Slots Methods
  Future<List<dynamic>> getAvailableSlots({
    required String providerId,
    required DateTime date,
  }) async {
    try {
      final startOfDay = DateTime(date.year, date.month, date.day);
      final endOfDay = DateTime(date.year, date.month, date.day, 23, 59, 59);

      final response = await _client
          .from('available_slots')
          .select()
          .eq('provider_id', providerId)
          .gte('slot_datetime', startOfDay.toIso8601String())
          .lte('slot_datetime', endOfDay.toIso8601String())
          .eq('is_available', true)
          .order('slot_datetime');

      return response;
    } catch (error) {
      throw Exception('Failed to get available slots: $error');
    }
  }

  // Real-time Subscriptions
  RealtimeChannel subscribeToUserAppointments(Function(dynamic) onDataChanged) {
    final userId = currentUser?.id;
    if (userId == null) throw Exception('User not authenticated');

    return _client
        .channel('user_appointments')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'appointments',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'user_id',
            value: userId,
          ),
          callback: onDataChanged,
        )
        .subscribe();
  }

  // Analytics and Statistics
  Future<Map<String, dynamic>> getAppointmentStats() async {
    try {
      final userId = currentUser?.id;
      if (userId == null) throw Exception('User not authenticated');

      // Get total appointments
      final totalResponse = await _client
          .from('appointments')
          .select('id')
          .eq('user_id', userId)
          .count();

      // Get completed appointments
      final completedResponse = await _client
          .from('appointments')
          .select('id')
          .eq('user_id', userId)
          .eq('status', 'completed')
          .count();

      // Get upcoming appointments
      final upcomingResponse = await _client
          .from('appointments')
          .select('id')
          .eq('user_id', userId)
          .inFilter('status', ['pending', 'confirmed'])
          .gte('appointment_datetime', DateTime.now().toIso8601String())
          .count();

      return {
        'total_appointments': totalResponse.count,
        'completed_appointments': completedResponse.count,
        'upcoming_appointments': upcomingResponse.count,
      };
    } catch (error) {
      throw Exception('Failed to get appointment stats: $error');
    }
  }
}

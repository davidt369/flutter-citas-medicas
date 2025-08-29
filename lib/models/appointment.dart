class Appointment {
  final String id;
  final String userId;
  final String serviceId;
  final String providerId;
  final DateTime appointmentDateTime;
  final String status;
  final String? notes;
  final double? totalAmount;
  final DateTime createdAt;
  final DateTime updatedAt;
  final Service? service;
  final ServiceProvider? serviceProvider;

  Appointment({
    required this.id,
    required this.userId,
    required this.serviceId,
    required this.providerId,
    required this.appointmentDateTime,
    required this.status,
    this.notes,
    this.totalAmount,
    required this.createdAt,
    required this.updatedAt,
    this.service,
    this.serviceProvider,
  });

  factory Appointment.fromJson(Map<String, dynamic> json) {
    return Appointment(
      id: json['id'] ?? '',
      userId: json['user_id'] ?? '',
      serviceId: json['service_id'] ?? '',
      providerId: json['provider_id'] ?? '',
      appointmentDateTime: DateTime.parse(json['appointment_datetime']),
      status: json['status'] ?? 'pending',
      notes: json['notes'],
      totalAmount: json['total_amount']?.toDouble(),
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
      service:
          json['services'] != null ? Service.fromJson(json['services']) : null,
      serviceProvider: json['service_providers'] != null
          ? ServiceProvider.fromJson(json['service_providers'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'service_id': serviceId,
      'provider_id': providerId,
      'appointment_datetime': appointmentDateTime.toIso8601String(),
      'status': status,
      'notes': notes,
      'total_amount': totalAmount,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  String get statusDisplayName {
    switch (status) {
      case 'pending':
        return 'Pending';
      case 'confirmed':
        return 'Confirmed';
      case 'completed':
        return 'Completed';
      case 'cancelled':
        return 'Cancelled';
      case 'no_show':
        return 'No Show';
      default:
        return status;
    }
  }

  bool get isUpcoming {
    final now = DateTime.now();
    return appointmentDateTime.isAfter(now) &&
        (status == 'pending' || status == 'confirmed');
  }

  bool get isPast {
    return appointmentDateTime.isBefore(DateTime.now());
  }

  bool get canBeCancelled {
    final now = DateTime.now();
    final hoursDifference = appointmentDateTime.difference(now).inHours;
    return hoursDifference > 24 &&
        (status == 'pending' || status == 'confirmed');
  }

  bool get canBeRescheduled {
    final now = DateTime.now();
    final hoursDifference = appointmentDateTime.difference(now).inHours;
    return hoursDifference > 4 &&
        (status == 'pending' || status == 'confirmed');
  }

  Appointment copyWith({
    String? id,
    String? userId,
    String? serviceId,
    String? providerId,
    DateTime? appointmentDateTime,
    String? status,
    String? notes,
    double? totalAmount,
    DateTime? createdAt,
    DateTime? updatedAt,
    Service? service,
    ServiceProvider? serviceProvider,
  }) {
    return Appointment(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      serviceId: serviceId ?? this.serviceId,
      providerId: providerId ?? this.providerId,
      appointmentDateTime: appointmentDateTime ?? this.appointmentDateTime,
      status: status ?? this.status,
      notes: notes ?? this.notes,
      totalAmount: totalAmount ?? this.totalAmount,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      service: service ?? this.service,
      serviceProvider: serviceProvider ?? this.serviceProvider,
    );
  }
}

class Service {
  final String id;
  final String providerId;
  final String name;
  final String? description;
  final int durationMinutes;
  final double? price;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;

  Service({
    required this.id,
    required this.providerId,
    required this.name,
    this.description,
    required this.durationMinutes,
    this.price,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Service.fromJson(Map<String, dynamic> json) {
    return Service(
      id: json['id'] ?? '',
      providerId: json['provider_id'] ?? '',
      name: json['name'] ?? '',
      description: json['description'],
      durationMinutes: json['duration_minutes'] ?? 60,
      price: json['price']?.toDouble(),
      isActive: json['is_active'] ?? true,
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
    );
  }

  String get formattedPrice {
    return price != null
        ? '\$${price!.toStringAsFixed(2)}'
        : 'Price on request';
  }

  String get formattedDuration {
    if (durationMinutes < 60) {
      return '$durationMinutes min';
    } else {
      final hours = durationMinutes ~/ 60;
      final minutes = durationMinutes % 60;
      if (minutes == 0) {
        return '${hours}h';
      } else {
        return '${hours}h ${minutes}min';
      }
    }
  }
}

class ServiceProvider {
  final String id;
  final String? userId;
  final String name;
  final String? businessName;
  final String? description;
  final String? address;
  final String? phoneNumber;
  final String? email;
  final bool isActive;
  final double rating;
  final int totalReviews;
  final DateTime createdAt;
  final DateTime updatedAt;

  ServiceProvider({
    required this.id,
    this.userId,
    required this.name,
    this.businessName,
    this.description,
    this.address,
    this.phoneNumber,
    this.email,
    required this.isActive,
    required this.rating,
    required this.totalReviews,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ServiceProvider.fromJson(Map<String, dynamic> json) {
    return ServiceProvider(
      id: json['id'] ?? '',
      userId: json['user_id'],
      name: json['name'] ?? '',
      businessName: json['business_name'],
      description: json['description'],
      address: json['address'],
      phoneNumber: json['phone_number'],
      email: json['email'],
      isActive: json['is_active'] ?? true,
      rating: (json['rating'] ?? 0.0).toDouble(),
      totalReviews: json['total_reviews'] ?? 0,
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
    );
  }

  String get displayName => businessName ?? name;

  String get formattedRating {
    return rating > 0 ? rating.toStringAsFixed(1) : 'No rating';
  }

  String get reviewsText {
    if (totalReviews == 0) return 'No reviews';
    if (totalReviews == 1) return '1 review';
    return '$totalReviews reviews';
  }
}

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

// ─────────────────────────────────────────────────────────────
//  ENUMS
// ─────────────────────────────────────────────────────────────

enum ApprovalStatus { pending, approved, rejected }

enum AppointmentStatus { /*newRequest,*/ upcoming, completed, shifted }

enum AvailabilityStatus { online, offline, busy }

extension ApprovalStatusX on ApprovalStatus {
  String get label {
    switch (this) {
      case ApprovalStatus.pending:  return 'Pending Review';
      case ApprovalStatus.approved: return 'Approved';
      case ApprovalStatus.rejected: return 'Rejected';
    }
  }
  Color get color {
    switch (this) {
      case ApprovalStatus.pending:  return const Color(0xFFF39C12);
      case ApprovalStatus.approved: return const Color(0xFF2ECC71);
      case ApprovalStatus.rejected: return const Color(0xFFE74C3C);
    }
  }
}

extension AppointmentStatusX on AppointmentStatus {
  String get label {
    switch (this) {
      // case AppointmentStatus.newRequest: return 'New Request';
      case AppointmentStatus.upcoming:   return 'Upcoming';
      case AppointmentStatus.completed:  return 'Completed';
      case AppointmentStatus.shifted:    return 'Shifted';
    }
  }
  Color get color {
    switch (this) {
      // case AppointmentStatus.newRequest: return const Color(0xFFF39C12);
      case AppointmentStatus.upcoming:   return const Color(0xFF1976D2);
      case AppointmentStatus.completed:  return const Color(0xFF2ECC71);
      case AppointmentStatus.shifted:    return const Color(0xFFE74C3C);
    }
  }
}

// ─────────────────────────────────────────────────────────────
//  DOCTOR MODEL
// ─────────────────────────────────────────────────────────────

class DoctorModel {
  final String id;
  final String fullName;
  final String email;
  final String phone;
  final String specialization;
  final int experienceYears;
  final double consultationFee;
  final ApprovalStatus approvalStatus;
  final AvailabilityStatus availabilityStatus;
  final String? profileImageUrl;
  final String? bio;
  final List<String> qualifications;
  final double rating;
  final int totalPatients;

  const DoctorModel({
    required this.id,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.specialization,
    required this.experienceYears,
    required this.consultationFee,
    required this.approvalStatus,
    this.availabilityStatus = AvailabilityStatus.online,
    this.profileImageUrl,
    this.bio,
    this.qualifications = const [],
    this.rating = 0.0,
    this.totalPatients = 0,
  });

  /// For API integration: parse from JSON
  factory DoctorModel.fromJson(Map<String, dynamic> json) {
    return DoctorModel(
      id: json['id']?.toString() ?? '',
      fullName: json['full_name'] ?? json['name'] ?? 'Unknown',
      email: json['email'] ?? '',
      phone: json['phone']?.toString() ?? '',
      specialization: json['specialization'] ?? 'N/A',
      experienceYears: int.tryParse(json['experience_years']?.toString() ?? '0') ?? 0,
      consultationFee: double.tryParse(json['consultation_fee']?.toString() ?? '0') ?? 0.0,
      approvalStatus: ApprovalStatus.values.firstWhere(
        (e) => e.name == (json['approval_status'] ?? json['status']),
        orElse: () => ApprovalStatus.pending,
      ),
      availabilityStatus: AvailabilityStatus.values.firstWhere(
        (e) => e.name == json['availability_status'],
        orElse: () => AvailabilityStatus.offline,
      ),
      profileImageUrl: json['profile_image_url'] ?? json['profile_img'],
      bio: json['bio'],
      qualifications: [],
      rating: double.tryParse(json['rating']?.toString() ?? '0') ?? 0.0,
      totalPatients: int.tryParse(json['total_patients']?.toString() ?? '0') ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'full_name': fullName,
    'email': email,
    'phone': phone,
    'specialization': specialization,
    'experience_years': experienceYears,
    'consultation_fee': consultationFee,
    'approval_status': approvalStatus.name,
    'availability_status': availabilityStatus.name,
    'profile_image_url': profileImageUrl,
    'bio': bio,
    'qualifications': qualifications,
    'rating': rating,
    'total_patients': totalPatients,
  };

  DoctorModel copyWith({
    String? fullName, String? phone, String? specialization,
    int? experienceYears, double? consultationFee,
    AvailabilityStatus? availabilityStatus, String? bio, String? profileImageUrl,
  }) {
    return DoctorModel(
      id: id, email: email,
      fullName: fullName ?? this.fullName,
      phone: phone ?? this.phone,
      specialization: specialization ?? this.specialization,
      experienceYears: experienceYears ?? this.experienceYears,
      consultationFee: consultationFee ?? this.consultationFee,
      approvalStatus: approvalStatus,
      availabilityStatus: availabilityStatus ?? this.availabilityStatus,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      bio: bio ?? this.bio,
      qualifications: qualifications,
      rating: rating,
      totalPatients: totalPatients,
    );
  }

  String get initials {
    final parts = fullName.trim().split(' ');
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    return fullName.isNotEmpty ? fullName[0].toUpperCase() : 'D';
  }
}

// ─────────────────────────────────────────────────────────────
//  PATIENT MODEL (minimal, for appointments)
// ─────────────────────────────────────────────────────────────

class PatientModel {
  final String id;
  final String name;
  final int age;
  final String gender;
  final String? profileImageUrl;
  final String? phone;

  const PatientModel({
    required this.id,
    required this.name,
    required this.age,
    required this.gender,
    this.profileImageUrl,
    this.phone,
  });

  factory PatientModel.fromJson(Map<String, dynamic> json) => PatientModel(
    id: json['id'] as String,
    name: json['name'] as String,
    age: json['age'] as int,
    gender: json['gender'] as String,
    profileImageUrl: json['profile_image_url'] as String?,
    phone: json['phone'] as String?,
  );

  String get initials {
    final parts = name.trim().split(' ');
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    return name.isNotEmpty ? name[0].toUpperCase() : 'P';
  }
}

// ─────────────────────────────────────────────────────────────
//  APPOINTMENT MODEL
// ─────────────────────────────────────────────────────────────

class AppointmentModel {
  final String id;
  final PatientModel patient;
  final DateTime appointmentDate;
  final TimeOfDay startTime;
  final TimeOfDay endTime;
  final AppointmentStatus status;
  final String? notes;
  final double fee;
  final String type; // 'in-person' | 'video'

  const AppointmentModel({
    required this.id,
    required this.patient,
    required this.appointmentDate,
    required this.startTime,
    required this.endTime,
    required this.status,
    required this.fee,
    this.notes,
    this.type = 'in-person',
  });

  AppointmentModel copyWith({
    String? id,
    PatientModel? patient,
    DateTime? appointmentDate,
    TimeOfDay? startTime,
    TimeOfDay? endTime,
    AppointmentStatus? status,
    String? notes,
    double? fee,
    String? type,
  }) {
    return AppointmentModel(
      id: id ?? this.id,
      patient: patient ?? this.patient,
      appointmentDate: appointmentDate ?? this.appointmentDate,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      status: status ?? this.status,
      notes: notes ?? this.notes,
      fee: fee ?? this.fee,
      type: type ?? this.type,
    );
  }

  String get formattedDate =>
      DateFormat('MMM dd, yyyy').format(appointmentDate);

  String get formattedTime {
    String fmt(TimeOfDay t) {
      final h = t.hourOfPeriod == 0 ? 12 : t.hourOfPeriod;
      final m = t.minute.toString().padLeft(2, '0');
      final p = t.period == DayPeriod.am ? 'AM' : 'PM';
      return '$h:$m $p';
    }
    return '${fmt(startTime)} – ${fmt(endTime)}';
  }

  bool get isToday {
    final now = DateTime.now();
    return appointmentDate.year == now.year &&
        appointmentDate.month == now.month &&
        appointmentDate.day == now.day;
  }
}

// ─────────────────────────────────────────────────────────────
//  SLOT MODEL
// ─────────────────────────────────────────────────────────────

class SlotModel {
  final String id;
  final DateTime date;
  final TimeOfDay startTime;
  final TimeOfDay endTime;
  final bool isBooked;

  const SlotModel({
    required this.id,
    required this.date,
    required this.startTime,
    required this.endTime,
    this.isBooked = false,
  });

  String get formattedDate => DateFormat('MMM dd, yyyy').format(date);

  String _formatTime(TimeOfDay t) {
    final h = t.hourOfPeriod == 0 ? 12 : t.hourOfPeriod;
    final m = t.minute.toString().padLeft(2, '0');
    final p = t.period == DayPeriod.am ? 'AM' : 'PM';
    return '$h:$m $p';
  }

  String get formattedStartTime => _formatTime(startTime);
  String get formattedEndTime   => _formatTime(endTime);
  String get timeRange => '$formattedStartTime – $formattedEndTime';
}

// ─────────────────────────────────────────────────────────────
//  EARNINGS MODEL
// ─────────────────────────────────────────────────────────────

class EarningsModel {
  final double todayEarnings;
  final double weeklyEarnings;
  final double monthlyEarnings;
  final double totalEarnings;
  final int completedAppointments;
  final List<DailyEarning> weeklyBreakdown;

  const EarningsModel({
    required this.todayEarnings,
    required this.weeklyEarnings,
    required this.monthlyEarnings,
    required this.totalEarnings,
    required this.completedAppointments,
    this.weeklyBreakdown = const [],
  });
}

class DailyEarning {
  final String day;
  final double amount;
  const DailyEarning({required this.day, required this.amount});
}

// ─────────────────────────────────────────────────────────────
//  SUBSCRIPTION PLAN MODEL
// ─────────────────────────────────────────────────────────────

class SubscriptionPlanModel {
  final int id;
  final String name;
  final String price;
  final String billingCycle;
  final String durationDays;

  const SubscriptionPlanModel({
    required this.id,
    required this.name,
    required this.price,
    required this.billingCycle,
    required this.durationDays,
  });

  factory SubscriptionPlanModel.fromJson(Map<String, dynamic> json) {
    return SubscriptionPlanModel(
      id: int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      name: json['name']?.toString() ?? 'Plan',
      price: json['price']?.toString() ?? '0.00',
      billingCycle: json['billing_cycle']?.toString() ?? 'monthly',
      durationDays: json['duration_days']?.toString() ?? '30',
    );
  }
}

class UserSubscriptionModel {
  final int? id;
  final String planName;
  final String billingCycle;
  final String status;
  final String? startDate;
  final String? endDate;

  const UserSubscriptionModel({
    this.id,
    required this.planName,
    required this.billingCycle,
    required this.status,
    this.startDate,
    this.endDate,
  });

  factory UserSubscriptionModel.fromJson(Map<String, dynamic> json) {
    // Attempt to drill down if the plan details are nested
    final planObj = json['plan'] ?? json;
    return UserSubscriptionModel(
      id: int.tryParse(json['id']?.toString() ?? '0'),
      planName: json['plan_name']?.toString() ?? planObj['name']?.toString() ?? 'Unknown Plan',
      billingCycle: json['billing_cycle']?.toString() ?? planObj['billing_cycle']?.toString() ?? 'unknown',
      status: json['status']?.toString() ?? 'active',
      startDate: json['start_date']?.toString(),
      endDate: json['end_date']?.toString() ?? json['valid_until']?.toString(),
    );
  }
}

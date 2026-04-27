import 'user_model.dart';

class ServiceRequestModel {
  final int id;
  final int createdBy;
  final String title;
  final String description;
  final String city;
  final String specialty;
  final DateTime? scheduledAt;
  final double? fee;
  final String status;
  final int? acceptedBy;
  final DateTime? acceptedAt;
  final DateTime createdAt;
  final UserModel? creator;
  final UserModel? acceptedByUser;

  const ServiceRequestModel({
    required this.id,
    required this.createdBy,
    required this.title,
    required this.description,
    required this.city,
    required this.specialty,
    this.scheduledAt,
    this.fee,
    required this.status,
    this.acceptedBy,
    this.acceptedAt,
    required this.createdAt,
    this.creator,
    this.acceptedByUser,
  });

  factory ServiceRequestModel.fromJson(Map<String, dynamic> json) {
    return ServiceRequestModel(
      id: json['id'] as int,
      createdBy: json['created_by'] as int,
      title: json['title'] as String,
      description: json['description'] as String,
      city: json['city'] as String,
      specialty: json['specialty'] as String,
      scheduledAt: json['scheduled_at'] != null
          ? DateTime.tryParse(json['scheduled_at'] as String)
          : null,
      fee: json['fee'] != null ? double.tryParse(json['fee'].toString()) : null,
      status: json['status'] as String,
      acceptedBy: json['accepted_by'] as int?,
      acceptedAt: json['accepted_at'] != null
          ? DateTime.tryParse(json['accepted_at'] as String)
          : null,
      createdAt: DateTime.parse(json['created_at'] as String),
      creator: json['creator'] != null
          ? UserModel.fromJson(json['creator'] as Map<String, dynamic>)
          : null,
      acceptedByUser: json['accepted_by_user'] != null
          ? UserModel.fromJson(json['accepted_by_user'] as Map<String, dynamic>)
          : null,
    );
  }

  String get statusLabel {
    switch (status) {
      case 'open':
        return 'متاح';
      case 'in_progress':
        return 'قيد التنفيذ';
      case 'completed':
        return 'مكتمل';
      case 'canceled':
        return 'ملغي';
      default:
        return status;
    }
  }

  bool get isOpen => status == 'open';
  bool get isInProgress => status == 'in_progress';
  bool get isCompleted => status == 'completed';
  bool get isCanceled => status == 'canceled';
}

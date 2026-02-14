import '../../../../features/university/data/models/university_model.dart';
import '../../../../features/auth/data/models/user_model.dart';

class ApplicationModel {
  final String id;
  final String status;
  final String? notes;
  final UniversityModel? university;
  final UserModel? student;
  final DateTime dateApplied;

  ApplicationModel({
    required this.id,
    required this.status,
    this.notes,
    this.university,
    this.student,
    required this.dateApplied,
  });

  factory ApplicationModel.fromJson(Map<String, dynamic> json) {
    return ApplicationModel(
      id: json['_id'] ?? '',
      status: json['status'] ?? 'pending',
      notes: json['notes'],
      university: json['university'] != null && json['university'] is Map<String, dynamic>
          ? UniversityModel.fromJson(json['university'])
          : null,
      student: json['student'] != null && json['student'] is Map<String, dynamic>
          ? UserModel.fromJson(json['student'])
          : null,
      dateApplied: json['createdAt'] != null 
          ? DateTime.parse(json['createdAt']) 
          : DateTime.now(),
    );
  }
}

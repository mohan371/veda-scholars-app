import 'package:equatable/equatable.dart';

class UniversityModel extends Equatable {
  final String id;
  final String name;
  final String country;
  final String description;
  final double tuitionFee;
  final num? ranking;
  final String? city;
  final List<String> courses;
  final List<String> intakeMonths;
  final bool isActive;
  final String? logoUrl;
  final String? backgroundImageUrl;
  final num? matchScore; // Added for recommendations
  final List<String>? matchReasons; // Added for recommendations

  const UniversityModel({
    required this.id,
    required this.name,
    required this.country,
    required this.description,
    required this.tuitionFee,
    this.ranking,
    this.city,
    this.courses = const [],
    this.intakeMonths = const [],
    this.isActive = true,
    this.logoUrl,
    this.backgroundImageUrl,
    this.matchScore,
    this.matchReasons,
  });

  factory UniversityModel.fromJson(Map<String, dynamic> json) {
    return UniversityModel(
      id: json['_id'] ?? '',
      name: json['name'] ?? '',
      country: json['country'] ?? '',
      description: json['description'] ?? '',
      tuitionFee: (json['tuitionFee'] ?? 0).toDouble(),
      ranking: json['ranking'],
      city: json['city'],
      courses: List<String>.from(json['courses'] ?? []),
      intakeMonths: List<String>.from(json['intakeMonths'] ?? []),
      isActive: json['isActive'] ?? true,
      logoUrl: json['logoUrl'],
      backgroundImageUrl: json['backgroundImageUrl'],
      matchScore: json['matchScore'],
      matchReasons: json['matchReasons'] != null ? List<String>.from(json['matchReasons']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'name': name,
      'country': country,
      'description': description,
      'tuitionFee': tuitionFee,
      'ranking': ranking,
      'city': city,
      'courses': courses,
      'intakeMonths': intakeMonths,
      'isActive': isActive,
      'logoUrl': logoUrl,
      'backgroundImageUrl': backgroundImageUrl,
      'matchScore': matchScore,
      'matchReasons': matchReasons,
    };
  }
  
  @override
  List<Object?> get props => [id, name, country, description, tuitionFee, ranking, city, courses, intakeMonths, isActive, logoUrl, backgroundImageUrl, matchScore, matchReasons];
}

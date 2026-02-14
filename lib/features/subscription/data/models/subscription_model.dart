import 'package:equatable/equatable.dart';

class SubscriptionModel extends Equatable {
  final String id;
  final String plan;
  final bool isActive;
  final DateTime? startDate;
  final DateTime? endDate;

  const SubscriptionModel({
    required this.id,
    required this.plan,
    required this.isActive,
    this.startDate,
    this.endDate,
  });

  factory SubscriptionModel.fromJson(Map<String, dynamic> json) {
    return SubscriptionModel(
      id: json['_id'] ?? '',
      plan: json['plan'] ?? 'free',
      isActive: json['isActive'] ?? false,
      startDate: json['startDate'] != null ? DateTime.parse(json['startDate']) : null,
      endDate: json['endDate'] != null ? DateTime.parse(json['endDate']) : null,
    );
  }

  @override
  List<Object?> get props => [id, plan, isActive, startDate, endDate];
}

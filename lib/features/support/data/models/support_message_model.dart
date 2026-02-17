import 'package:equatable/equatable.dart';
import '../../../auth/data/models/user_model.dart';

class SupportMessageModel extends Equatable {
  final String id;
  final String conversationId;
  final UserModel? sender;
  final String senderRole; // 'user' or 'admin'
  final String message;
  final DateTime createdAt;

  const SupportMessageModel({
    required this.id,
    required this.conversationId,
    this.sender,
    required this.senderRole,
    required this.message,
    required this.createdAt,
  });

  factory SupportMessageModel.fromJson(Map<String, dynamic> json) {
    return SupportMessageModel(
      id: json['_id'] ?? '',
      conversationId: json['conversationId'] ?? '',
      sender: json['sender'] != null && json['sender'] is Map<String, dynamic>
          ? UserModel.fromJson(json['sender'])
          : null, // Might be string ID if not populated
      senderRole: json['senderRole'] ?? 'user',
      message: json['message'] ?? '',
      createdAt: json['createdAt'] != null 
          ? DateTime.parse(json['createdAt']) 
          : DateTime.now(),
    );
  }

  @override
  List<Object?> get props => [id, conversationId, sender, senderRole, message, createdAt];
}

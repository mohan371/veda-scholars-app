import 'package:equatable/equatable.dart';
import '../../../auth/data/models/user_model.dart';

class ConversationModel extends Equatable {
  final String id;
  final UserModel? user; // Nullable if admin viewing list and user deleted, or simplified view
  final String role;
  final String? lastMessage;
  final DateTime lastMessageAt;
  final int unreadByAdmin;
  final int unreadByUser;

  const ConversationModel({
    required this.id,
    this.user,
    required this.role,
    this.lastMessage,
    required this.lastMessageAt,
    required this.unreadByAdmin,
    required this.unreadByUser,
  });

  factory ConversationModel.fromJson(Map<String, dynamic> json) {
    return ConversationModel(
      id: json['_id'] ?? '',
      user: json['user'] != null ? UserModel.fromJson(json['user']) : null,
      role: json['role'] ?? 'student',
      lastMessage: json['lastMessage'],
      lastMessageAt: json['lastMessageAt'] != null 
          ? DateTime.parse(json['lastMessageAt']) 
          : DateTime.now(),
      unreadByAdmin: json['unreadByAdmin'] ?? 0,
      unreadByUser: json['unreadByUser'] ?? 0,
    );
  }

  @override
  List<Object?> get props => [id, user, role, lastMessage, lastMessageAt, unreadByAdmin, unreadByUser];
}

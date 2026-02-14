import '../../../auth/data/models/user_model.dart';

class ConversationModel {
  final String id;
  final List<UserModel> participants;
  final MessagePreview? lastMessage;
  final Map<String, int> unreadCounts;
  final String status;
  final DateTime updatedAt;

  ConversationModel({
    required this.id,
    required this.participants,
    this.lastMessage,
    required this.unreadCounts,
    required this.status,
    required this.updatedAt,
  });

  factory ConversationModel.fromJson(Map<String, dynamic> json) {
    return ConversationModel(
      id: json['_id'],
      participants: (json['participants'] as List?)
              ?.map((p) => UserModel.fromJson(p))
              .toList() ??
          [],
      lastMessage: json['lastMessage'] != null
          ? MessagePreview.fromJson(json['lastMessage'])
          : null,
      unreadCounts: Map<String, int>.from(json['unreadCounts'] ?? {}),
      status: json['status'] ?? 'active',
      updatedAt: DateTime.parse(json['updatedAt']),
    );
  }
}

class MessagePreview {
  final String content;
  final String senderId;
  final DateTime createdAt;
  final String type;

  MessagePreview({
    required this.content,
    required this.senderId,
    required this.createdAt,
    required this.type,
  });

  factory MessagePreview.fromJson(Map<String, dynamic> json) {
    return MessagePreview(
      content: json['content'] ?? '',
      senderId: json['sender'] is Map ? json['sender']['_id'] : json['sender'],
      createdAt: DateTime.parse(json['createdAt']),
      type: json['type'] ?? 'text',
    );
  }
}

import '../../../auth/data/models/user_model.dart';

class MessageModel {
  final String id;
  final String conversationId;
  final UserModel sender;
  final String content;
  final String type;
  final String? fileUrl;
  final String status;
  final DateTime createdAt;

  MessageModel({
    required this.id,
    required this.conversationId,
    required this.sender,
    required this.content,
    required this.type,
    this.fileUrl,
    required this.status,
    required this.createdAt,
  });

  MessageModel copyWith({
    String? id,
    String? conversationId,
    UserModel? sender,
    String? content,
    String? type,
    String? fileUrl,
    String? status,
    DateTime? createdAt,
  }) {
    return MessageModel(
      id: id ?? this.id,
      conversationId: conversationId ?? this.conversationId,
      sender: sender ?? this.sender,
      content: content ?? this.content,
      type: type ?? this.type,
      fileUrl: fileUrl ?? this.fileUrl,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  factory MessageModel.fromJson(Map<String, dynamic> json) {
    return MessageModel(
      id: json['_id'],
      conversationId: json['conversationId'],
      sender: UserModel.fromJson(json['sender']),
      content: json['content'],
      type: json['type'] ?? 'text',
      fileUrl: json['fileUrl'],
      status: json['status'] ?? 'sent',
      createdAt: DateTime.parse(json['createdAt']),
    );
  }
}

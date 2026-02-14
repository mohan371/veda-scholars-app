import 'package:equatable/equatable.dart';

class MessageModel extends Equatable {
  final String id;
  final String sender;
  final String receiver;
  final String content;
  final bool isRead;
  final DateTime createdAt;
  final String? tenantId;

  const MessageModel({
    required this.id,
    required this.sender,
    required this.receiver,
    required this.content,
    required this.isRead,
    required this.createdAt,
    this.tenantId,
  });

  factory MessageModel.fromJson(Map<String, dynamic> json) {
    return MessageModel(
      id: json['_id'] ?? '',
      sender: json['sender'] is String ? json['sender'] : (json['sender']['_id'] ?? ''),
      receiver: json['receiver'] is String ? json['receiver'] : (json['receiver']['_id'] ?? ''),
      content: json['content'] ?? '',
      isRead: json['isRead'] ?? false,
      createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt']) : DateTime.now(),
      tenantId: json['tenantId'],
    );
  }

  @override
  List<Object?> get props => [id, sender, receiver, content, isRead, createdAt, tenantId];
}

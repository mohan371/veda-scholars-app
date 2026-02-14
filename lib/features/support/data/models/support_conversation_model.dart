class SupportConversationModel {
  final String id;
  final String userId;
  final String userType;
  final String status;
  final String priority;
  final DateTime lastMessageAt;
  final DateTime createdAt;
  final DateTime? closedAt;

  SupportConversationModel({
    required this.id,
    required this.userId,
    required this.userType,
    required this.status,
    required this.priority,
    required this.lastMessageAt,
    required this.createdAt,
    this.closedAt,
  });

  factory SupportConversationModel.fromJson(Map<String, dynamic> json) {
    return SupportConversationModel(
      id: json['_id'] ?? '',
      userId: json['userId'] is String ? json['userId'] : (json['userId']['_id'] ?? ''),
      userType: json['userType'] ?? 'student',
      status: json['status'] ?? 'open',
      priority: json['priority'] ?? 'normal',
      lastMessageAt: json['lastMessageAt'] != null 
          ? DateTime.parse(json['lastMessageAt']) 
          : DateTime.now(),
      createdAt: json['createdAt'] != null 
          ? DateTime.parse(json['createdAt']) 
          : DateTime.now(),
      closedAt: json['closedAt'] != null ? DateTime.parse(json['closedAt']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'userId': userId,
      'userType': userType,
      'status': status,
      'priority': priority,
      'lastMessageAt': lastMessageAt.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
      'closedAt': closedAt?.toIso8601String(),
    };
  }
}

class UserModel {
  final String id;
  final String name;
  final String email;
  final String role;
  final String token;
  final bool isApproved;
  final String? tenantId;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.token,
    this.isApproved = true, // Default to true for non-partners or legacy
    this.tenantId,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['_id'] ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      role: json['role'] ?? '',
      token: json['token'] ?? '',
      isApproved: json['isApproved'] ?? true,
      tenantId: json['tenantId'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'name': name,
      'email': email,
      'role': role,
      'token': token,
      'isApproved': isApproved,
    };
  }

  UserModel copyWith({
    String? id,
    String? name,
    String? email,
    String? role,
    String? token,
    bool? isApproved,
    String? tenantId,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      role: role ?? this.role,
      token: token ?? this.token,
      isApproved: isApproved ?? this.isApproved,
      tenantId: tenantId ?? this.tenantId,
    );
  }
}

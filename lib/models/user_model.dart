class UserModel {
  final String id;
  final String name;
  final String email;
  final String role; // 'pilot', 'field_officer', 'sales_officer', 'owner_admin'
  final String? phone;
  final String? avatarUrl;

  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.phone,
    this.avatarUrl,
  });

  String get roleDisplayName {
    switch (role.toLowerCase()) {
      case 'pilot':
        return 'Pilot';
      case 'field_officer':
        return 'Field Officer';
      case 'sales_officer':
        return 'Sales Officer';
      case 'owner_admin':
      case 'owner':
      case 'admin':
        return 'Owner / Admin';
      default:
        return 'User';
    }
  }

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['_id'] ?? json['id'] ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      role: json['role'] ?? 'pilot',
      phone: json['phone'],
      avatarUrl: json['avatarUrl'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'role': role,
      'phone': phone,
      'avatarUrl': avatarUrl,
    };
  }
}

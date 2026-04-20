class AdminModel {
  final String email;
  final String? password;
  final String name;
  final String role;
  final String? photo;
  final String? id;
  final String? status;

  AdminModel({
    required this.email,
    this.password,
    required this.name,
    required this.role,
    this.photo,
    this.id,
    this.status,
  });

  factory AdminModel.fromJson(Map<String, dynamic> json) {
    return AdminModel(
      email: json['email'] ?? '',
      password: json['password'],
      name: json['name'] ?? '',
      role: json['role'] ?? 'admin',
      photo: json['photo'],
      id: json['id'],
      status: json['status'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'email': email,
      if (password != null) 'password': password,
      'name': name,
      'role': role,
      if (photo != null) 'photo': photo,
      if (id != null) 'id': id,
      if (status != null) 'status': status,
    };
  }
}

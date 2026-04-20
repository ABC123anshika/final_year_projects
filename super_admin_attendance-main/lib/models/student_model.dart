class StudentModel {
  final String id;
  final String name;
  final String email;
  final String status;
  final String? photo;

  StudentModel({
    required this.id,
    required this.name,
    required this.email,
    required this.status,
    this.photo,
  });

  factory StudentModel.fromJson(Map<String, dynamic> json) {
    return StudentModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      status: json['status'] ?? 'active',
      photo: json['photo'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'status': status,
      if (photo != null) 'photo': photo,
    };
  }
}

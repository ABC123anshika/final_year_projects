class LogModel {
  final String id;
  final String title;
  final String description;
  final String timestamp;

  LogModel({
    required this.id,
    required this.title,
    required this.description,
    required this.timestamp,
  });

  factory LogModel.fromJson(Map<String, dynamic> json) {
    return LogModel(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      timestamp: json['timestamp'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'timestamp': timestamp,
    };
  }
}

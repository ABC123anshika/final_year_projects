class Reel {
  final String id;
  final String title;
  final String description;
  final String thumbnailUrl;
  final String videoUrl;
  final int likes;
  final int comments;
  final bool isLiked;
  final DateTime postedDate;
  final String uploadedBy; // New field
  final String? videoPath; // Local video path

  Reel({
    required this.id,
    required this.title,
    required this.description,
    required this.thumbnailUrl,
    required this.videoUrl,
    this.likes = 0,
    this.comments = 0,
    this.isLiked = false,
    required this.postedDate,
    this.uploadedBy = 'Admin',
    this.videoPath,
  });

  Reel copyWith({
    String? id,
    String? title,
    String? description,
    String? thumbnailUrl,
    String? videoUrl,
    int? likes,
    int? comments,
    bool? isLiked,
    DateTime? postedDate,
    String? uploadedBy,
    String? videoPath,
  }) {
    return Reel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
      videoUrl: videoUrl ?? this.videoUrl,
      likes: likes ?? this.likes,
      comments: comments ?? this.comments,
      isLiked: isLiked ?? this.isLiked,
      postedDate: postedDate ?? this.postedDate,
      uploadedBy: uploadedBy ?? this.uploadedBy,
      videoPath: videoPath ?? this.videoPath,
    );
  }

  // JSON serialization
  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'thumbnailUrl': thumbnailUrl,
        'videoUrl': videoUrl,
        'likes': likes,
        'comments': comments,
        'isLiked': isLiked,
        'postedDate': postedDate.toIso8601String(),
        'uploadedBy': uploadedBy,
        'videoPath': videoPath,
      };

  factory Reel.fromJson(Map<String, dynamic> json) => Reel(
        id: json['id'],
        title: json['title'],
        description: json['description'],
        thumbnailUrl: json['thumbnailUrl'],
        videoUrl: json['videoUrl'],
        likes: json['likes'] ?? 0,
        comments: json['comments'] ?? 0,
        isLiked: json['isLiked'] ?? false,
        postedDate: DateTime.parse(json['postedDate']),
        uploadedBy: json['uploadedBy'] ?? 'Admin',
        videoPath: json['videoPath'],
      );
}
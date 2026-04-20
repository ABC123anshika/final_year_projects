class Message {
  final String id;
  final String title;
  final String content;
  final DateTime sentDate;
  final bool isRead;

  Message({
    required this.id,
    required this.title,
    required this.content,
    required this.sentDate,
    this.isRead = false,
  });
}
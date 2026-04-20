import 'package:flutter/material.dart';
import '../models/message_model.dart';
import '../services/dummy_data_service.dart';

class MessageViewmodel extends ChangeNotifier {
  final DummyDataService _dataService;
  List<Message> _messages = [];

  MessageViewmodel(this._dataService) {
    loadMessages();
  }

  List<Message> get messages => _messages;

  Future<void> loadMessages() async {
    _messages = await _dataService.getMessages();
    notifyListeners();
  }

  Future<void> sendMessage(String title, String content) async {
    final newMessage = Message(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: title,
      content: content,
      sentDate: DateTime.now(),
    );

    _messages.insert(0, newMessage);
    await _dataService.saveMessages(_messages);
    notifyListeners();
  }

  void markAsRead(String id) {
    final index = _messages.indexWhere((m) => m.id == id);
    if (index != -1) {
      _messages[index] = Message(
        id: _messages[index].id,
        title: _messages[index].title,
        content: _messages[index].content,
        sentDate: _messages[index].sentDate,
        isRead: true,
      );
      notifyListeners();
    }
  }
}
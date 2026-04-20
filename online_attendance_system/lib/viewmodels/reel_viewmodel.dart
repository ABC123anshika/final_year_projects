import 'package:flutter/material.dart';
import '../models/reel_model.dart';
import '../services/dummy_data_service.dart';

class ReelViewmodel extends ChangeNotifier {
  final DummyDataService _dataService;
  List<Reel> _reels = [];
  int _currentReelIndex = 0;

  ReelViewmodel(this._dataService) {
    loadReels();
  }

  List<Reel> get reels => _reels;
  int get currentReelIndex => _currentReelIndex;
  Reel get currentReel => _reels[_currentReelIndex];

  Future<void> loadReels() async {
    _reels = await _dataService.getReels();
    notifyListeners();
  }

  // 📤 New method: Upload reel
  Future<void> uploadReel({
    required String title,
    required String description,
    required String thumbnailUrl,
    required String videoUrl,
  }) async {
    final newReel = Reel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: title,
      description: description,
      thumbnailUrl: thumbnailUrl,
      videoUrl: videoUrl,
      likes: 0,
      comments: 0,
      isLiked: false,
      postedDate: DateTime.now(),
      uploadedBy: 'Admin',
    );

    _reels.insert(0, newReel); // New reel at top
    await _dataService.saveReels(_reels);
    notifyListeners();
  }

  // 📤 Upload from camera
  Future<void> uploadFromCamera() async {
    // Simulate camera capture
    final newReel = Reel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: 'Camera Reel ${DateTime.now().hour}:${DateTime.now().minute}',
      description: 'Recorded from camera',
      thumbnailUrl: 'assets/reels/camera_placeholder.jpg',
      videoUrl: 'assets/reels/camera_video.mp4',
      likes: 0,
      comments: 0,
      isLiked: false,
      postedDate: DateTime.now(),
      uploadedBy: 'Admin',
    );

    _reels.insert(0, newReel);
    await _dataService.saveReels(_reels);
    notifyListeners();
  }

  void nextReel() {
    if (_currentReelIndex < _reels.length - 1) {
      _currentReelIndex++;
      notifyListeners();
    }
  }

  void previousReel() {
    if (_currentReelIndex > 0) {
      _currentReelIndex--;
      notifyListeners();
    }
  }

  void toggleLike() {
    final currentReel = _reels[_currentReelIndex];
    _reels[_currentReelIndex] = currentReel.copyWith(
      isLiked: !currentReel.isLiked,
      likes: currentReel.isLiked
          ? currentReel.likes - 1
          : currentReel.likes + 1,
    );
    notifyListeners();
  }

  void addComment() {
    final currentReel = _reels[_currentReelIndex];
    _reels[_currentReelIndex] = currentReel.copyWith(
      comments: currentReel.comments + 1,
    );
    notifyListeners();
  }

  // Delete reel
  Future<void> deleteReel(String id) async {
    _reels.removeWhere((reel) => reel.id == id);
    await _dataService.saveReels(_reels);
    notifyListeners();
  }
}
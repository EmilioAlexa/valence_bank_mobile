import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

abstract class DashboardVideoController extends ChangeNotifier {
  Future<void> initialize();
  Future<void> play();
  Future<void> pause();
  Future<void> replay();

  bool get isInitialized;
  bool get isPlaying;
  bool get isCompleted;
  double get aspectRatio;
  Widget buildVideo();
}

class VideoPlayerDashboardController extends DashboardVideoController {
  VideoPlayerDashboardController(Uri uri)
      : _controller = VideoPlayerController.networkUrl(uri) {
    _controller.addListener(_onVideoChanged);
  }

  final VideoPlayerController _controller;

  @override
  bool get isInitialized => _controller.value.isInitialized;

  @override
  bool get isPlaying => _controller.value.isPlaying;

  @override
  bool get isCompleted {
    final value = _controller.value;
    return value.isInitialized &&
        value.duration > Duration.zero &&
        value.position >= value.duration;
  }

  @override
  double get aspectRatio {
    final ratio = _controller.value.aspectRatio;
    return ratio > 0 ? ratio : 16 / 9;
  }

  @override
  Future<void> initialize() async {
    if (isInitialized) return;
    await _controller.initialize();
    await _controller.setLooping(false);
    await _controller.pause();
  }

  @override
  Future<void> play() => _controller.play();

  @override
  Future<void> pause() => _controller.pause();

  @override
  Future<void> replay() async {
    await _controller.seekTo(Duration.zero);
    await _controller.play();
  }

  @override
  Widget buildVideo() => VideoPlayer(_controller);

  void _onVideoChanged() => notifyListeners();

  @override
  void dispose() {
    _controller
      ..removeListener(_onVideoChanged)
      ..dispose();
    super.dispose();
  }
}

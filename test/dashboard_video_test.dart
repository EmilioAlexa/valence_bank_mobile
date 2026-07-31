import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:valence_mobile/core/theme/app_theme.dart';
import 'package:valence_mobile/features/dashboard/presentation/controllers/dashboard_video_controller.dart';
import 'package:valence_mobile/features/dashboard/presentation/widgets/valence_dashboard_video.dart';

void main() {
  testWidgets('video shows loading while initialization is pending',
      (tester) async {
    final controller = _FakeVideoController(blockInitialization: true);
    await tester
        .pumpWidget(_app(ValenceDashboardVideo(controller: controller)));
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    controller.completeInitialization();
    await tester.pumpAndSettle();
  });

  testWidgets('video displays error and Retry initializes it once more',
      (tester) async {
    final controller = _FakeVideoController(failuresBeforeSuccess: 1);
    await tester
        .pumpWidget(_app(ValenceDashboardVideo(controller: controller)));
    await tester.pumpAndSettle();

    expect(find.text('The video could not be loaded.'), findsOneWidget);
    expect(controller.initializeCalls, 1);
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(controller.initializeCalls, 2);
    expect(find.byTooltip('Play video'), findsOneWidget);
  });

  testWidgets('video starts paused and supports play and pause',
      (tester) async {
    final controller = _FakeVideoController();
    await tester
        .pumpWidget(_app(ValenceDashboardVideo(controller: controller)));
    await tester.pumpAndSettle();

    expect(controller.isPlaying, isFalse);
    await tester.tap(find.byTooltip('Play video'));
    await tester.pump();
    expect(controller.isPlaying, isTrue);

    await tester.tap(find.byTooltip('Pause video'));
    await tester.pump();
    expect(controller.isPlaying, isFalse);
  });
}

Widget _app(Widget home) => MaterialApp(theme: AppTheme.light, home: home);

class _FakeVideoController extends DashboardVideoController {
  _FakeVideoController({
    this.failuresBeforeSuccess = 0,
    this.blockInitialization = false,
  });

  final int failuresBeforeSuccess;
  final bool blockInitialization;
  Completer<void>? _initializationCompleter;
  bool _initialized = false;
  bool _playing = false;
  int initializeCalls = 0;

  @override
  bool get isInitialized => _initialized;

  @override
  bool get isPlaying => _playing;

  @override
  bool get isCompleted => false;

  @override
  double get aspectRatio => 16 / 9;

  @override
  Widget buildVideo() {
    return const ColoredBox(
      key: Key('fake-video-surface'),
      color: Colors.black,
    );
  }

  @override
  Future<void> initialize() async {
    initializeCalls++;
    if (initializeCalls <= failuresBeforeSuccess) {
      throw StateError('Initialization failed');
    }
    if (blockInitialization) {
      _initializationCompleter ??= Completer<void>();
      await _initializationCompleter!.future;
    }
    _initialized = true;
    notifyListeners();
  }

  void completeInitialization() {
    _initializationCompleter?.complete();
  }

  @override
  Future<void> play() async {
    _playing = true;
    notifyListeners();
  }

  @override
  Future<void> pause() async {
    _playing = false;
    notifyListeners();
  }

  @override
  Future<void> replay() => play();
}

import 'package:flutter/material.dart';
import 'package:valence_mobile/core/constants/app_urls.dart';
import 'package:valence_mobile/core/theme/theme.dart';
import 'package:valence_mobile/features/dashboard/presentation/controllers/dashboard_video_controller.dart';

class ValenceDashboardVideo extends StatefulWidget {
  const ValenceDashboardVideo({
    super.key,
    this.isActive = true,
    this.controller,
  });

  final bool isActive;
  final DashboardVideoController? controller;

  @override
  State<ValenceDashboardVideo> createState() => _ValenceDashboardVideoState();
}

class _ValenceDashboardVideoState extends State<ValenceDashboardVideo>
    with WidgetsBindingObserver {
  late final DashboardVideoController _controller;
  late final bool _ownsController;
  bool _isInitializing = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _ownsController = widget.controller == null;
    _controller = widget.controller ??
        VideoPlayerDashboardController(
          Uri.parse(AppUrls.valenceIntroVideo),
        );
    _controller.addListener(_onControllerChanged);
    _initialize();
  }

  @override
  void didUpdateWidget(covariant ValenceDashboardVideo oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.isActive && oldWidget.isActive) {
      _controller.pause();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) {
      _controller.pause();
    }
  }

  Future<void> _initialize() async {
    if (_isInitializing || _controller.isInitialized) return;
    setState(() {
      _isInitializing = true;
      _errorMessage = null;
    });
    try {
      await _controller.initialize();
    } catch (_) {
      if (!mounted) return;
      _errorMessage = 'The video could not be loaded.';
    } finally {
      if (mounted) {
        setState(() => _isInitializing = false);
      }
    }
  }

  void _onControllerChanged() {
    if (mounted) setState(() {});
  }

  Future<void> _togglePlayback() async {
    if (!_controller.isInitialized) return;
    if (_controller.isCompleted) {
      await _controller.replay();
    } else if (_controller.isPlaying) {
      await _controller.pause();
    } else {
      await _controller.play();
    }
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller
      ..removeListener(_onControllerChanged)
      ..pause();
    if (_ownsController) _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isInitializing) {
      return const _VideoFrame(
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (_errorMessage != null) {
      return _VideoFrame(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.videocam_off_outlined, size: 32),
            AppSpacing.gapS,
            Text(_errorMessage!, textAlign: TextAlign.center),
            AppSpacing.gapM,
            FilledButton.icon(
              onPressed: _isInitializing ? null : _initialize,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Retry'),
            ),
          ],
        ),
      );
    }
    if (!_controller.isInitialized) return const SizedBox.shrink();

    final buttonLabel = _controller.isCompleted
        ? 'Replay video'
        : (_controller.isPlaying ? 'Pause video' : 'Play video');
    return ClipRRect(
      borderRadius: AppRadius.radiusL,
      child: AspectRatio(
        aspectRatio: _controller.aspectRatio,
        child: Stack(
          fit: StackFit.expand,
          children: [
            ColoredBox(
              color: AppColors.dark,
              child: _controller.buildVideo(),
            ),
            Center(
              child: Semantics(
                button: true,
                label: buttonLabel,
                child: IconButton.filled(
                  tooltip: buttonLabel,
                  onPressed: widget.isActive ? _togglePlayback : null,
                  iconSize: 34,
                  icon: Icon(
                    _controller.isCompleted
                        ? Icons.replay_rounded
                        : (_controller.isPlaying
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _VideoFrame extends StatelessWidget {
  const _VideoFrame({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(minHeight: 180),
      padding: const EdgeInsets.all(AppSpacing.l),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: AppRadius.radiusL,
      ),
      child: child,
    );
  }
}

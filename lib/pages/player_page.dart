import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:video_player/video_player.dart';

import '../models/episode.dart';

class PlayerPage extends StatefulWidget {
  final Episode episode;
  final List<Episode> episodes;

  const PlayerPage({super.key, required this.episode, required this.episodes});

  @override
  State<PlayerPage> createState() => _PlayerPageState();
}

class _PlayerPageState extends State<PlayerPage> {
  late VideoPlayerController _controller;
  bool _isLoading = true;
  bool _isPlaying = false;
  String? _errorMessage;
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _initPlayer();
    WidgetsBinding.instance
        .addPostFrameCallback((_) => _focusNode.requestFocus());
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _initPlayer() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _isPlaying = false;
    });

    try {
      _controller = VideoPlayerController.networkUrl(
        Uri.parse(widget.episode.playUrl),
      );

      await _controller.initialize();

      _controller.addListener(() {
        if (!mounted) return;
        final v = _controller.value;
        final playing = v.isPlaying;
        if (playing != _isPlaying) {
          setState(() => _isPlaying = playing);
        }

        // 播放结束自动下一集
        if (v.isInitialized &&
            v.duration.inMilliseconds > 0 &&
            v.position >= v.duration) {
          _playNextEpisode();
        }
      });

      setState(() {
        _isLoading = false;
      });

      await _controller.play();
      setState(() => _isPlaying = true);
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = '视频加载失败: $e';
      });
    }
  }

  void _handleKeyEvent(KeyEvent event) {
    if (event is! KeyDownEvent) return;
    switch (event.logicalKey) {
      case LogicalKeyboardKey.select:
      case LogicalKeyboardKey.enter:
      case LogicalKeyboardKey.space:
        _togglePlayPause();
        break;
      case LogicalKeyboardKey.escape:
      case LogicalKeyboardKey.goBack:
        Navigator.pop(context);
        break;
    }
  }

  Future<void> _togglePlayPause() async {
    if (_isLoading || _errorMessage != null) return;
    try {
      if (_controller.value.isPlaying) {
        await _controller.pause();
      } else {
        await _controller.play();
      }
    } catch (_) {
      // ignore
    }
  }

  void _playNextEpisode() {
    final currentIndex =
        widget.episodes.indexWhere((e) => e.id == widget.episode.id);
    if (currentIndex >= 0 && currentIndex < widget.episodes.length - 1) {
      final nextEpisode = widget.episodes[currentIndex + 1];
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) =>
              PlayerPage(episode: nextEpisode, episodes: widget.episodes),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return KeyboardListener(
      focusNode: _focusNode,
      onKeyEvent: _handleKeyEvent,
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Container(
          color: Colors.black,
          child: _errorMessage != null
              ? _ErrorView(
                  message: _errorMessage!,
                  onRetry: _initPlayer,
                )
              : _controller.value.isInitialized
                  ? Center(
                      child: AspectRatio(
                        aspectRatio: _controller.value.aspectRatio,
                        child: VideoPlayer(_controller),
                      ),
                    )
                  : const Center(
                      child: CircularProgressIndicator(
                        color: Colors.white,
                      ),
                    ),
        ),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorView({
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 64),
            const SizedBox(height: 16),
            Text(
              message,
              style: const TextStyle(color: Colors.red, fontSize: 16),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton(onPressed: onRetry, child: const Text('重试')),
          ],
        ),
      ),
    );
  }
}

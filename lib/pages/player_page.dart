import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:video_player/video_player.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import '../services/api_service.dart';

import '../models/episode.dart';

class PlayerPage extends StatefulWidget {
  final Episode episode;
  final List<Episode> episodes;

  const PlayerPage({super.key, required this.episode, required this.episodes});

  @override
  State<PlayerPage> createState() => _PlayerPageState();
}

class _PlayerPageState extends State<PlayerPage> {
  VideoPlayerController? _controller;
  bool _isLoading = true;
  bool _isPlaying = false;
  String? _errorMessage;
  final FocusNode _focusNode = FocusNode();
  Episode? _episodeDetail;

  Future<void> _updateWakelock(bool playing) async {
    if (playing) {
      await WakelockPlus.enable();
    } else {
      await WakelockPlus.disable();
    }
  }

  @override
  void initState() {
    super.initState();
    _loadEpisodeDetail();
    WidgetsBinding.instance
        .addPostFrameCallback((_) => _focusNode.requestFocus());
  }

  @override
  void dispose() {
    _controller?.dispose();
    // 离开播放页后恢复系统行为
    WakelockPlus.disable();
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _loadEpisodeDetail() async {
    try {
      final episodeDetail =
          await ApiService.getEpisodeDetail(widget.episode.id);
      setState(() {
        _episodeDetail = episodeDetail;
      });
      _initPlayer();
    } catch (e) {
      setState(() {
        _errorMessage = '加载剧集详情失败: $e';
        _isLoading = false;
      });
      _updateWakelock(false);
    }
  }

  Future<void> _initPlayer() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _isPlaying = false;
    });

    try {
      final url = _episodeDetail?.playUrl;
      if (url == null || url.isEmpty) {
        throw Exception('播放地址为空');
      }

      // 重新初始化前先释放旧的 controller
      await _controller?.dispose();

      _controller = VideoPlayerController.networkUrl(Uri.parse(url));

      await _controller!.initialize();

      _controller!.addListener(() {
        final ctrl = _controller;
        if (ctrl == null || !mounted) return;
        if (!mounted) return;
        final v = ctrl.value;
        final playing = v.isPlaying;
        if (playing != _isPlaying) {
          setState(() => _isPlaying = playing);
          _updateWakelock(playing);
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

      await _controller!.play();
      setState(() => _isPlaying = true);
      _updateWakelock(true);
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = '视频加载失败: $e';
      });
      _updateWakelock(false);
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
    }
  }

  Future<void> _togglePlayPause() async {
    if (_isLoading || _errorMessage != null) return;
    final ctrl = _controller;
    if (ctrl == null) return;
    try {
      if (ctrl.value.isPlaying) {
        await ctrl.pause();
      } else {
        await ctrl.play();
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
    return PopScope(
      canPop: false,
      onPopInvoked: (bool didPop) {
        if (didPop) return;
        // 先关闭键盘（如果打开的话）
        SystemChannels.textInput.invokeMethod('TextInput.hide');
        // 确保只返回一步
        if (mounted && Navigator.canPop(context)) {
          Navigator.pop(context);
        }
      },
      child: KeyboardListener(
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
                : (_controller != null && _controller!.value.isInitialized)
                    ? Center(
                        child: AspectRatio(
                          aspectRatio: _controller!.value.aspectRatio,
                          child: VideoPlayer(_controller!),
                        ),
                      )
                    : const Center(
                        child: CircularProgressIndicator(
                          color: Colors.white,
                        ),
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

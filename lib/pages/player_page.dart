import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';
import '../models/episode.dart';

class PlayerPage extends StatefulWidget {
  final Episode episode;
  final List<Episode> episodes;

  const PlayerPage({super.key, required this.episode, required this.episodes});

  @override
  State<PlayerPage> createState() => _PlayerPageState();
}

class _PlayerPageState extends State<PlayerPage> {
  late final WebViewController _controller;
  bool _isPlaying = true;
  bool _isLoading = true;
  Timer? _checkTimer;
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _initializeWebView();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusNode.requestFocus();
    });
    // 定期检查播放状态
    _startPlaybackCheck();
  }

  @override
  void dispose() {
    _checkTimer?.cancel();
    _focusNode.dispose();
    super.dispose();
  }

  // 清理和规范化 playUrl
  // 处理多重 HTML 实体编码（如 &amp;amp;amp; -> &）
  // 确保使用 HTTPS
  String _cleanPlayUrl(String playUrl) {
    try {
      String cleaned = playUrl;

      // 先进行 URL 解码
      cleaned = Uri.decodeComponent(cleaned);

      // 处理多重 HTML 实体编码
      // 可能需要多次解码，直到没有更多的 &amp;
      String previous;
      do {
        previous = cleaned;
        // 解码 HTML 实体
        cleaned = cleaned
            .replaceAll('&amp;', '&')
            .replaceAll('&lt;', '<')
            .replaceAll('&gt;', '>')
            .replaceAll('&quot;', '"')
            .replaceAll('&#39;', "'");
      } while (cleaned != previous); // 继续直到没有变化

      // 检查是否是 iframe HTML 标签
      if (cleaned.contains('<iframe')) {
        // 提取 src 属性
        final srcIndex = cleaned.indexOf('src=');
        if (srcIndex != -1) {
          final quoteStart = srcIndex + 4;
          if (quoteStart < cleaned.length) {
            final quoteChar = cleaned[quoteStart];
            if (quoteChar == '"' || quoteChar == "'") {
              final quoteEnd = cleaned.indexOf(quoteChar, quoteStart + 1);
              if (quoteEnd != -1) {
                cleaned = cleaned.substring(quoteStart + 1, quoteEnd);
              }
            }
          }
        }
      }

      // 确保使用 HTTPS（Android 9+ 不允许明文流量）
      if (cleaned.startsWith('http://')) {
        cleaned = cleaned.replaceFirst('http://', 'https://');
      } else if (!cleaned.startsWith('https://') &&
          !cleaned.startsWith('data:') &&
          !cleaned.startsWith('file:')) {
        // 如果没有协议且不是特殊协议，添加 https://
        cleaned = 'https://$cleaned';
      }

      return cleaned;
    } catch (e) {
      // 如果解析失败，至少尝试转换 HTTP 为 HTTPS
      String url = playUrl;
      if (url.startsWith('http://')) {
        url = url.replaceFirst('http://', 'https://');
      }
      return url;
    }
  }

  void _initializeWebView() {
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (String url) {
            setState(() {
              _isLoading = true;
            });
          },
          onPageFinished: (String url) {
            setState(() {
              _isLoading = false;
            });
            // 注入JavaScript来监听播放状态
            _injectPlaybackListeners();
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.episode.playUrl));

    // 配置 Android WebView 设置，允许自动播放
    if (_controller.platform is AndroidWebViewController) {
      AndroidWebViewController.enableDebugging(true);
      (_controller.platform as AndroidWebViewController)
        ..setMediaPlaybackRequiresUserGesture(false);
    }
  }

  void _injectPlaybackListeners() {
    // 注入JavaScript代码来监听视频播放状态和键盘事件
    _controller.runJavaScript('''
      (function() {
        // 全局播放/暂停函数，在用户事件上下文中调用
        window.togglePlayPause = function() {
          console.log('[PlayerPage] togglePlayPause 被调用');
          var video = document.querySelector('video');
          if (video) {
            console.log('[PlayerPage] 找到 video, paused:', video.paused);
            if (video.paused) {
              // 在用户事件上下文中调用 play()
              var playPromise = video.play();
              if (playPromise !== undefined) {
                playPromise.then(function() {
                  console.log('[PlayerPage] 播放成功');
                }).catch(function(error) {
                  console.log('[PlayerPage] 播放失败:', error.name, error.message);
                  // 如果直接播放失败，尝试点击播放按钮
                  var selectors = [
                    '.bilibili-player-video-btn-play',
                    '.bpx-player-ctrl-play',
                    '.bpx-player-ctrl-play-icon',
                    '.bpx-player-ctrl-play-btn',
                    '.bpx-player-sending-area'
                  ];
                  for (var i = 0; i < selectors.length; i++) {
                    var button = document.querySelector(selectors[i]);
                    if (button) {
                      console.log('[PlayerPage] 点击播放按钮:', selectors[i]);
                      button.click();
                      break;
                    }
                  }
                });
              }
            } else {
              video.pause();
              console.log('[PlayerPage] 暂停成功');
            }
          } else {
            console.log('[PlayerPage] 未找到 video 元素');
            // 尝试点击播放按钮
            var selectors = [
              '.bilibili-player-video-btn-play',
              '.bpx-player-ctrl-play',
              '.bpx-player-ctrl-play-icon',
              '.bpx-player-ctrl-play-btn'
            ];
            for (var i = 0; i < selectors.length; i++) {
              var button = document.querySelector(selectors[i]);
              if (button) {
                button.click();
                break;
              }
            }
          }
        };
        
        // 监听键盘事件（Enter 键或空格键）
        document.addEventListener('keydown', function(event) {
          // Enter 键 (keyCode 13) 或空格键 (keyCode 32)
          if (event.keyCode === 13 || event.keyCode === 32) {
            event.preventDefault();
            event.stopPropagation();
            console.log('[PlayerPage] 检测到键盘事件，调用 togglePlayPause');
            window.togglePlayPause();
          }
        }, true);
        
        // 监听视频播放结束
        function checkVideoEnded() {
          var video = document.querySelector('video');
          if (video) {
            video.addEventListener('ended', function() {
              window.flutter_inappwebview.callHandler('onVideoEnded');
            });
            
            video.addEventListener('play', function() {
              window.flutter_inappwebview.callHandler('onVideoPlay');
            });
            
            video.addEventListener('pause', function() {
              window.flutter_inappwebview.callHandler('onVideoPause');
            });
          }
        }
        
        // 等待页面加载完成
        if (document.readyState === 'complete') {
          checkVideoEnded();
        } else {
          window.addEventListener('load', checkVideoEnded);
        }
        
        // 定期检查视频元素
        var checkInterval = setInterval(function() {
          var video = document.querySelector('video');
          if (video) {
            clearInterval(checkInterval);
            checkVideoEnded();
          }
        }, 500);
      })();
    ''');
  }

  void _startPlaybackCheck() {
    // 定期检查播放状态（作为备用方案）
    _checkTimer = Timer.periodic(const Duration(seconds: 3), (timer) async {
      try {
        // 尝试通过JavaScript检查视频状态
        // 注意：B站播放器可能在iframe中，需要检查多个位置
        final result = await _controller.runJavaScriptReturningResult('''
          (function() {
            // 尝试查找视频元素（可能在iframe中）
            var video = document.querySelector('video');
            if (!video) {
              // 尝试在iframe中查找
              var iframes = document.querySelectorAll('iframe');
              for (var i = 0; i < iframes.length; i++) {
                try {
                  var iframeDoc = iframes[i].contentDocument || iframes[i].contentWindow.document;
                  video = iframeDoc.querySelector('video');
                  if (video) break;
                } catch(e) {
                  // 跨域限制，忽略
                }
              }
            }
            
            if (video) {
              return {
                ended: video.ended,
                paused: video.paused,
                currentTime: video.currentTime,
                duration: video.duration
              };
            }
            return {ended: false};
          })();
          ''');

        // 如果视频播放结束，自动播放下一集
        final resultStr = result.toString();
        if (resultStr.contains('ended: true')) {
          timer.cancel(); // 停止定时器
          _playNextEpisode();
        }
      } catch (e) {
        // 忽略错误，继续检查
      }
    });
  }

  void _handleKeyEvent(KeyEvent event) {
    if (event is KeyDownEvent) {
      switch (event.logicalKey) {
        case LogicalKeyboardKey.select:
        case LogicalKeyboardKey.enter:
          _togglePlayPause();
          break;
        case LogicalKeyboardKey.escape:
        case LogicalKeyboardKey.goBack:
          Navigator.pop(context);
          break;
      }
    }
  }

  Future<void> _togglePlayPause() async {
    try {
      // 方法1: 尝试调用页面中注入的全局函数（在用户事件上下文中）
      // 这个函数会在页面内的键盘事件监听器中调用，所以会被识别为用户手势
      await _controller.runJavaScript('''
        (function() {
          // 创建一个键盘事件并触发，这样 togglePlayPause 会在用户事件上下文中执行
          var event = new KeyboardEvent('keydown', {
            key: 'Enter',
            keyCode: 13,
            code: 'Enter',
            which: 13,
            bubbles: true,
            cancelable: true
          });
          document.dispatchEvent(event);
        })();
      ''');

      // 等待一下让播放操作完成
      await Future.delayed(const Duration(milliseconds: 300));

      // 检查播放状态
      final status = await _controller.runJavaScriptReturningResult('''
        (function() {
          var video = document.querySelector('video');
          if (video) {
            return {paused: video.paused, playing: !video.paused};
          }
          return {paused: true, playing: false};
        })();
      ''');

      final statusStr = status.toString();
      if (statusStr.contains('playing: true') ||
          statusStr.contains('"playing":true')) {
        setState(() {
          _isPlaying = true;
        });
      } else if (statusStr.contains('paused: true') ||
          statusStr.contains('"paused":true')) {
        setState(() {
          _isPlaying = false;
        });
      } else {
        // 如果无法确定状态，切换状态
        setState(() {
          _isPlaying = !_isPlaying;
        });
      }
    } catch (e) {
      // 如果方法1失败，直接调用全局函数（可能仍然会被阻止，但尝试一下）
      try {
        await _controller.runJavaScript('''
          if (window.togglePlayPause) {
            window.togglePlayPause();
          }
        ''');
        setState(() {
          _isPlaying = !_isPlaying;
        });
      } catch (e2) {
        // 最后的备用方案：尝试点击播放按钮
        await _controller.runJavaScript('''
          (function() {
            var playButton = document.querySelector('.bilibili-player-video-btn-play, .bpx-player-ctrl-play');
            if (playButton) {
              playButton.click();
            }
          })();
        ''');
      }
    }
  }

  void _playNextEpisode() {
    // 停止定时器
    _checkTimer?.cancel();

    final currentIndex = widget.episodes.indexWhere(
      (e) => e.id == widget.episode.id,
    );

    if (currentIndex >= 0 && currentIndex < widget.episodes.length - 1) {
      final nextEpisode = widget.episodes[currentIndex + 1];
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) =>
              PlayerPage(episode: nextEpisode, episodes: widget.episodes),
        ),
      );
    } else {
      // 没有下一集，显示提示并返回
      _checkTimer?.cancel();
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('播放完成'),
          content: const Text('已经是最后一集了'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context); // 关闭对话框
                Navigator.pop(context); // 返回剧集列表
              },
              child: const Text('确定'),
            ),
          ],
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
        body: Stack(
          children: [
            // WebView播放器
            WebViewWidget(controller: _controller),
            // 加载指示器
            if (_isLoading)
              const Center(
                child: CircularProgressIndicator(color: Colors.white),
              ),
            // 播放/暂停按钮提示（可选，用于调试）
            // Positioned(
            //   bottom: 20,
            //   left: 20,
            //   child: Container(
            //     padding: const EdgeInsets.all(8),
            //     decoration: BoxDecoration(
            //       color: Colors.black54,
            //       borderRadius: BorderRadius.circular(4),
            //     ),
            //     child: Text(
            //       _isPlaying ? '播放中' : '已暂停',
            //       style: const TextStyle(color: Colors.white),
            //     ),
            //   ),
            // ),
          ],
        ),
      ),
    );
  }
}

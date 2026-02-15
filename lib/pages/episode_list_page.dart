import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/anime.dart';
import '../models/episode.dart';
import '../services/api_service.dart';
import 'player_page.dart';

class EpisodeListPage extends StatefulWidget {
  final Anime anime;

  const EpisodeListPage({super.key, required this.anime});

  @override
  State<EpisodeListPage> createState() => _EpisodeListPageState();
}

class _EpisodeListPageState extends State<EpisodeListPage> {
  List<Episode> _episodes = [];
  bool _isLoading = true;
  String _error = '';
  int _selectedIndex = 0;
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _loadEpisodes();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _loadEpisodes() async {
    setState(() {
      _isLoading = true;
      _error = '';
    });

    try {
      final episodes = await ApiService.getEpisodes(widget.anime.id);
      setState(() {
        _episodes = episodes;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  void _handleKeyEvent(KeyEvent event) {
    if (event is KeyDownEvent) {
      if (_episodes.isEmpty) return;

      switch (event.logicalKey) {
        case LogicalKeyboardKey.arrowUp:
          if (_selectedIndex > 0) {
            setState(() {
              _selectedIndex--;
            });
          }
          break;
        case LogicalKeyboardKey.arrowDown:
          if (_selectedIndex < _episodes.length - 1) {
            setState(() {
              _selectedIndex++;
            });
          }
          break;
        case LogicalKeyboardKey.select:
        case LogicalKeyboardKey.enter:
          _navigateToPlayer(_episodes[_selectedIndex]);
          break;
        case LogicalKeyboardKey.escape:
        case LogicalKeyboardKey.goBack:
          Navigator.pop(context);
          break;
      }
    }
  }

  void _navigateToPlayer(Episode episode) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PlayerPage(
          episode: episode,
          episodes: _episodes,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return KeyboardListener(
      focusNode: _focusNode,
      onKeyEvent: _handleKeyEvent,
      child: Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
          title: Text(
            widget.anime.name,
            style: const TextStyle(color: Colors.white),
          ),
          backgroundColor: Colors.grey[900],
          elevation: 0,
        ),
        body: _isLoading
            ? const Center(
                child: CircularProgressIndicator(color: Colors.white),
              )
            : _error.isNotEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '加载失败: $_error',
                          style: const TextStyle(color: Colors.red),
                        ),
                        const SizedBox(height: 20),
                        ElevatedButton(
                          onPressed: _loadEpisodes,
                          child: const Text('重试'),
                        ),
                      ],
                    ),
                  )
                : _episodes.isEmpty
                    ? const Center(
                        child: Text(
                          '暂无剧集',
                          style: TextStyle(color: Colors.white),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: _episodes.length,
                        itemBuilder: (context, index) {
                          final episode = _episodes[index];
                          final isSelected = index == _selectedIndex;

                          return GestureDetector(
                            onTap: () {
                              setState(() {
                                _selectedIndex = index;
                              });
                              _navigateToPlayer(episode);
                            },
                            child: Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? Colors.blue.withOpacity(0.3)
                                    : Colors.grey[900],
                                border: Border.all(
                                  color: isSelected
                                      ? Colors.blue
                                      : Colors.transparent,
                                  width: 2,
                                ),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: ListTile(
                                leading: Container(
                                  width: 80,
                                  height: 60,
                                  decoration: BoxDecoration(
                                    color: Colors.grey[800],
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: episode.cover.isNotEmpty
                                      ? ClipRRect(
                                          borderRadius: BorderRadius.circular(4),
                                          child: Image.network(
                                            episode.cover,
                                            fit: BoxFit.cover,
                                            errorBuilder:
                                                (context, error, stackTrace) {
                                              return const Icon(
                                                Icons.play_circle_outline,
                                                color: Colors.white54,
                                              );
                                            },
                                          ),
                                        )
                                      : const Icon(
                                          Icons.play_circle_outline,
                                          color: Colors.white54,
                                        ),
                                ),
                                title: Text(
                                  episode.name,
                                  style: TextStyle(
                                    color: isSelected
                                        ? Colors.blue
                                        : Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                subtitle: Text(
                                  '第 ${episode.episodeNum} 集',
                                  style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 14,
                                  ),
                                ),
                                trailing: const Icon(
                                  Icons.chevron_right,
                                  color: Colors.white54,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
      ),
    );
  }
}


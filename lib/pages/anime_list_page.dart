import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/anime.dart';
import '../services/api_service.dart';
import 'episode_list_page.dart';
import 'config_page.dart';

class AnimeListPage extends StatefulWidget {
  const AnimeListPage({super.key});

  @override
  State<AnimeListPage> createState() => _AnimeListPageState();
}

class _AnimeListPageState extends State<AnimeListPage> {
  List<Anime> _animes = [];
  bool _isLoading = true;
  String _error = '';
  int _selectedIndex = 0;
  int _page = 1;
  final int _pageSize = 15;
  int _total = 0;
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _loadAnimes();
    // 设置焦点以接收遥控器按键
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _loadAnimes() async {
    setState(() {
      _isLoading = true;
      _error = '';
    });

    try {
      final response = await ApiService.getAnimes(
        page: _page,
        pageSize: _pageSize,
      );
      setState(() {
        _animes = response.list;
        _total = response.total;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  void _openConfigPage() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const ConfigPage()),
    ).then((_) {
      // 从配置页面返回后，重新加载数据
      _loadAnimes();
    });
  }

  void _handleKeyEvent(KeyEvent event) {
    if (event is KeyDownEvent) {
      if (_animes.isEmpty) return;

      switch (event.logicalKey) {
        case LogicalKeyboardKey.arrowUp:
          if (_selectedIndex > 0) {
            setState(() {
              _selectedIndex--;
            });
          }
          break;
        case LogicalKeyboardKey.arrowDown:
          if (_selectedIndex < _animes.length - 1) {
            setState(() {
              _selectedIndex++;
            });
          }
          break;
        case LogicalKeyboardKey.select:
        case LogicalKeyboardKey.enter:
          _navigateToEpisodeList(_animes[_selectedIndex]);
          break;
        case LogicalKeyboardKey.arrowLeft:
          if (_page > 1) {
            setState(() {
              _page--;
              _selectedIndex = 0;
            });
            _loadAnimes();
          }
          break;
        case LogicalKeyboardKey.arrowRight:
          if ((_page * _pageSize) < _total) {
            setState(() {
              _page++;
              _selectedIndex = 0;
            });
            _loadAnimes();
          }
          break;
        // 电视遥控器上的菜单键，打开配置页面
        case LogicalKeyboardKey.contextMenu:
          _openConfigPage();
          break;
      }
    }
  }

  void _navigateToEpisodeList(Anime anime) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => EpisodeListPage(anime: anime)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvoked: (bool didPop) {
        if (didPop) return;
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
          appBar: AppBar(
            title: const Text('动画列表', style: TextStyle(color: Colors.white)),
            backgroundColor: Colors.grey[900],
            elevation: 0,
            actions: [
              IconButton(
                icon: const Icon(Icons.settings, color: Colors.white),
                onPressed: _openConfigPage,
                tooltip: '配置',
              ),
            ],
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
                            onPressed: _loadAnimes,
                            child: const Text('重试'),
                          ),
                        ],
                      ),
                    )
                  : _animes.isEmpty
                      ? const Center(
                          child: Text('暂无数据',
                              style: TextStyle(color: Colors.white)),
                        )
                      : Column(
                          children: [
                            // 分页信息
                            Container(
                              padding: const EdgeInsets.all(16),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    '第 $_page 页，共 ${(_total / _pageSize).ceil()} 页',
                                    style:
                                        const TextStyle(color: Colors.white70),
                                  ),
                                  Text(
                                    '共 $_total 部动画',
                                    style:
                                        const TextStyle(color: Colors.white70),
                                  ),
                                ],
                              ),
                            ),
                            // 动画列表
                            Expanded(
                              child: GridView.builder(
                                padding: const EdgeInsets.all(16),
                                gridDelegate:
                                    const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 4,
                                  crossAxisSpacing: 16,
                                  mainAxisSpacing: 16,
                                  childAspectRatio: 0.7,
                                ),
                                itemCount: _animes.length,
                                itemBuilder: (context, index) {
                                  final anime = _animes[index];
                                  final isSelected = index == _selectedIndex;

                                  return GestureDetector(
                                    onTap: () {
                                      setState(() {
                                        _selectedIndex = index;
                                      });
                                      _navigateToEpisodeList(anime);
                                    },
                                    child: Container(
                                      decoration: BoxDecoration(
                                        border: Border.all(
                                          color: isSelected
                                              ? Colors.blue
                                              : Colors.transparent,
                                          width: 4,
                                        ),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.stretch,
                                        children: [
                                          Expanded(
                                            child: Container(
                                              decoration: BoxDecoration(
                                                color: Colors.grey[800],
                                                borderRadius:
                                                    const BorderRadius.vertical(
                                                  top: Radius.circular(4),
                                                ),
                                              ),
                                              child: anime.cover.isNotEmpty
                                                  ? ClipRRect(
                                                      borderRadius:
                                                          const BorderRadius
                                                              .vertical(
                                                        top: Radius.circular(4),
                                                      ),
                                                      child: Image.network(
                                                        anime.cover,
                                                        fit: BoxFit.cover,
                                                        errorBuilder: (context,
                                                            error, stackTrace) {
                                                          return const Icon(
                                                            Icons.movie,
                                                            color:
                                                                Colors.white54,
                                                            size: 60,
                                                          );
                                                        },
                                                      ),
                                                    )
                                                  : const Icon(
                                                      Icons.movie,
                                                      color: Colors.white54,
                                                      size: 60,
                                                    ),
                                            ),
                                          ),
                                          Container(
                                            padding: const EdgeInsets.all(8),
                                            color: Colors.grey[900],
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  anime.name,
                                                  style: TextStyle(
                                                    color: isSelected
                                                        ? Colors.blue
                                                        : Colors.white,
                                                    fontSize: 14,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                  maxLines: 2,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                                const SizedBox(height: 4),
                                                Text(
                                                  '共 ${anime.episodeCount} 集',
                                                  style: const TextStyle(
                                                    color: Colors.white70,
                                                    fontSize: 12,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
        ),
      ),
    );
  }
}

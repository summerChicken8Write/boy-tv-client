import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/anime.dart';
import '../models/episode.dart';
import 'config_service.dart';

class ApiService {
  // API基础地址配置
  // 从配置服务读取主机和端口，如果没有配置则使用默认值
  static String get baseUrl {
    final host = ConfigService.getHost();
    final port = ConfigService.getPort();
    return 'http://$host:$port/api/v1/client';
  }

  // 如果需要使用自定义IP地址，可以取消注释下面这行并修改IP
  // static String get baseUrl => 'http://192.168.1.100:8080/api/v1/client';

  // 获取动画列表
  static Future<AnimeListResponse> getAnimes({
    int page = 1,
    int pageSize = 15,
  }) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/animes?page=$page&pageSize=$pageSize'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        if (jsonData['code'] == 200) {
          return AnimeListResponse.fromJson(jsonData['data']);
        } else {
          throw Exception('API Error: ${jsonData['message']}');
        }
      } else {
        throw Exception('HTTP Error: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to load animes: $e');
    }
  }

  // 获取剧集列表
  static Future<List<Episode>> getEpisodes(int animeId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/episodes?animeId=$animeId'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        if (jsonData['code'] == 200) {
          final List<dynamic> data = jsonData['data'];
          return data
              .map((item) => Episode.fromJson(item as Map<String, dynamic>))
              .toList();
        } else {
          throw Exception('API Error: ${jsonData['message']}');
        }
      } else {
        throw Exception('HTTP Error: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to load episodes: $e');
    }
  }

  // 获取剧集详情
  static Future<Episode> getEpisodeDetail(int episodeId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/episodes/$episodeId'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        if (jsonData['code'] == 200) {
          return Episode.fromJson(jsonData['data']);
        } else {
          throw Exception('API Error: ${jsonData['message']}');
        }
      } else {
        throw Exception('HTTP Error: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to load episode detail: $e');
    }
  }
}

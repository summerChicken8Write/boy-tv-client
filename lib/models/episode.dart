import 'anime.dart';

class Episode {
  final int id;
  final String createdAt;
  final String updatedAt;
  final int animeId;
  final String cover;
  final String name;
  final String description;
  final int episodeNum;
  final String playUrl;
  final int status;
  final String createdBy;
  final String updatedBy;
  final Anime? anime;

  Episode({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.animeId,
    required this.cover,
    required this.name,
    required this.description,
    required this.episodeNum,
    required this.playUrl,
    required this.status,
    required this.createdBy,
    required this.updatedBy,
    this.anime,
  });

  factory Episode.fromJson(Map<String, dynamic> json) {
    return Episode(
      id: json['id'] as int,
      createdAt: json['createdAt'] as String? ?? '',
      updatedAt: json['updatedAt'] as String? ?? '',
      animeId: json['animeId'] as int? ?? 0,
      cover: json['cover'] as String? ?? '',
      name: json['name'] as String? ?? '',
      description: json['description'] as String? ?? '',
      episodeNum: json['episodeNum'] as int? ?? 0,
      playUrl: (json['playUrl'] as String? ?? '').replaceAll('&amp;', '&'),
      status: json['status'] as int? ?? 0,
      createdBy: json['createdBy'] as String? ?? '',
      updatedBy: json['updatedBy'] as String? ?? '',
      anime: json['anime'] != null
          ? Anime.fromJson(json['anime'] as Map<String, dynamic>)
          : null,
    );
  }
}


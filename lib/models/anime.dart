class Anime {
  final int id;
  final String createdAt;
  final String updatedAt;
  final String cover;
  final String name;
  final String description;
  final int episodeCount;
  final int status;
  final String createdBy;
  final String updatedBy;

  Anime({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.cover,
    required this.name,
    required this.description,
    required this.episodeCount,
    required this.status,
    required this.createdBy,
    required this.updatedBy,
  });

  factory Anime.fromJson(Map<String, dynamic> json) {
    return Anime(
      id: json['id'] as int,
      createdAt: json['createdAt'] as String? ?? '',
      updatedAt: json['updatedAt'] as String? ?? '',
      cover: json['cover'] as String? ?? '',
      name: json['name'] as String? ?? '',
      description: json['description'] as String? ?? '',
      episodeCount: json['episodeCount'] as int? ?? 0,
      status: json['status'] as int? ?? 0,
      createdBy: json['createdBy'] as String? ?? '',
      updatedBy: json['updatedBy'] as String? ?? '',
    );
  }
}

class AnimeListResponse {
  final List<Anime> list;
  final int total;
  final int page;
  final int pageSize;

  AnimeListResponse({
    required this.list,
    required this.total,
    required this.page,
    required this.pageSize,
  });

  factory AnimeListResponse.fromJson(Map<String, dynamic> json) {
    return AnimeListResponse(
      list: (json['list'] as List<dynamic>?)
              ?.map((item) => Anime.fromJson(item as Map<String, dynamic>))
              .toList() ??
          [],
      total: json['total'] as int? ?? 0,
      page: json['page'] as int? ?? 1,
      pageSize: json['pageSize'] as int? ?? 15,
    );
  }
}


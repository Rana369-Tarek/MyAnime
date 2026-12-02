class Anime {
  final String id;
  final String name;
  final String desc;
  final String image;
  final String rating;
  final int? episodeCount;
  final String? coverImage;

  const Anime({
    required this.id,
    required this.name,
    required this.desc,
    required this.image,
    required this.rating,
    this.episodeCount,
    this.coverImage,
  });

  factory Anime.fromJson(Map<String, dynamic> data) {
    final attributes = data['attributes'] is Map
        ? Map<String, dynamic>.from(data['attributes'])
        : <String, dynamic>{};

    final posterImage = attributes['posterImage'] is Map
        ? Map<String, dynamic>.from(attributes['posterImage'])
        : <String, dynamic>{};

    final coverImageData = attributes['coverImage'] is Map
        ? Map<String, dynamic>.from(attributes['coverImage'])
        : <String, dynamic>{};

    final id = data['id']?.toString() ?? '';

    final name = attributes['canonicalTitle']?.toString().trim();

    final description = attributes['description']?.toString().trim();

    final rating = attributes['averageRating']?.toString();

    final posterUrl = posterImage['medium']?.toString();

    final coverUrl =
        coverImageData['large']?.toString() ??
        coverImageData['original']?.toString();

    final episodes = attributes['episodeCount'];

    return Anime(
      id: id,
      name: name == null || name.isEmpty ? 'N/A' : name,
      desc: description == null || description.isEmpty
          ? 'No description'
          : description,
      image: posterUrl ?? '',
      rating: rating == null || rating.isEmpty ? 'N/A' : rating,
      episodeCount: episodes is num ? episodes.toInt() : null,
      coverImage: coverUrl,
    );
  }
}

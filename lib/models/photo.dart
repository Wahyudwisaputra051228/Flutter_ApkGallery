class Photo {
  final String id;
  final String thumbUrl;
  final String regularUrl;
  final String fullUrl;
  final String photographerName;
  final String photographerUsername;
  final String photographerAvatarUrl;
  final String description;
  final int width;
  final int height;
  final int likes;
  final String color;
  final String createdAt;

  Photo({
    required this.id,
    required this.thumbUrl,
    required this.regularUrl,
    required this.fullUrl,
    required this.photographerName,
    required this.photographerUsername,
    required this.photographerAvatarUrl,
    required this.description,
    required this.width,
    required this.height,
    required this.likes,
    required this.color,
    required this.createdAt,
  });

  factory Photo.fromJson(Map<String, dynamic> json) {
    return Photo(
      id: json['id'] ?? '',
      thumbUrl: json['urls']?['thumb'] ?? '',
      regularUrl: json['urls']?['regular'] ?? '',
      fullUrl: json['urls']?['full'] ?? '',
      photographerName: json['user']?['name'] ?? 'Unknown',
      photographerUsername: json['user']?['username'] ?? '',
      photographerAvatarUrl:
          json['user']?['profile_image']?['medium'] ?? '',
      description:
          json['description'] ?? json['alt_description'] ?? 'No description',
      width: json['width'] ?? 0,
      height: json['height'] ?? 0,
      likes: json['likes'] ?? 0,
      color: json['color'] ?? '#000000',
      createdAt: json['created_at'] ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'urls': {
          'thumb': thumbUrl,
          'regular': regularUrl,
          'full': fullUrl,
        },
        'user': {
          'name': photographerName,
          'username': photographerUsername,
          'profile_image': {'medium': photographerAvatarUrl},
        },
        'description': description,
        'width': width,
        'height': height,
        'likes': likes,
        'color': color,
        'created_at': createdAt,
      };

  double get aspectRatio => width > 0 && height > 0 ? width / height : 1.0;
}

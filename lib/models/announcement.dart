class Announcement {
  final String id;
  final String type; // 'overlay', 'modal', 'page_only'
  final String? title;
  final String? description;
  final String? imageUrl;
  final String? link;
  final String? version;
  final DateTime createdAt;

  Announcement({
    required this.id,
    required this.type,
    this.title,
    this.description,
    this.imageUrl,
    this.link,
    this.version,
    required this.createdAt,
  });

  factory Announcement.fromJson(Map<String, dynamic> json) {
    return Announcement(
      id: json['id'] as String,
      type: json['type'] as String? ?? 'page_only',
      title: json['title'] as String?,
      description: json['description'] as String?,
      imageUrl: json['image_url'] as String?,
      link: json['link'] as String?,
      version: json['version'] as String?,
      createdAt: json['created_at'] != null
          ? (DateTime.tryParse(json['created_at'] as String) ?? DateTime.now())
          : DateTime.now(),
    );
  }
}

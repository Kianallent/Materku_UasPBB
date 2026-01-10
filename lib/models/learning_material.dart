class LearningMaterial {
  final String id;
  final String title;
  final String description;
  final String subject;
  final String fileUrl;
  final String? thumbnailUrl;
  final String fileType;
  final int downloadCount;
  final DateTime createdAt;
  final String? uploaderId;

  LearningMaterial({
    required this.id,
    required this.title,
    required this.description,
    required this.subject,
    required this.fileUrl,
    this.thumbnailUrl,
    required this.fileType,
    required this.downloadCount,
    required this.createdAt,
    this.uploaderId,
  });

  factory LearningMaterial.fromJson(Map<String, dynamic> json) {
    return LearningMaterial(
      id: json['id'],
      title: json['title'] ?? 'Tanpa Judul',
      description: json['description'] ?? '',
      subject: json['subject'] ?? '',
      fileUrl: json['file_url'] ?? '',
      thumbnailUrl: json['thumbnail_url'],
      fileType: json['file_type'] ?? 'other',
      downloadCount: json['download_count'] ?? 0,
      createdAt: DateTime.parse(json['created_at']),
      uploaderId: json['uploader_id'],
    );
  }
}

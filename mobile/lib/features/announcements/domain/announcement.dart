import '../../../core/utils/date_format.dart';

class AnnouncementAttachment {
  const AnnouncementAttachment({
    required this.id,
    required this.fileName,
    required this.mimeType,
    required this.fileSizeBytes,
    required this.storageKey,
  });

  final String id;
  final String fileName;
  final String mimeType;
  final int fileSizeBytes;
  final String storageKey;

  factory AnnouncementAttachment.fromJson(Map<String, dynamic> json) {
    return AnnouncementAttachment(
      id: json['id'] as String,
      fileName: json['fileName'] as String? ?? '',
      mimeType: json['mimeType'] as String? ?? '',
      fileSizeBytes: (json['fileSizeBytes'] as num?)?.toInt() ?? 0,
      storageKey: json['storageKey'] as String? ?? '',
    );
  }
}

class Announcement {
  const Announcement({
    required this.id,
    required this.title,
    required this.body,
    required this.category,
    required this.createdAt,
    this.publishedAt,
    this.attachments = const [],
  });

  final String id;
  final String title;
  final String body;
  final String category;
  final DateTime createdAt;
  final DateTime? publishedAt;
  final List<AnnouncementAttachment> attachments;

  String get displayDate {
    final date = publishedAt ?? createdAt;
    return formatDate(date);
  }

  factory Announcement.fromJson(Map<String, dynamic> json) {
    return Announcement(
      id: json['id'] as String,
      title: json['title'] as String? ?? '',
      body: json['body'] as String? ?? '',
      category: json['category'] as String? ?? 'General',
      createdAt: parseDate(json['createdAt']) ?? DateTime.now(),
      publishedAt: parseDate(json['publishedAt']),
      attachments: ((json['attachments'] as List?) ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(AnnouncementAttachment.fromJson)
          .toList(),
    );
  }
}

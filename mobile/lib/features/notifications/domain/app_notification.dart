import '../../../core/utils/date_format.dart';

class AppNotification {
  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.notificationType,
    required this.createdAt,
    required this.deliveryStatus,
    this.publishedAt,
    this.readAt,
  });

  final String id;
  final String title;
  final String body;
  final String notificationType;
  final DateTime createdAt;
  final String deliveryStatus;
  final DateTime? publishedAt;
  final DateTime? readAt;

  bool get isRead => readAt != null;

  String get displayDate => formatDate(publishedAt ?? createdAt);

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    final delivery = (json['delivery'] as Map<String, dynamic>?) ?? const {};
    return AppNotification(
      id: json['id'] as String,
      title: json['title'] as String? ?? '',
      body: json['body'] as String? ?? '',
      notificationType: json['notificationType'] as String? ?? 'ANNOUNCEMENT',
      createdAt: parseDate(json['createdAt']) ?? DateTime.now(),
      deliveryStatus: delivery['status'] as String? ?? 'PENDING',
      publishedAt: parseDate(json['publishedAt']),
      readAt: parseDate(delivery['readAt']),
    );
  }
}

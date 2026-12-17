import '../../../core/utils/date_format.dart';

class CampusEvent {
  const CampusEvent({
    required this.id,
    required this.title,
    required this.description,
    required this.eventType,
    required this.category,
    required this.startsAt,
    required this.endsAt,
    required this.location,
    this.posterStorageKey,
  });

  final String id;
  final String title;
  final String description;
  final String eventType;
  final String category;
  final DateTime startsAt;
  final DateTime endsAt;
  final String location;
  final String? posterStorageKey;

  String get date => formatDate(startsAt);
  String get time => formatLocalTimeRange(startsAt, endsAt);
  String get type => category;

  bool get isPast => endsAt.isBefore(DateTime.now());

  factory CampusEvent.fromJson(Map<String, dynamic> json) {
    final poster = json['poster'];
    return CampusEvent(
      id: json['id'] as String,
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      eventType: json['eventType'] as String? ?? 'GENERAL',
      category: json['category'] as String? ?? 'Other Events',
      startsAt: parseDate(json['startsAt']) ?? DateTime.now(),
      endsAt: parseDate(json['endsAt']) ?? DateTime.now(),
      location: json['location'] as String? ?? '',
      posterStorageKey: poster is Map<String, dynamic>
          ? poster['storageKey'] as String?
          : null,
    );
  }
}

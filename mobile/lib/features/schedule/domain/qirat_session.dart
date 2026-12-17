import '../../../core/utils/date_format.dart';

class QiratSession {
  const QiratSession({
    required this.id,
    required this.lessonDate,
    required this.startTime,
    required this.endTime,
    required this.location,
    required this.status,
    this.kitabId,
    this.lessonTitle,
  });

  final String id;
  final DateTime lessonDate;
  final DateTime startTime;
  final DateTime endTime;
  final String location;
  final String status;
  final String? kitabId;
  final String? lessonTitle;

  String get title => lessonTitle?.isNotEmpty == true
      ? lessonTitle!
      : 'Qirat session';

  String get timeLabel => formatTimeRange(startTime, endTime);

  factory QiratSession.fromJson(Map<String, dynamic> json) {
    return QiratSession(
      id: json['id'] as String,
      lessonDate: parseDateOnly(json['lessonDate']),
      startTime: parseDate(json['startTime']) ?? DateTime(1970),
      endTime: parseDate(json['endTime']) ?? DateTime(1970),
      location: json['location'] as String? ?? '',
      status: json['status'] as String? ?? 'SCHEDULED',
      kitabId: json['kitabId'] as String?,
      lessonTitle: json['lessonTitle'] as String?,
    );
  }
}

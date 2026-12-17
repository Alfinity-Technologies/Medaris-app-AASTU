import '../../../core/utils/date_format.dart';

class MaterialFile {
  const MaterialFile({
    required this.id,
    required this.fileName,
    required this.fileRole,
    required this.mimeType,
    required this.fileSizeBytes,
    required this.publicationStatus,
    required this.isAvailable,
    this.durationSeconds,
    this.trackNumber,
  });

  final String id;
  final String fileName;
  final String fileRole;
  final String mimeType;
  final int fileSizeBytes;
  final String publicationStatus;
  final bool isAvailable;
  final int? durationSeconds;
  final int? trackNumber;

  bool get isPdf => fileRole == 'PDF';
  bool get isAudio => fileRole == 'AUDIO';

  String get details {
    final size = formatFileSize(fileSizeBytes);
    final duration = formatDuration(durationSeconds);
    return duration.isEmpty ? size : '$size • $duration';
  }

  factory MaterialFile.fromJson(Map<String, dynamic> json) {
    return MaterialFile(
      id: json['id'] as String,
      fileName: json['fileName'] as String? ?? '',
      fileRole: json['fileRole'] as String? ?? 'PDF',
      mimeType: json['mimeType'] as String? ?? '',
      fileSizeBytes: (json['fileSizeBytes'] as num?)?.toInt() ?? 0,
      publicationStatus: json['publicationStatus'] as String? ?? 'DRAFT',
      isAvailable: json['isAvailable'] as bool? ?? true,
      durationSeconds: (json['durationSeconds'] as num?)?.toInt(),
      trackNumber: (json['trackNumber'] as num?)?.toInt(),
    );
  }
}

class Kitab {
  const Kitab({
    required this.id,
    required this.title,
    required this.category,
    required this.isCurrent,
    this.description,
    this.authorName,
    this.teacherName,
    this.files = const [],
  });

  final String id;
  final String title;
  final String category;
  final bool isCurrent;
  final String? description;
  final String? authorName;
  final String? teacherName;
  final List<MaterialFile> files;

  List<MaterialFile> get pdfFiles => files.where((file) => file.isPdf).toList();
  List<MaterialFile> get audioFiles =>
      files.where((file) => file.isAudio).toList()
        ..sort((a, b) => (a.trackNumber ?? 0).compareTo(b.trackNumber ?? 0));

  MaterialFile? get pdf => pdfFiles.isEmpty ? null : pdfFiles.first;

  factory Kitab.fromJson(Map<String, dynamic> json) {
    final teacher = json['teacher'];
    return Kitab(
      id: json['id'] as String,
      title: json['title'] as String? ?? '',
      category: json['category'] as String? ?? 'General',
      isCurrent: json['isCurrent'] as bool? ?? false,
      description: json['description'] as String?,
      authorName: json['authorName'] as String?,
      teacherName: teacher is Map<String, dynamic>
          ? teacher['name'] as String?
          : null,
      files: ((json['files'] ?? json['materialFiles']) as List? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(MaterialFile.fromJson)
          .toList(),
    );
  }
}

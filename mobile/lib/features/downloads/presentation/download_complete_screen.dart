import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/date_format.dart';
import '../../../core/utils/link_launcher.dart';
import '../../../core/widgets/async_view.dart';
import '../../kitabs/application/kitab_providers.dart';
import '../../kitabs/domain/kitab.dart';

class DownloadCompleteScreen extends ConsumerWidget {
  const DownloadCompleteScreen({super.key, this.kitabId, this.fileId});

  final String? kitabId;
  final String? fileId;

  Future<void> _open(
    BuildContext context,
    WidgetRef ref,
    MaterialFile? file,
  ) async {
    if (file == null) return;
    try {
      final url = await ref.read(materialFileUrlProvider(file.id).future);
      await openExternalUrl(url);
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not open file: $error')),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final primary = Theme.of(context).colorScheme.primary;
    final id = kitabId;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              InkWell(
                onTap: () => context.go(
                  id == null ? AppRoutes.qirat : AppRoutes.readerFor(id),
                ),
                borderRadius: BorderRadius.circular(8),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.chevron_left, size: 24, color: primary),
                    Text(
                      'Kitab Details',
                      style: TextStyle(
                        color: primary,
                        fontSize: AppTypography.supporting,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Material download',
                style:
                    Theme.of(context).textTheme.displayLarge?.copyWith(
                      fontSize: AppTypography.mainTitle,
                      fontWeight: FontWeight.w800,
                      color: primary,
                    ) ??
                    TextStyle(
                      fontSize: AppTypography.mainTitle,
                      fontWeight: FontWeight.w800,
                      color: primary,
                    ),
              ),
              const SizedBox(height: 32),
              if (id == null)
                const Text('No kitab selected.')
              else
                AsyncView(
                  value: ref.watch(kitabByIdProvider(id)),
                  onRetry: () => ref.invalidate(kitabByIdProvider(id)),
                  builder: (kitab) {
                    final file = _resolveFile(kitab);
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 20,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF0F7F2),
                            border: Border.all(
                              color: const Color(0xFF55B875),
                            ),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.download_done_outlined,
                                size: 34,
                                color: Color(0xFF37A65A),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Text(
                                  file == null
                                      ? 'No PDF is available for this kitab'
                                      : 'Ready — tap below to open the PDF',
                                  style: TextStyle(
                                    color: primary,
                                    fontSize: AppTypography.cardTitle,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF8F9FA),
                            border: Border.all(
                              color: const Color(0xFFE1E5E8),
                            ),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                Icons.task_outlined,
                                size: 38,
                                color: primary,
                              ),
                              const SizedBox(height: 22),
                              Text(
                                kitab.title,
                                style: const TextStyle(
                                  color: Color(0xFF1B1F1B),
                                  fontSize: AppTypography.cardTitle,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 14),
                              Text(
                                file == null
                                    ? 'PDF not uploaded'
                                    : '${file.fileName} · ${formatFileSize(file.fileSizeBytes)}',
                                style: const TextStyle(
                                  color: Color(0xFF7D858B),
                                  fontSize: AppTypography.supporting,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 28),
                        const Text(
                          'The file is streamed securely from the Medaris server.',
                          style: TextStyle(
                            color: Color(0xFF7D858B),
                            fontSize: AppTypography.body,
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 30),
                        _DownloadCompleteButton(
                          label: 'Open PDF → PDF Reader',
                          primary: true,
                          onTap: () => _open(context, ref, file),
                        ),
                        const SizedBox(height: 14),
                        _DownloadCompleteButton(
                          label: 'Done → Kitab Details',
                          primary: false,
                          onTap: () => context.go(AppRoutes.readerFor(id)),
                        ),
                      ],
                    );
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  MaterialFile? _resolveFile(Kitab kitab) {
    for (final file in kitab.pdfFiles) {
      if (fileId == null || file.id == fileId) return file;
    }
    return null;
  }
}

class _DownloadCompleteButton extends StatelessWidget {
  const _DownloadCompleteButton({
    required this.label,
    required this.primary,
    required this.onTap,
  });

  final String label;
  final bool primary;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: double.infinity,
        height: 64,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: primary ? color : Colors.white,
          border: primary ? null : Border.all(color: color, width: 2),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: primary ? Colors.white : color,
            fontSize: AppTypography.button,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

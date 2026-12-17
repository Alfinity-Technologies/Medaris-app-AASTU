import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/date_format.dart';
import '../../../core/utils/link_launcher.dart';
import '../../../core/widgets/async_view.dart';
import '../../kitabs/application/kitab_providers.dart';
import '../../kitabs/domain/kitab.dart';
import 'widgets/qirat_detail_widgets.dart';

class QiratDetailScreen extends ConsumerWidget {
  const QiratDetailScreen({super.key, this.kitabId});

  final String? kitabId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = kitabId;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 20, 18, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            InkWell(
              onTap: () => context.go(AppRoutes.qirat),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.chevron_left,
                    size: 24,
                    color: Color(0xFF1E5B4C),
                  ),
                  Text(
                    'Qirat',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.primary,
                      fontSize: AppTypography.supporting,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            if (id == null)
              AsyncView<Kitab?>(
                value: ref.watch(currentKitabProvider),
                onRetry: () => ref.invalidate(currentKitabProvider),
                builder: (kitab) => kitab == null
                    ? const Text('No current kitab is published.')
                    : _KitabDetails(kitab: kitab),
              )
            else
              AsyncView(
                value: ref.watch(kitabByIdProvider(id)),
                onRetry: () => ref.invalidate(kitabByIdProvider(id)),
                builder: (kitab) => _KitabDetails(kitab: kitab),
              ),
          ],
        ),
      ),
    );
  }
}

class _KitabDetails extends ConsumerWidget {
  const _KitabDetails({required this.kitab});

  final Kitab kitab;

  Future<void> _openFile(
    BuildContext context,
    WidgetRef ref,
    MaterialFile file,
  ) async {
    try {
      final url = await ref.read(materialFileUrlProvider(file.id).future);
      await openExternalUrl(url);
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not open file: $error')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pdf = kitab.pdf;
    final audioFiles = kitab.audioFiles;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          kitab.title,
          style:
              Theme.of(context).textTheme.displayLarge?.copyWith(
                fontSize: AppTypography.cardTitle,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF1B1F1B),
              ) ??
              const TextStyle(
                fontSize: AppTypography.cardTitle,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1B1F1B),
              ),
        ),
        const SizedBox(height: 18),
        Text(
          kitab.description ??
              '${kitab.category} material from the Qirat program.',
          style: const TextStyle(
            color: Color(0xFF1B1F1B),
            fontSize: AppTypography.body,
            fontWeight: FontWeight.w400,
            height: 1.35,
          ),
        ),
        const SizedBox(height: 24),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 34),
          decoration: BoxDecoration(
            color: const Color(0xFFEAEDEB),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            children: [
              const Icon(
                Icons.article_outlined,
                size: 40,
                color: Color(0xFF8A8F8A),
              ),
              const SizedBox(height: 18),
              Text(
                pdf == null
                    ? 'No PDF uploaded for this kitab'
                    : '${pdf.fileName} · ${formatFileSize(pdf.fileSizeBytes)}',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Color(0xFF1B1F1B),
                  fontSize: AppTypography.supporting,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        Row(
          children: [
            Expanded(
              child: QiratPrimaryButton(
                label: 'View PDF',
                onTap: pdf == null
                    ? () {}
                    : () => _openFile(context, ref, pdf),
              ),
            ),
            const SizedBox(width: 18),
            Expanded(
              child: QiratSecondaryButton(
                label: 'Download PDF',
                onTap: pdf == null
                    ? () {}
                    : () => context.go(
                        AppRoutes.downloadCompleteFor(
                          kitabId: kitab.id,
                          fileId: pdf.id,
                        ),
                      ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 32),
        Text(
          'Audio tracks',
          style:
              Theme.of(context).textTheme.displayLarge?.copyWith(
                fontSize: AppTypography.sectionHeading,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF1B1F1B),
              ) ??
              const TextStyle(
                fontSize: AppTypography.sectionHeading,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1B1F1B),
              ),
        ),
        const SizedBox(height: 18),
        if (audioFiles.isEmpty)
          const Text(
            'No audio tracks uploaded for this kitab.',
            style: TextStyle(
              color: AppColors.mutedInk,
              fontSize: AppTypography.supporting,
            ),
          )
        else ...[
          const Text(
            'Play opens Audio Player',
            style: TextStyle(
              color: Color(0xFF1B1F1B),
              fontSize: AppTypography.supporting,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 24),
          for (final file in audioFiles)
            QiratAudioTrackRow(
              title: file.trackNumber == null
                  ? file.fileName
                  : 'Lesson ${file.trackNumber.toString().padLeft(2, '0')} — ${file.fileName}',
              details: file.details,
              onPlay: () => context.go(
                AppRoutes.audioFor(kitabId: kitab.id, fileId: file.id),
              ),
              onDownload: () => _openFile(context, ref, file),
            ),
        ],
        const SizedBox(height: 22),
      ],
    );
  }
}

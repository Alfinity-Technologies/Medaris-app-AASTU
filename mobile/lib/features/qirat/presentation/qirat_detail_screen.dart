import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/date_format.dart';
import '../../../core/utils/link_launcher.dart';
import '../../../core/widgets/async_view.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../kitabs/application/kitab_providers.dart';
import '../../kitabs/domain/kitab.dart';
import 'widgets/qirat_detail_widgets.dart';

class QiratDetailScreen extends ConsumerWidget {
  const QiratDetailScreen({super.key, this.kitabId});

  final String? kitabId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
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
                  Icon(Icons.chevron_left, size: 24, color: AppColors.green),
                  Text(
                    l10n.qirat,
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
                    ? Text(l10n.qiratNoCurrentKitab)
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
        final l10n = AppLocalizations.of(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.downloadOpenFailed('$error'))),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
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
                color: AppColors.ink,
              ) ??
              TextStyle(
                fontSize: AppTypography.cardTitle,
                fontWeight: FontWeight.w700,
                color: AppColors.ink,
              ),
        ),
        const SizedBox(height: 18),
        Text(
          kitab.description ?? l10n.qiratMaterialFrom(kitab.category),
          style: TextStyle(
            color: AppColors.ink,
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
            color: AppColors.card,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            children: [
              Icon(Icons.article_outlined, size: 40, color: AppColors.mutedInk),
              const SizedBox(height: 18),
              Text(
                pdf == null
                    ? l10n.qiratNoPdfUploaded
                    : l10n.downloadFileMeta(
                        pdf.fileName,
                        formatFileSize(pdf.fileSizeBytes),
                      ),
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.ink,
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
                label: l10n.qiratViewPdf,
                onTap: pdf == null ? () {} : () => _openFile(context, ref, pdf),
              ),
            ),
            const SizedBox(width: 18),
            Expanded(
              child: QiratSecondaryButton(
                label: l10n.qiratDownloadPdf,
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
          l10n.qiratAudioTracks,
          style:
              Theme.of(context).textTheme.displayLarge?.copyWith(
                fontSize: AppTypography.sectionHeading,
                fontWeight: FontWeight.w700,
                color: AppColors.ink,
              ) ??
              TextStyle(
                fontSize: AppTypography.sectionHeading,
                fontWeight: FontWeight.w700,
                color: AppColors.ink,
              ),
        ),
        const SizedBox(height: 18),
        if (audioFiles.isEmpty)
          Text(
            l10n.qiratNoAudioTracks,
            style: TextStyle(
              color: AppColors.mutedInk,
              fontSize: AppTypography.supporting,
            ),
          )
        else ...[
          Text(
            l10n.qiratPlayOpensPlayer,
            style: TextStyle(
              color: AppColors.ink,
              fontSize: AppTypography.supporting,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 24),
          for (final file in audioFiles)
            QiratAudioTrackRow(
              title: file.trackNumber == null
                  ? file.fileName
                  : '${l10n.qiratLesson(file.trackNumber.toString().padLeft(2, '0'))} — ${file.fileName}',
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

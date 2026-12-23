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
      final l10n = AppLocalizations.of(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.downloadOpenFailed('$error'))),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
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
                      l10n.audioKitabDetails,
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
                l10n.downloadMaterial,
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
                Text(l10n.downloadNoKitab)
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
                            color: AppColors.greenWash,
                            border: Border.all(color: AppColors.green),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.download_done_outlined,
                                size: 34,
                                color: AppColors.green,
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Text(
                                  file == null
                                      ? l10n.downloadNoPdf
                                      : l10n.downloadReady,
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
                            color: AppColors.card,
                            border: Border.all(color: AppColors.line),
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
                                style: TextStyle(
                                  color: AppColors.ink,
                                  fontSize: AppTypography.cardTitle,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 14),
                              Text(
                                file == null
                                    ? l10n.downloadPdfNotUploaded
                                    : l10n.downloadFileMeta(
                                        file.fileName,
                                        formatFileSize(file.fileSizeBytes),
                                      ),
                                style: TextStyle(
                                  color: AppColors.mutedInk,
                                  fontSize: AppTypography.supporting,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 28),
                        Text(
                          l10n.downloadStreamed,
                          style: TextStyle(
                            color: Color(0xFF7D858B),
                            fontSize: AppTypography.body,
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 30),
                        _DownloadCompleteButton(
                          label: l10n.downloadOpenPdfReader,
                          primary: true,
                          onTap: () => _open(context, ref, file),
                        ),
                        const SizedBox(height: 14),
                        _DownloadCompleteButton(
                          label: l10n.downloadDone,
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
          color: primary ? color : AppColors.surface,
          border: primary ? null : Border.all(color: color, width: 2),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: primary ? AppColors.canvas : color,
            fontSize: AppTypography.button,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

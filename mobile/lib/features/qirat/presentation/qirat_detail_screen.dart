import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_theme.dart';
import 'widgets/qirat_detail_widgets.dart';

class QiratDetailScreen extends StatelessWidget {
  const QiratDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;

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
                      color: primary,
                      fontSize: AppTypography.supporting,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Tuhfat al-Atfal',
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
            const Text(
              'An introductory tajvid text covering pronunciation and recitation rules. Current Qirat kitab • 24 pages • PDF, 2.4 MB.',
              style: TextStyle(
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
                  Icon(
                    Icons.article_outlined,
                    size: 40,
                    color: const Color(0xFF8A8F8A),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'PDF preview placeholder • Cover / page 1',
                    textAlign: TextAlign.center,
                    style: TextStyle(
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
                    onTap: () => context.go(AppRoutes.reader),
                  ),
                ),
                const SizedBox(width: 18),
                Expanded(
                  child: QiratSecondaryButton(
                    label: 'Download PDF',
                    onTap: () => context.go(AppRoutes.downloadComplete),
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
                    color: Color(0xFF1B1F1B),
                  ) ??
                  const TextStyle(
                    fontSize: AppTypography.sectionHeading,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1B1F1B),
                  ),
            ),
            const SizedBox(height: 18),
            const Text(
              'Play opens Audio Player',
              style: TextStyle(
                color: Color(0xFF1B1F1B),
                fontSize: AppTypography.supporting,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 24),
            QiratAudioTrackRow(
              title: 'Lesson 01 — Introduction',
              details: '8 MB • 08:24',
              onPlay: () => context.go(AppRoutes.audio),
              onDownload: () {},
            ),
            QiratAudioTrackRow(
              title: 'Lesson 02 — Makharij',
              details: '12 MB • 12:18',
              onPlay: () => context.go(AppRoutes.audio),
              onDownload: () {},
            ),
            QiratAudioTrackRow(
              title: 'Lesson 03 — Noon Sakinah',
              details: '10 MB • 10:32',
              onPlay: () => context.go(AppRoutes.audio),
              onDownload: () {},
            ),
            const SizedBox(height: 22),
          ],
        ),
      ),
    );
  }
}

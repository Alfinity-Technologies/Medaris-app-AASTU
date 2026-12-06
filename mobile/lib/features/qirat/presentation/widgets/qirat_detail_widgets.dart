import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';

class QiratAudioTrackRow extends StatelessWidget {
  const QiratAudioTrackRow({
    required this.title,
    required this.details,
    required this.onPlay,
    required this.onDownload,
    super.key,
  });

  final String title;
  final String details;
  final VoidCallback onPlay;
  final VoidCallback onDownload;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
      decoration: BoxDecoration(
        color: const Color(0xFFEAEDEB),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Color(0xFF1B1F1B),
                    fontSize: AppTypography.lessonTitle,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  details,
                  style: const TextStyle(
                    color: Color(0xFF1B1F1B),
                    fontSize: AppTypography.supporting,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
          Row(
            children: [
              TextButton(
                onPressed: onPlay,
                style: TextButton.styleFrom(
                  foregroundColor: const Color(0xFF1E5B4C),
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                ),
                child: const Text(
                  'Play',
                  style: TextStyle(
                    fontSize: AppTypography.button,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              TextButton(
                onPressed: onDownload,
                style: TextButton.styleFrom(
                  foregroundColor: const Color(0xFF1E5B4C),
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                ),
                child: const Text(
                  'Download',
                  style: TextStyle(
                    fontSize: AppTypography.button,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class QiratPrimaryButton extends StatelessWidget {
  const QiratPrimaryButton({
    required this.label,
    required this.onTap,
    super.key,
  });

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        height: 52,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: const Color(0xFF1E5B4C),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: AppTypography.button,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class QiratSecondaryButton extends StatelessWidget {
  const QiratSecondaryButton({
    required this.label,
    required this.onTap,
    super.key,
  });

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        height: 52,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFF1E5B4C), width: 2),
        ),
        child: Text(
          label,
          style: const TextStyle(
            color: Color(0xFF1E5B4C),
            fontSize: AppTypography.button,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

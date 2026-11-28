import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_routes.dart';

class DownloadCompleteScreen extends StatelessWidget {
  const DownloadCompleteScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              InkWell(
                onTap: () => context.go(AppRoutes.reader),
                borderRadius: BorderRadius.circular(8),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.chevron_left, size: 24, color: primary),
                    Text(
                      'Kitab Details',
                      style: TextStyle(
                        color: primary,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Download complete',
                style:
                    Theme.of(context).textTheme.displayLarge?.copyWith(
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -1.5,
                      color: primary,
                    ) ??
                    TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      color: primary,
                    ),
              ),
              const SizedBox(height: 82),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 20,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFF0F7F2),
                  border: Border.all(color: const Color(0xFF55B875)),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.check_circle_outline,
                      size: 34,
                      color: Color(0xFF37A65A),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        'Success — PDF saved for offline use',
                        style: TextStyle(
                          color: primary,
                          fontSize: 16,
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
                  border: Border.all(color: const Color(0xFFE1E5E8)),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.task_outlined, size: 38, color: primary),
                    const SizedBox(height: 22),
                    const Text(
                      'Tuhfat al-Atfal',
                      style: TextStyle(
                        color: Color(0xFF1B1F1B),
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'PDF, 2.4 MB',
                      style: TextStyle(color: Color(0xFF7D858B), fontSize: 14),
                    ),
                    const SizedBox(height: 20),
                    const Divider(height: 1, color: Color(0xFFE1E5E8)),
                    const SizedBox(height: 18),
                    Text(
                      'Download: Complete',
                      style: TextStyle(
                        color: primary,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),
              const Text(
                'You can read this document without a network connection.',
                style: TextStyle(
                  color: Color(0xFF7D858B),
                  fontSize: 14,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 30),
              _DownloadCompleteButton(
                label: 'Open saved PDF → PDF Reader',
                primary: true,
                onTap: () => context.go(AppRoutes.reader),
              ),
              const SizedBox(height: 14),
              _DownloadCompleteButton(
                label: 'Done → Kitab Details',
                primary: false,
                onTap: () => context.go(AppRoutes.reader),
              ),
            ],
          ),
        ),
      ),
    );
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
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

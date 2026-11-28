import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_routes.dart';

class AudioPlayerScreen extends StatelessWidget {
  const AudioPlayerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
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
                  const Text(
                    'Kitab Details',
                    style: TextStyle(
                      color: Color(0xFF1E5B4C),
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Audio Player',
              style:
                  Theme.of(context).textTheme.displayLarge?.copyWith(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -2,
                    color: const Color(0xFF1E5B4C),
                  ) ??
                  const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF1E5B4C),
                  ),
            ),
            const SizedBox(height: 18),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 40),
              decoration: BoxDecoration(
                color: const Color(0xFFEAEDEB),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                children: [
                  Icon(
                    Icons.headset_outlined,
                    size: 48,
                    color: const Color(0xFF8C928F),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'Audio / kitab artwork placeholder',
                    style: TextStyle(
                      color: Color(0xFF1B1F1B),
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),
            Text(
              'Lesson 03 — Noon Sakinah',
              style:
                  Theme.of(context).textTheme.displayLarge?.copyWith(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -1.4,
                    color: const Color(0xFF1B1F1B),
                  ) ??
                  const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF1B1F1B),
                  ),
            ),
            const SizedBox(height: 14),
            const Text(
              'Tuhfat al-Atfal • Qirat Program',
              style: TextStyle(
                color: Color(0xFF1B1F1B),
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              '• Now playing • Streaming audio',
              style: TextStyle(
                color: Color(0xFF1B1F1B),
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 26),
            SliderTheme(
              data: SliderTheme.of(context).copyWith(
                activeTrackColor: primary,
                inactiveTrackColor: const Color(0xFFD8D9D8),
                thumbColor: primary,
                overlayColor: primary.withValues(alpha: 0.12),
                thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 10),
                trackHeight: 5,
              ),
              child: Slider(value: 0.35, onChanged: (_) {}),
            ),
            const SizedBox(height: 2),
            const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '03:42 elapsed',
                  style: TextStyle(fontSize: 12, color: Color(0xFF1B1F1B)),
                ),
                Text(
                  '10:32 total',
                  style: TextStyle(fontSize: 12, color: Color(0xFF1B1F1B)),
                ),
              ],
            ),
            const SizedBox(height: 18),
            const Center(
              child: Text(
                'Drag progress bar to seek.',
                style: TextStyle(
                  color: Color(0xFF1B1F1B),
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _MiniControl(
                  label: 'Back 15 sec',
                  icon: Icons.replay_30_rounded,
                  onTap: () {},
                ),
                InkWell(
                  onTap: () {},
                  borderRadius: BorderRadius.circular(18),
                  child: Container(
                    width: 112,
                    height: 64,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: primary,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: const Text(
                      'Pause',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                _MiniControl(
                  label: 'Forward 15 sec',
                  icon: Icons.forward_30_rounded,
                  onTap: () {},
                ),
              ],
            ),
            const SizedBox(height: 34),
            Container(
              width: double.infinity,
              height: 56,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: primary,
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Text(
                'Download Audio • 10 MB',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniControl extends StatelessWidget {
  const _MiniControl({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 140,
        child: Column(
          children: [
            Icon(icon, size: 28, color: const Color(0xFF1E5B4C)),
            const SizedBox(height: 8),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Color(0xFF1E5B4C),
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

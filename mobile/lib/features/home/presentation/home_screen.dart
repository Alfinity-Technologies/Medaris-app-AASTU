import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(8, 22, 8, 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 0),
              child: Row(
                children: [
                  const Expanded(
                    child: Row(
                      children: [
                        SizedBox(
                          width: 44,
                          height: 44,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: AppColors.greenWash,
                              shape: BoxShape.circle,
                            ),
                            child: Center(
                              child: Text(
                                'Ia',
                                style: TextStyle(
                                  color: AppColors.green,
                                  fontSize: AppTypography.cardTitle,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(width: 12),
                        Text(
                          'Home',
                          style: TextStyle(
                            color: AppColors.green,
                            fontSize: AppTypography.mainTitle,
                            height: 1,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () => context.go(AppRoutes.notifications),
                    icon: const Icon(Icons.notifications_outlined, size: 30),
                    label: const Text(
                      'Notifications (2)',
                      style: TextStyle(
                        fontSize: AppTypography.supporting,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.green,
                      padding: EdgeInsets.zero,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 26),
            const Text(
              'Assalamu alaikum, Amina',
              style: TextStyle(
                color: AppColors.ink,
                fontSize: AppTypography.greeting,
                height: 1.15,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Monday, 19 Oct 2026 • Your campus at a glance',
              style: TextStyle(
                color: AppColors.mutedInk,
                fontSize: AppTypography.supporting,
                height: 1.35,
                fontWeight: FontWeight.w400,
              ),
            ),
            const SizedBox(height: 24),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
              decoration: BoxDecoration(
                color: AppColors.greenWash,
                border: Border.all(color: const Color(0xFFE1EBE6)),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'CURRENT KITAB · QIRAT PROGRAM',
                    style: TextStyle(
                      color: AppColors.green,
                      fontSize: AppTypography.metadata,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Tuhfat al-Atfal',
                    style: TextStyle(
                      color: AppColors.ink,
                      fontSize: AppTypography.cardTitle,
                      height: 1.1,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Continue Lesson 03 — Noon Sakinah',
                    style: TextStyle(
                      color: AppColors.mutedInk,
                      fontSize: AppTypography.lessonTitle,
                      height: 1.35,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    height: 68,
                    child: ElevatedButton(
                      onPressed: () => context.go(AppRoutes.reader),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.green,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Open current kitab',
                            style: TextStyle(
                              fontSize: AppTypography.button,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          SizedBox(width: 8),
                          Icon(Icons.arrow_forward, size: 22),
                          SizedBox(width: 8),
                          Text(
                            'Kitab Details',
                            style: TextStyle(
                              fontSize: AppTypography.button,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Latest Qirat announcements',
              style: TextStyle(
                color: AppColors.ink,
                fontSize: AppTypography.sectionHeading,
                height: 1.15,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            TextButton(
              onPressed: () => context.go(AppRoutes.notifications),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.green,
                padding: EdgeInsets.zero,
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'All updates',
                    style: TextStyle(fontSize: AppTypography.supporting, fontWeight: FontWeight.w500),
                  ),
                  SizedBox(width: 8),
                  Icon(Icons.arrow_forward, size: 20),
                  SizedBox(width: 8),
                  Text(
                    'Notifications',
                    style: TextStyle(fontSize: AppTypography.supporting, fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              '• Lesson 03 PDF and audio are now available.',
              style: TextStyle(
                color: AppColors.ink,
                fontSize: AppTypography.body,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              '• Tuesday class moved to Room B-204. Time unchanged.',
              style: TextStyle(
                color: AppColors.ink,
                fontSize: AppTypography.body,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Upcoming events',
                    style: TextStyle(
                      color: AppColors.ink,
                      fontSize: AppTypography.sectionHeading,
                      height: 1.15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () => context.go(AppRoutes.events),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.green,
                    padding: EdgeInsets.zero,
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'View all',
                        style: TextStyle(
                          fontSize: AppTypography.supporting,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      SizedBox(width: 6),
                      Icon(Icons.arrow_forward, size: 18),
                      SizedBox(width: 6),
                      Text(
                        'Events',
                        style: TextStyle(
                          fontSize: AppTypography.supporting,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Material(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              child: InkWell(
                onTap: () => context.push(AppRoutes.eventDetails('muhadera')),
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.line),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Muhadera: Adab of Learning',
                        style: TextStyle(
                          color: AppColors.ink,
                          fontSize: AppTypography.cardTitle,
                          height: 1.15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(height: 12),
                      Text(
                        'Thu, 22 Oct · 16:00–17:00 · Main Hall',
                        style: TextStyle(
                          color: AppColors.mutedInk,
                          fontSize: AppTypography.supporting,
                          height: 1.35,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      SizedBox(height: 14),
                      Text(
                        'Tap event → Event Details',
                        style: TextStyle(
                          color: AppColors.green,
                          fontSize: AppTypography.supporting,
                          height: 1.35,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

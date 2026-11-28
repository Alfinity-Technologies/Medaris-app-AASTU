import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_routes.dart';

class QiratScreen extends StatelessWidget {
  const QiratScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Qirat materials',
              style:
                  Theme.of(context).textTheme.displayLarge?.copyWith(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    height: 1.08,
                    fontFamily: 'Roboto',
                    color: color,
                  ) ??
                  const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF1E5B4C),
                  ),
            ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
              decoration: BoxDecoration(
                color: const Color(0xFFEAEDEB),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.book_rounded, size: 28, color: color),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'CURRENT KITAB • 3 AUDIO LESSONS • PDF, 2.4 MB',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: color,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'Tuhfat al-Atfal',
                    style:
                        Theme.of(context).textTheme.displayLarge?.copyWith(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          height: 1.08,
                          fontFamily: 'Roboto',
                          color: Color(0xFF1B1F1B),
                        ) ??
                        const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF1B1F1B),
                        ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'An introductory tajvid text...',
                    style:
                        Theme.of(context).textTheme.bodyLarge?.copyWith(
                          fontSize: 14,
                          color: const Color(0xFF666F69),
                          fontWeight: FontWeight.w400,
                        ) ??
                        const TextStyle(fontSize: 14, color: Color(0xFF666F69)),
                  ),
                  const SizedBox(height: 22),
                  Row(
                    children: [
                      Expanded(
                        child: InkWell(
                          onTap: () => context.go(AppRoutes.reader),
                          borderRadius: BorderRadius.circular(16),
                          child: Container(
                            height: 68,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: color,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: const Text(
                              'Open PDF',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 18),
                      Expanded(
                        child: InkWell(
                          onTap: () => context.go(AppRoutes.audio),
                          borderRadius: BorderRadius.circular(16),
                          child: Container(
                            height: 68,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: Colors.transparent,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: const Color(0xFF1E5B4C),
                                width: 2,
                              ),
                            ),
                            child: const Text(
                              'Listen to Audio',
                              style: TextStyle(
                                color: Color(0xFF1E5B4C),
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 26),
            Text(
              'Previous kitabs',
              style:
                  Theme.of(context).textTheme.displayLarge?.copyWith(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    fontFamily: 'Roboto',
                    color: const Color(0xFF1B1F1B),
                  ) ??
                  const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF1B1F1B),
                  ),
            ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: const Color(0xFFEAEDEB),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Completed',
                    style: TextStyle(
                      color: color,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Al-Qa\'idah an-Nuraniyyah',
                    style: TextStyle(
                      color: Color(0xFF1B1F1B),
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      fontFamily: 'Roboto',
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'View details →',
                    style: TextStyle(
                      color: color,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),
            Text(
              'Qirat announcements',
              style:
                  Theme.of(context).textTheme.displayLarge?.copyWith(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    fontFamily: 'Roboto',
                    color: const Color(0xFF1B1F1B),
                  ) ??
                  const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF1B1F1B),
                  ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Lesson 03 PDF and audio are now available.',
              style: TextStyle(
                color: Color(0xFF1B1F1B),
                fontSize: 14,
                fontWeight: FontWeight.w400,
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              'Tuesday room changed to B-204. Time unchanged.',
              style: TextStyle(
                color: Color(0xFF1B1F1B),
                fontSize: 14,
                fontWeight: FontWeight.w400,
              ),
            ),
            const SizedBox(height: 20),
            InkWell(
              onTap: () => context.go(AppRoutes.schedule),
              borderRadius: BorderRadius.circular(16),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 16,
                ),
                decoration: BoxDecoration(
                  color: Colors.transparent,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: color, width: 2),
                ),
                child: const Text(
                  'View weekly schedule.Tue, 20 Oct . 08:00 ',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Color(0xFF1E5B4C),
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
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

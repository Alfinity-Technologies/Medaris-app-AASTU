import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/date_format.dart';
import '../../../core/widgets/async_view.dart';
import '../../events/domain/campus_event.dart';
import '../../profile/application/device_providers.dart';
import '../application/home_providers.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboard = ref.watch(homeDashboardProvider);
    final profile = ref.watch(deviceProfileProvider);
    final name = profile.when(
      data: (value) => value.displayName,
      loading: () => 'Student',
      error: (_, _) => 'Student',
    );

    return SafeArea(
      bottom: false,
      child: AsyncView(
        value: dashboard,
        onRetry: () => ref.invalidate(homeDashboardProvider),
        builder: (data) => SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(8, 22, 8, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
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
                    label: Text(
                      'Notifications (${data.unreadNotificationCount})',
                      style: const TextStyle(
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
              const SizedBox(height: 26),
              Text(
                'Assalamu alaikum, $name',
                style: const TextStyle(
                  color: AppColors.ink,
                  fontSize: AppTypography.greeting,
                  height: 1.15,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '${formatDate(DateTime.now())} • Your campus at a glance',
                style: const TextStyle(
                  color: AppColors.mutedInk,
                  fontSize: AppTypography.supporting,
                  height: 1.35,
                  fontWeight: FontWeight.w400,
                ),
              ),
              const SizedBox(height: 24),
              _CurrentKitabCard(data: data),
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
                      style: TextStyle(
                        fontSize: AppTypography.supporting,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    SizedBox(width: 8),
                    Icon(Icons.arrow_forward, size: 20),
                    SizedBox(width: 8),
                    Text(
                      'Notifications',
                      style: TextStyle(
                        fontSize: AppTypography.supporting,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              if (data.latestAnnouncements.isEmpty)
                const Text(
                  'No announcements yet.',
                  style: TextStyle(
                    color: AppColors.mutedInk,
                    fontSize: AppTypography.body,
                  ),
                )
              else
                for (final announcement in data.latestAnnouncements.take(3))
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(
                      '• ${announcement.title}: ${announcement.body}',
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.ink,
                        fontSize: AppTypography.body,
                        height: 1.4,
                      ),
                    ),
                  ),
              const SizedBox(height: 6),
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
              if (data.upcomingEvents.isEmpty)
                const Text(
                  'No upcoming events.',
                  style: TextStyle(
                    color: AppColors.mutedInk,
                    fontSize: AppTypography.body,
                  ),
                )
              else
                _UpcomingEventCard(event: data.upcomingEvents.first),
            ],
          ),
        ),
      ),
    );
  }
}

class _CurrentKitabCard extends StatelessWidget {
  const _CurrentKitabCard({required this.data});

  final HomeDashboard data;

  @override
  Widget build(BuildContext context) {
    final kitab = data.currentKitab;
    final nextSession = data.upcomingQiratSessions.isEmpty
        ? null
        : data.upcomingQiratSessions.first;

    return Container(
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
          Text(
            kitab?.title ?? 'No current kitab',
            style: const TextStyle(
              color: AppColors.ink,
              fontSize: AppTypography.cardTitle,
              height: 1.1,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            kitab?.description?.isNotEmpty == true
                ? kitab!.description!
                : nextSession != null
                ? 'Next session: ${nextSession.title} · ${nextSession.timeLabel}'
                : 'Open the Qirat tab to browse all materials.',
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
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
              onPressed: kitab == null
                  ? null
                  : () => context.go(AppRoutes.readerFor(kitab.id)),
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
    );
  }
}

class _UpcomingEventCard extends StatelessWidget {
  const _UpcomingEventCard({required this.event});

  final CampusEvent event;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: () => context.push(AppRoutes.eventDetails(event.id)),
        borderRadius: BorderRadius.circular(16),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.line),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                event.title,
                style: const TextStyle(
                  color: AppColors.ink,
                  fontSize: AppTypography.cardTitle,
                  height: 1.15,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                '${event.date} · ${event.time} · ${event.location}',
                style: const TextStyle(
                  color: AppColors.mutedInk,
                  fontSize: AppTypography.supporting,
                  height: 1.35,
                  fontWeight: FontWeight.w400,
                ),
              ),
              const SizedBox(height: 14),
              const Text(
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
    );
  }
}

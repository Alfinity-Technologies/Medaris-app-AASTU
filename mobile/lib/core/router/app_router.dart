import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/downloads/presentation/download_complete_screen.dart';
import '../../features/events/presentation/event_details_screen.dart';
import '../../features/events/presentation/events_screen.dart';
import '../../features/events/presentation/upcoming_events_screen.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/notifications/presentation/notifications_screen.dart';
import '../../features/qirat/presentation/audio_player_screen.dart';
import '../../features/qirat/presentation/qirat_detail_screen.dart';
import '../../features/qirat/presentation/qirat_screen.dart';
import '../../features/schedule/presentation/weekly_qirat_schedule_screen.dart';
import '../../features/onboarding/presentation/splash_screen.dart';
import '../../features/profile/presentation/profile_screen.dart';
import '../widgets/app_shell.dart';
import '../widgets/module_placeholder_screen.dart';
import 'app_routes.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: AppRoutes.onboarding,
    routes: [
      GoRoute(
        path: AppRoutes.onboarding,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.downloadComplete,
        builder: (context, state) => DownloadCompleteScreen(
          kitabId: state.uri.queryParameters['kitabId'],
          fileId: state.uri.queryParameters['fileId'],
        ),
      ),
      ShellRoute(
        builder: (context, state, child) => AppShell(child: child),
        routes: [
          GoRoute(
            path: AppRoutes.home,
            builder: (context, state) => const HomeScreen(),
          ),
          GoRoute(
            path: AppRoutes.qirat,
            builder: (context, state) => const QiratScreen(),
          ),
          GoRoute(
            path: AppRoutes.reader,
            builder: (context, state) => QiratDetailScreen(
              kitabId: state.uri.queryParameters['kitabId'],
            ),
          ),
          GoRoute(
            path: AppRoutes.audio,
            builder: (context, state) => AudioPlayerScreen(
              kitabId: state.uri.queryParameters['kitabId'],
              fileId: state.uri.queryParameters['fileId'],
            ),
          ),
          GoRoute(
            path: AppRoutes.downloads,
            builder: (context, state) => const ModulePlaceholderScreen(),
          ),
          GoRoute(
            path: AppRoutes.schedule,
            builder: (context, state) => const WeeklyQiratScheduleScreen(),
          ),
          GoRoute(
            path: AppRoutes.events,
            builder: (context, state) => const EventsScreen(),
          ),
          GoRoute(
            path: AppRoutes.upcomingEvents,
            builder: (context, state) => const UpcomingEventsScreen(),
          ),
          GoRoute(
            path: AppRoutes.eventDetailsPath,
            builder: (context, state) =>
                EventDetailsScreen(eventId: state.pathParameters['eventId']!),
          ),
          GoRoute(
            path: AppRoutes.notifications,
            builder: (context, state) => const NotificationsScreen(),
          ),
          GoRoute(
            path: AppRoutes.profile,
            builder: (context, state) => const ProfileScreen(),
          ),
        ],
      ),
    ],
  );

  ref.onDispose(router.dispose);
  return router;
});

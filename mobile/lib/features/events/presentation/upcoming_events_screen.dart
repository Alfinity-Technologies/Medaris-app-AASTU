import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import 'widgets/event_widgets.dart';

class UpcomingEventsScreen extends StatelessWidget {
  const UpcomingEventsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
        children: [
          Text(
            'Events — no upcoming events',
            style: Theme.of(context).textTheme.headlineLarge?.copyWith(
              color: AppColors.green,
              fontSize: AppTypography.mainTitle,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 22),
          const EventTabs(upcomingSelected: true),
          const SizedBox(height: 20),
          Text(
            'Upcoming = after this week · From 26 Oct 2026',
            style: Theme.of(context).textTheme.bodyLarge
                ?.copyWith(
                  color: AppColors.mutedInk,
                  fontSize: AppTypography.body,
                ),
          ),
          const SizedBox(height: 20),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(24, 34, 24, 30),
            decoration: BoxDecoration(
              color: const Color(0xFFF7F8F9),
              border: Border.all(color: AppColors.line),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              children: [
                const Icon(
                  Icons.event_busy_outlined,
                  size: 52,
                  color: AppColors.mutedInk,
                ),
                const SizedBox(height: 24),
                Text(
                  'No upcoming events yet',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleLarge
                      ?.copyWith(
                  fontSize: AppTypography.sectionHeading,
                  fontWeight: FontWeight.w700,
                ),
                ),
                const SizedBox(height: 18),
                const Text(
                  'There are no published events after 25 Oct. Check this week\'s events, or refresh later for campus updates.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.mutedInk,
                    fontSize: AppTypography.body,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          EventActionButton(
            label: 'View This Week → Events',
            onPressed: () => context.go(AppRoutes.events),
          ),
          const SizedBox(height: 12),
          EventActionButton(
            label: 'Refresh upcoming events',
            outlined: true,
            onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('No new events are available yet.')),
            ),
          ),
        ],
      ),
    );
  }
}

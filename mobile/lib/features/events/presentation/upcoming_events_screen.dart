import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/async_view.dart';
import '../application/event_providers.dart';
import 'widgets/event_widgets.dart';

class UpcomingEventsScreen extends ConsumerWidget {
  const UpcomingEventsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final upcoming = ref.watch(upcomingEventsProvider);

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
        children: [
          Text(
            'Events — upcoming',
            style: Theme.of(context).textTheme.headlineLarge?.copyWith(
              color: AppColors.green,
              fontSize: AppTypography.mainTitle,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 22),
          const EventTabs(upcomingSelected: true),
          const SizedBox(height: 20),
          AsyncView(
            value: upcoming,
            onRetry: () => ref.invalidate(upcomingEventsProvider),
            builder: (events) {
              if (events.isEmpty) {
                return const _NoUpcomingEvents();
              }

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${events.length} upcoming events · After today.',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: AppColors.mutedInk,
                      fontSize: AppTypography.body,
                    ),
                  ),
                  const SizedBox(height: 20),
                  for (final event in events)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: EventCard(
                        event: event,
                        onTap: () =>
                            context.push(AppRoutes.eventDetails(event.id)),
                      ),
                    ),
                ],
              );
            },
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
            onPressed: () => ref.invalidate(upcomingEventsProvider),
          ),
        ],
      ),
    );
  }
}

class _NoUpcomingEvents extends StatelessWidget {
  const _NoUpcomingEvents();

  @override
  Widget build(BuildContext context) {
    return Container(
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
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontSize: AppTypography.sectionHeading,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'There are no published events after today. Check this week\'s events, or refresh later for campus updates.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.mutedInk,
              fontSize: AppTypography.body,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

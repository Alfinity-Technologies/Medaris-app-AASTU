import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/async_view.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../application/event_providers.dart';
import 'widgets/event_widgets.dart';

class UpcomingEventsScreen extends ConsumerWidget {
  const UpcomingEventsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final upcoming = ref.watch(upcomingEventsProvider);

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
        children: [
          Text(
            l10n.eventsUpcomingTitle,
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
                    l10n.eventsUpcomingCount(events.length),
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
            label: l10n.eventsViewThisWeek,
            onPressed: () => context.go(AppRoutes.events),
          ),
          const SizedBox(height: 12),
          EventActionButton(
            label: l10n.eventsRefreshUpcoming,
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
    final l10n = AppLocalizations.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(24, 34, 24, 30),
      decoration: BoxDecoration(
        color: AppColors.card,
        border: Border.all(color: AppColors.line),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Icon(Icons.event_busy_outlined, size: 52, color: AppColors.mutedInk),
          const SizedBox(height: 24),
          Text(
            l10n.eventsNoUpcoming,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontSize: AppTypography.sectionHeading,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 18),
          Text(
            l10n.eventsNoUpcomingBody,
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

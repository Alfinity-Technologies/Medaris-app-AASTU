import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/async_view.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../application/event_providers.dart';
import '../domain/campus_event.dart';
import 'widgets/event_widgets.dart';

class EventsScreen extends ConsumerWidget {
  const EventsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final events = ref.watch(eventsProvider);

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
        children: [
          Text(
            l10n.eventsTitle,
            style: Theme.of(context).textTheme.headlineLarge?.copyWith(
              color: AppColors.green,
              fontSize: AppTypography.mainTitle,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 22),
          const EventTabs(upcomingSelected: false),
          const SizedBox(height: 20),
          AsyncView(
            value: events,
            onRetry: () => ref.invalidate(eventsProvider),
            builder: (list) => _EventsList(events: list),
          ),
        ],
      ),
    );
  }
}

class _EventsList extends StatelessWidget {
  const _EventsList({required this.events});

  final List<CampusEvent> events;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (events.isEmpty) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: 32),
        child: Text(
          l10n.eventsNone,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppColors.mutedInk,
            fontSize: AppTypography.body,
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.eventsCount(events.length),
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            color: AppColors.mutedInk,
            fontSize: AppTypography.body,
            height: 1.45,
          ),
        ),
        const SizedBox(height: 20),
        for (final event in events)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: EventCard(
              event: event,
              onTap: () => context.push(AppRoutes.eventDetails(event.id)),
            ),
          ),
      ],
    );
  }
}

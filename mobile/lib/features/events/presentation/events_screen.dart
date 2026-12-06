import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../domain/campus_event.dart';
import 'widgets/event_widgets.dart';

class EventsScreen extends StatelessWidget {
  const EventsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
        children: [
          Text(
            'Mesjid events',
            style: Theme.of(context).textTheme.headlineLarge?.copyWith(
              color: AppColors.green,
              fontSize: AppTypography.mainTitle,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 22),
          EventTabs(upcomingSelected: false),
          const SizedBox(height: 20),
          Text(
            '19–25 Oct 2026 · 4 events · Tap a card to view Event Details.',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: AppColors.mutedInk,
              fontSize: AppTypography.body,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 20),
          for (final event in campusEvents)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: EventCard(
                event: event,
                onTap: () => context.push(AppRoutes.eventDetails(event.id)),
              ),
            ),
        ],
      ),
    );
  }
}

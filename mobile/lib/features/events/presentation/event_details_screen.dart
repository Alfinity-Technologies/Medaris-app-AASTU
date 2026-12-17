import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/async_view.dart';
import '../application/event_providers.dart';
import 'widgets/event_widgets.dart';

class EventDetailsScreen extends ConsumerWidget {
  const EventDetailsScreen({required this.eventId, super.key});

  final String eventId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final event = ref.watch(eventByIdProvider(eventId));

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () => context.go(AppRoutes.events),
              icon: const Icon(Icons.chevron_left),
              label: const Text('Events'),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.green,
                padding: EdgeInsets.zero,
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'Event Details',
            style: Theme.of(context).textTheme.headlineLarge?.copyWith(
              color: AppColors.green,
              fontSize: AppTypography.mainTitle,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 24),
          AsyncView(
            value: event,
            onRetry: () => ref.invalidate(eventByIdProvider(eventId)),
            builder: (data) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  data.title,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 22),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 38),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEDEFF0),
                    border: Border.all(color: AppColors.line),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.image_outlined,
                        size: 48,
                        color: AppColors.mutedInk,
                      ),
                      const SizedBox(height: 18),
                      Text(
                        data.posterStorageKey == null
                            ? 'No event poster · ${data.type}'
                            : 'Event poster · ${data.type}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: AppColors.mutedInk,
                          fontSize: AppTypography.supporting,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                EventInfoRow(label: 'Date', value: data.date),
                EventInfoRow(
                  label: 'Time',
                  value: '${data.time} · Campus local time',
                ),
                EventInfoRow(label: 'Location', value: data.location),
                EventInfoRow(label: 'Type', value: data.type),
                const SizedBox(height: 20),
                Text(
                  data.description,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: 22),
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF7F8F9),
                    border: Border.all(color: AppColors.line),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Text(
                    data.isPast
                        ? 'This event has already taken place.'
                        : 'This event is upcoming. Check back for updates.',
                    style: const TextStyle(
                      color: AppColors.mutedInk,
                      fontSize: AppTypography.supporting,
                      height: 1.45,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

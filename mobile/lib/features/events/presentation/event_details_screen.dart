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

class EventDetailsScreen extends ConsumerWidget {
  const EventDetailsScreen({required this.eventId, super.key});

  final String eventId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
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
              label: Text(l10n.events),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.green,
                padding: EdgeInsets.zero,
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            l10n.eventsDetailsTitle,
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
                    color: AppColors.card,
                    border: Border.all(color: AppColors.line),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        Icons.image_outlined,
                        size: 48,
                        color: AppColors.mutedInk,
                      ),
                      const SizedBox(height: 18),
                      Text(
                        data.posterStorageKey == null
                            ? l10n.eventsNoPosterType(data.type)
                            : l10n.eventsPosterType(data.type),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AppColors.mutedInk,
                          fontSize: AppTypography.supporting,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                EventInfoRow(label: l10n.eventsDateLabel, value: data.date),
                EventInfoRow(
                  label: l10n.eventsTimeLabel,
                  value: l10n.eventsCampusTime(data.time),
                ),
                EventInfoRow(
                  label: l10n.eventsLocationLabel,
                  value: data.location,
                ),
                EventInfoRow(label: l10n.eventsTypeLabel, value: data.type),
                const SizedBox(height: 20),
                Text(
                  data.description,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: 22),
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: AppColors.card,
                    border: Border.all(color: AppColors.line),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Text(
                    data.isPast
                        ? l10n.eventsPastNote
                        : l10n.eventsUpcomingNote,
                    style: TextStyle(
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

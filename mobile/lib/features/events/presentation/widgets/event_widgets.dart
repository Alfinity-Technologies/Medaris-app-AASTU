import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/campus_event.dart';

class EventTabs extends StatelessWidget {
  const EventTabs({required this.upcomingSelected, super.key});

  final bool upcomingSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(
      children: [
        Expanded(
          child: EventTabButton(
            label: upcomingSelected
                ? l10n.eventsThisWeek
                : l10n.eventsThisWeekSelected,
            selected: !upcomingSelected,
            onPressed: () => context.go(AppRoutes.events),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: EventTabButton(
            label: upcomingSelected
                ? l10n.eventsUpcomingSelected
                : l10n.eventsUpcoming,
            selected: upcomingSelected,
            onPressed: () => context.go(AppRoutes.upcomingEvents),
          ),
        ),
      ],
    );
  }
}

class EventTabButton extends StatelessWidget {
  const EventTabButton({
    required this.label,
    required this.selected,
    required this.onPressed,
    super.key,
  });

  final String label;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      child: selected
          ? FilledButton(
              onPressed: onPressed,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.green,
                foregroundColor: AppColors.canvas,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(label, textAlign: TextAlign.center),
            )
          : OutlinedButton(
              onPressed: onPressed,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.green,
                side: BorderSide(color: AppColors.green, width: 1.5),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(label, textAlign: TextAlign.center),
            ),
    );
  }
}

class EventCard extends StatelessWidget {
  const EventCard({required this.event, required this.onTap, super.key});

  final CampusEvent event;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Material(
      color: AppColors.card,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.line),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                event.title,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontSize: AppTypography.cardTitle,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '${event.date} · ${event.time}',
                style: TextStyle(
                  color: AppColors.green,
                  fontSize: AppTypography.supporting,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                l10n.eventsLocationValue(event.location),
                style: TextStyle(
                  color: AppColors.mutedInk,
                  fontSize: AppTypography.supporting,
                  fontWeight: FontWeight.w400,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                l10n.eventsTypeValue(event.type),
                style: TextStyle(
                  color: AppColors.mutedInk,
                  fontSize: AppTypography.supporting,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class EventActionButton extends StatelessWidget {
  const EventActionButton({
    required this.label,
    required this.onPressed,
    this.outlined = false,
    super.key,
  });

  final String label;
  final VoidCallback onPressed;
  final bool outlined;

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
    );
    return SizedBox(
      height: 54,
      width: double.infinity,
      child: outlined
          ? OutlinedButton(
              onPressed: onPressed,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.green,
                side: BorderSide(color: AppColors.green, width: 1.5),
                shape: shape,
                textStyle: const TextStyle(
                  fontSize: AppTypography.button,
                  fontWeight: FontWeight.w600,
                ),
              ),
              child: Text(label, textAlign: TextAlign.center),
            )
          : FilledButton(
              onPressed: onPressed,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.green,
                foregroundColor: AppColors.canvas,
                shape: shape,
                textStyle: const TextStyle(
                  fontSize: AppTypography.button,
                  fontWeight: FontWeight.w600,
                ),
              ),
              child: Text(label, textAlign: TextAlign.center),
            ),
    );
  }
}

class EventInfoRow extends StatelessWidget {
  const EventInfoRow({required this.label, required this.value, super.key});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 90,
            child: Text(
              label,
              style: TextStyle(
                color: AppColors.mutedInk,
                fontSize: AppTypography.supporting,
                fontWeight: FontWeight.w400,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                color: AppColors.ink,
                fontSize: AppTypography.body,
                fontWeight: FontWeight.w400,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

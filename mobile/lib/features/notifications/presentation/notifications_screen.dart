import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/network/api_session.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/async_view.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../application/notification_providers.dart';
import '../data/notifications_repository.dart';
import '../domain/app_notification.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  IconData _iconFor(String type) {
    return switch (type) {
      'KITAB' => Icons.menu_book_outlined,
      'EVENT' => Icons.event_outlined,
      'SCHEDULE' => Icons.schedule_outlined,
      _ => Icons.campaign_outlined,
    };
  }

  Future<void> _toggleRead(
    BuildContext context,
    WidgetRef ref,
    AppNotification notification,
  ) async {
    try {
      final session = await ref.read(apiSessionProvider.future);
      final repository = NotificationsRepository(session);
      if (notification.isRead) {
        await repository.markUnread(notification.id);
      } else {
        await repository.markRead(notification.id);
      }
      ref.invalidate(notificationsProvider);
      ref.invalidate(unreadNotificationCountProvider);
    } catch (error) {
      if (!context.mounted) return;
      final l10n = AppLocalizations.of(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.notificationsUpdateFailed('$error'))),
      );
    }
  }

  Future<void> _markAllRead(BuildContext context, WidgetRef ref) async {
    try {
      final session = await ref.read(apiSessionProvider.future);
      await NotificationsRepository(session).markAllRead();
      ref.invalidate(notificationsProvider);
      ref.invalidate(unreadNotificationCountProvider);
    } catch (error) {
      if (!context.mounted) return;
      final l10n = AppLocalizations.of(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.notificationsUpdateFailed('$error'))),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final notifications = ref.watch(notificationsProvider);

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.notificationsTitle,
                  style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                    color: AppColors.green,
                    fontSize: AppTypography.mainTitle,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              TextButton(
                onPressed: () => _markAllRead(context, ref),
                style: TextButton.styleFrom(foregroundColor: AppColors.green),
                child: Text(l10n.notificationsMarkAllRead),
              ),
            ],
          ),
          const SizedBox(height: 16),
          AsyncView(
            value: notifications,
            onRetry: () => ref.invalidate(notificationsProvider),
            builder: (items) {
              if (items.isEmpty) {
                return Padding(
                  padding: EdgeInsets.symmetric(vertical: 48),
                  child: Text(
                    l10n.notificationsNone,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.mutedInk,
                      fontSize: AppTypography.body,
                    ),
                  ),
                );
              }

              return Column(
                children: [
                  for (final notification in items)
                    _NotificationCard(
                      notification: notification,
                      icon: _iconFor(notification.notificationType),
                      onToggleRead: () =>
                          _toggleRead(context, ref, notification),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _NotificationCard extends StatelessWidget {
  const _NotificationCard({
    required this.notification,
    required this.icon,
    required this.onToggleRead,
  });

  final AppNotification notification;
  final IconData icon;
  final VoidCallback onToggleRead;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final unread = !notification.isRead;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: unread ? AppColors.greenWash : AppColors.card,
        border: Border.all(
          color: unread ? AppColors.green : AppColors.line,
          width: unread ? 1.5 : 1,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 22, color: AppColors.green),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  notification.title,
                  style: TextStyle(
                    color: AppColors.ink,
                    fontSize: AppTypography.cardTitle,
                    fontWeight: unread ? FontWeight.w700 : FontWeight.w600,
                  ),
                ),
              ),
              if (unread)
                Container(
                  width: 9,
                  height: 9,
                  decoration: BoxDecoration(
                    color: AppColors.green,
                    shape: BoxShape.circle,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            notification.body,
            style: TextStyle(
              color: AppColors.ink,
              fontSize: AppTypography.body,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Text(
                  '${notification.notificationType} · ${notification.displayDate}',
                  style: TextStyle(
                    color: AppColors.mutedInk,
                    fontSize: AppTypography.metadata,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              TextButton(
                onPressed: onToggleRead,
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.green,
                  padding: EdgeInsets.zero,
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(
                  notification.isRead
                      ? l10n.notificationsMarkUnread
                      : l10n.notificationsMarkRead,
                  style: const TextStyle(
                    fontSize: AppTypography.metadata,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

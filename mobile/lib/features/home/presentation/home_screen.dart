import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/night_mode_provider.dart';
import '../../../core/utils/date_format.dart';
import '../../../core/widgets/async_view.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../announcements/domain/announcement.dart';
import '../../events/domain/campus_event.dart';
import '../../profile/application/device_providers.dart';
import '../application/home_providers.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final dashboard = ref.watch(homeDashboardProvider);
    final nightMode = ref.watch(nightModeProvider).value ?? false;
    final profile = ref.watch(deviceProfileProvider);
    final events = dashboard.value?.upcomingEvents.isNotEmpty == true
        ? dashboard.value!.upcomingEvents
        : dashboard.value?.recentEvents ?? const <CampusEvent>[];
    final name = profile.when(
      data: (value) => value.displayName,
      loading: () => l10n.profileStudent,
      error: (_, _) => l10n.profileStudent,
    );

    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final background = Transform.flip(
      flipX: isRtl,
      child: Image.asset(
        'assets/background.png',
        fit: BoxFit.cover,
        alignment: const Alignment(0, -0.8),
      ),
    );

    return Stack(
      children: [
        Positioned.fill(
          child: nightMode
              ? ColorFiltered(
                  colorFilter: const ColorFilter.matrix(<double>[
                    -1.495,
                    -2.935,
                    -0.570,
                    0,
                    1200,
                    -1.495,
                    -2.935,
                    -0.570,
                    0,
                    1200,
                    -1.495,
                    -2.935,
                    -0.570,
                    0,
                    1200,
                    0,
                    0,
                    0,
                    1,
                    0,
                  ]),
                  child: background,
                )
              : background,
        ),
        SafeArea(
          bottom: false,
          child: AsyncView(
            value: dashboard,
            onRetry: () => ref.invalidate(homeDashboardProvider),
            builder: (data) => SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _HomeHeader(
                    unreadCount: data.unreadNotificationCount,
                    nightMode: nightMode,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    l10n.homeAssalamu,
                    style: TextStyle(
                      color: AppColors.green,
                      fontSize: AppTypography.greeting,
                      height: 1.05,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    l10n.homeDearName(name),
                    style: TextStyle(
                      color: AppColors.ink,
                      fontSize: 28,
                      height: 1.05,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 28),
                  _LearningBanner(data: data),
                  const SizedBox(height: 26),
                  _SectionHeading(
                    title: data.upcomingEvents.isEmpty
                        ? l10n.homeRecentEvents
                        : l10n.homeUpcomingEvents,
                    icon: Icons.event_available_outlined,
                    actionLabel: l10n.homeSeeAll,
                    onAction: () => context.go(AppRoutes.events),
                  ),
                  const SizedBox(height: 12),
                  if (events.isEmpty)
                    _EmptySectionMessage(message: l10n.homeNoEvents)
                  else
                    _UpcomingEventCard(event: events.first),
                  const SizedBox(height: 24),
                  _SectionHeading(
                    title: l10n.homeAnnouncements,
                    icon: Icons.campaign_outlined,
                    actionLabel: l10n.homeSeeAll,
                    onAction: () => context.go(AppRoutes.notifications),
                  ),
                  const SizedBox(height: 12),
                  if (data.latestAnnouncements.isEmpty)
                    _EmptySectionMessage(message: l10n.homeNoAnnouncements)
                  else
                    for (final announcement in data.latestAnnouncements.take(
                      2,
                    )) ...[
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _AnnouncementCard(
                          announcement: announcement,
                          onTap: () => context.go(AppRoutes.notifications),
                        ),
                      ),
                    ],
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _HomeHeader extends StatelessWidget {
  const _HomeHeader({required this.unreadCount, required this.nightMode});

  final int unreadCount;
  final bool nightMode;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final logo = Image.asset(
      'assets/logo.png',
      width: 52,
      height: 52,
      fit: BoxFit.contain,
      semanticLabel: l10n.homeLogoLabel,
    );

    return Row(
      children: [
        Container(
          width: 52,
          height: 52,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: nightMode ? Colors.black : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: nightMode
              ? ColorFiltered(
                  colorFilter: const ColorFilter.matrix(<double>[
                    0,
                    0,
                    0,
                    0,
                    255,
                    0,
                    0,
                    0,
                    0,
                    255,
                    0,
                    0,
                    0,
                    0,
                    255,
                    -0.897,
                    -1.761,
                    -0.342,
                    0,
                    765,
                  ]),
                  child: logo,
                )
              : logo,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.appTitle,
                style: TextStyle(
                  color: AppColors.green,
                  fontSize: 18,
                  height: 1.05,
                  fontWeight: FontWeight.w800,
                ),
              ),
              SizedBox(height: 1),
              Text(
                l10n.homeAssociation,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: AppColors.mutedInk,
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        IconButton(
          tooltip: l10n.homeNotificationsTooltip,
          onPressed: () => context.go(AppRoutes.notifications),
          icon: Badge(
            isLabelVisible: unreadCount > 0,
            label: Text(unreadCount > 9 ? '9+' : '$unreadCount'),
            backgroundColor: AppColors.coral,
            child: Icon(
              Icons.notifications_none_rounded,
              color: AppColors.green,
              size: 28,
            ),
          ),
          style: IconButton.styleFrom(
            backgroundColor: AppColors.greenWash,
            fixedSize: const Size(48, 48),
          ),
        ),
      ],
    );
  }
}

class _LearningBanner extends StatefulWidget {
  const _LearningBanner({required this.data});

  final HomeDashboard data;

  @override
  State<_LearningBanner> createState() => _LearningBannerState();
}

class _LearningBannerState extends State<_LearningBanner> {
  static const _interval = Duration(seconds: 5);

  int _index = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startAutoPlay();
  }

  static const _slideCount = 3;

  void _startAutoPlay() {
    _timer?.cancel();
    _timer = Timer.periodic(_interval, (_) {
      if (!mounted) return;
      setState(() => _index = (_index + 1) % _slideCount);
    });
  }

  void _select(int index) {
    setState(() => _index = index);
    _startAutoPlay();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  List<_BannerSlide> _buildSlides(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final kitab = widget.data.currentKitab;
    final description = kitab?.description?.trim();
    final event = widget.data.upcomingEvents.isNotEmpty
        ? widget.data.upcomingEvents.first
        : null;

    return [
      _BannerSlide(
        title: kitab?.title ?? l10n.homeKnowledgeTitle,
        subtitle: description != null && description.isNotEmpty
            ? description
            : l10n.homeKnowledgeSubtitle,
        actionLabel: kitab == null
            ? l10n.homeExploreQirat
            : l10n.homeContinueLearning,
        icon: Icons.menu_book_rounded,
        onAction: () => context.go(
          kitab == null ? AppRoutes.qirat : AppRoutes.readerFor(kitab.id),
        ),
      ),
      _BannerSlide(
        title: l10n.homeWeeklySchedule,
        subtitle: l10n.homeWeeklyScheduleSubtitle,
        actionLabel: l10n.homeViewSchedule,
        icon: Icons.calendar_month_rounded,
        onAction: () => context.go(AppRoutes.schedule),
      ),
      _BannerSlide(
        title: event?.title ?? l10n.homeUpcomingCampusEvents,
        subtitle: event != null
            ? '${event.date} · ${event.location}'
            : l10n.homeStayConnected,
        actionLabel: l10n.homeViewEvents,
        icon: Icons.event_available_rounded,
        onAction: () => context.go(AppRoutes.events),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final slides = _buildSlides(context);
    final index = _index % slides.length;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 20, 16, 14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF155D39), Color(0xFF1F8050)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: AppColors.green.withValues(alpha: 0.16),
            blurRadius: 16,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 160,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 450),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              transitionBuilder: (child, animation) {
                final offset = Tween<Offset>(
                  begin: const Offset(0.08, 0),
                  end: Offset.zero,
                ).animate(animation);
                return FadeTransition(
                  opacity: animation,
                  child: SlideTransition(position: offset, child: child),
                );
              },
              child: _BannerSlideView(
                key: ValueKey(index),
                slide: slides[index],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var dot = 0; dot < slides.length; dot++)
                GestureDetector(
                  onTap: () => _select(dot),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    width: dot == index ? 18 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: dot == index
                          ? Colors.white
                          : Colors.white.withValues(alpha: 0.35),
                      borderRadius: BorderRadius.circular(4),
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

class _BannerSlide {
  const _BannerSlide({
    required this.title,
    required this.subtitle,
    required this.actionLabel,
    required this.icon,
    required this.onAction,
  });

  final String title;
  final String subtitle;
  final String actionLabel;
  final IconData icon;
  final VoidCallback onAction;
}

class _BannerSlideView extends StatelessWidget {
  const _BannerSlideView({required this.slide, super.key});

  final _BannerSlide slide;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          flex: 7,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                slide.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 21,
                  height: 1.15,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 9),
              Text(
                slide.subtitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Color(0xFFE2F1E8),
                  fontSize: AppTypography.supporting,
                  height: 1.35,
                ),
              ),
              const SizedBox(height: 14),
              FilledButton(
                onPressed: slide.onAction,
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: const Color(0xFF14401D),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  textStyle: const TextStyle(
                    fontSize: AppTypography.supporting,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                child: Text(slide.actionLabel),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          flex: 3,
          child: Icon(slide.icon, color: const Color(0xFFFFD978), size: 68),
        ),
      ],
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({
    required this.title,
    required this.icon,
    required this.actionLabel,
    required this.onAction,
  });

  final String title;
  final IconData icon;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: AppColors.green, size: 24),
        const SizedBox(width: 9),
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              color: AppColors.ink,
              fontSize: AppTypography.sectionHeading,
              height: 1.15,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        TextButton(
          onPressed: onAction,
          style: TextButton.styleFrom(
            foregroundColor: AppColors.green,
            padding: EdgeInsets.zero,
            minimumSize: Size.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                actionLabel,
                style: const TextStyle(
                  fontSize: AppTypography.supporting,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 4),
              const Icon(Icons.arrow_forward_rounded, size: 17),
            ],
          ),
        ),
      ],
    );
  }
}

class _UpcomingEventCard extends StatelessWidget {
  const _UpcomingEventCard({required this.event});

  final CampusEvent event;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.greenWash,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: () => context.push(AppRoutes.eventDetails(event.id)),
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              SizedBox(
                width: 58,
                child: Column(
                  children: [
                    Text(
                      formatWeekdayShort(event.startsAt),
                      style: TextStyle(
                        color: AppColors.green,
                        fontSize: AppTypography.supporting,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      '${event.startsAt.day}',
                      style: TextStyle(
                        color: AppColors.green,
                        fontSize: 28,
                        height: 1.1,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      formatMonthShort(event.startsAt.month),
                      style: TextStyle(
                        color: AppColors.mutedInk,
                        fontSize: AppTypography.metadata,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 1,
                height: 64,
                margin: const EdgeInsets.symmetric(horizontal: 14),
                color: AppColors.line,
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      event.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: AppColors.ink,
                        fontSize: AppTypography.cardTitle,
                        height: 1.2,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 9),
                    _EventDetailLine(
                      icon: Icons.access_time_rounded,
                      text: event.time,
                    ),
                    const SizedBox(height: 4),
                    _EventDetailLine(
                      icon: Icons.location_on_outlined,
                      text: event.location,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EventDetailLine extends StatelessWidget {
  const _EventDetailLine({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppColors.green),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text.isEmpty ? AppLocalizations.of(context).homeDetailsTba : text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: AppColors.ink,
              fontSize: AppTypography.supporting,
            ),
          ),
        ),
      ],
    );
  }
}

class _AnnouncementCard extends StatelessWidget {
  const _AnnouncementCard({required this.announcement, required this.onTap});

  final Announcement announcement;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.greenWash,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.green,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.campaign_rounded,
                  color: AppColors.canvas,
                  size: 25,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      announcement.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: AppColors.ink,
                        fontSize: AppTypography.cardTitle,
                        height: 1.2,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (announcement.body.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        announcement.body,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: AppColors.mutedInk,
                          fontSize: AppTypography.body,
                          height: 1.3,
                        ),
                      ),
                    ],
                    const SizedBox(height: 6),
                    Text(
                      announcement.displayDate,
                      style: TextStyle(
                        color: AppColors.green,
                        fontSize: AppTypography.metadata,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptySectionMessage extends StatelessWidget {
  const _EmptySectionMessage({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        message,
        style: TextStyle(
          color: AppColors.mutedInk,
          fontSize: AppTypography.body,
        ),
      ),
    );
  }
}

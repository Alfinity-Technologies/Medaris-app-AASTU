import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/network/api_session.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/locale_provider.dart';
import '../../../core/theme/night_mode_provider.dart';
import '../../../core/widgets/async_view.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../application/device_providers.dart';
import '../data/device_repository.dart';
import '../domain/device_profile.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(deviceProfileProvider);

    return SafeArea(
      bottom: false,
      child: AsyncView(
        value: profile,
        onRetry: () => ref.invalidate(deviceProfileProvider),
        builder: (data) => _ProfileForm(
          profile: data,
          onSaved: () => ref.invalidate(deviceProfileProvider),
        ),
      ),
    );
  }
}

class _ProfileForm extends ConsumerStatefulWidget {
  const _ProfileForm({required this.profile, required this.onSaved});

  final DeviceProfile profile;
  final VoidCallback onSaved;

  @override
  ConsumerState<_ProfileForm> createState() => _ProfileFormState();
}

class _ProfileFormState extends ConsumerState<_ProfileForm> {
  static const _sectionName = 'name';
  static const _sectionLanguage = 'language';
  static const _sectionNotifications = 'notifications';
  static const _sectionSettings = 'settings';
  static const _languages = ['English', 'Amharic', 'Arabic'];

  late final TextEditingController _nameController;
  late String _savedName;
  late String _selectedLanguage;
  late String _savedLanguage;
  late bool _qiratNotifications;
  late bool _eventNotifications;
  late bool _savedQiratNotifications;
  late bool _savedEventNotifications;
  String? _expandedSection;
  bool _attemptedSave = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _savedName = widget.profile.profileName ?? '';
    _nameController = TextEditingController(text: _savedName);
    _savedLanguage = _languageLabel(widget.profile.languageCode);
    _selectedLanguage = _savedLanguage;
    _savedQiratNotifications = widget.profile.kitabs;
    _qiratNotifications = _savedQiratNotifications;
    _savedEventNotifications = widget.profile.events;
    _eventNotifications = _savedEventNotifications;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  static String _languageLabel(String code) => switch (code) {
    'am' => 'Amharic',
    'ar' => 'Arabic',
    _ => 'English',
  };

  static String _languageDisplayName(String language, AppLocalizations l10n) =>
      switch (language) {
        'Amharic' => l10n.profileAmharic,
        'Arabic' => l10n.profileArabic,
        _ => l10n.profileEnglish,
      };

  String get _languageCode => switch (_selectedLanguage) {
    'Amharic' => 'am',
    'Arabic' => 'ar',
    _ => 'en',
  };

  String _localeCodeFor(String language) => switch (language) {
    'Amharic' => 'am',
    'Arabic' => 'ar',
    _ => 'en',
  };

  void _selectLanguage(String language) {
    setState(() => _selectedLanguage = language);
    ref.read(localeProvider.notifier).setLanguage(_localeCodeFor(language));
  }

  bool get _isDirty =>
      _nameController.text != _savedName ||
      _selectedLanguage != _savedLanguage ||
      _qiratNotifications != _savedQiratNotifications ||
      _eventNotifications != _savedEventNotifications;

  String? _nameError(AppLocalizations l10n) {
    final length = _nameController.text.trim().length;
    if (length < 2 || length > 50) {
      return l10n.profileNameError;
    }
    return null;
  }

  void _toggleSection(String section) {
    setState(() {
      _expandedSection = _expandedSection == section ? null : section;
    });
  }

  Future<void> _saveChanges() async {
    final l10n = AppLocalizations.of(context);
    if (_nameError(l10n) != null) {
      setState(() => _attemptedSave = true);
      return;
    }

    setState(() => _saving = true);
    try {
      final session = await ref.read(apiSessionProvider.future);
      final store = ref.read(installationStoreProvider);
      final updated = await DeviceRepository(session, store).updateProfile(
        profileName: _nameController.text.trim(),
        languageCode: _languageCode,
        kitabs: _qiratNotifications,
        events: _eventNotifications,
      );
      if (!mounted) return;
      setState(() {
        _savedName = updated.profileName ?? '';
        _nameController.text = _savedName;
        _savedLanguage = _selectedLanguage;
        _savedQiratNotifications = _qiratNotifications;
        _savedEventNotifications = _eventNotifications;
        _attemptedSave = false;
        _saving = false;
      });
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.profileSaved)));
      widget.onSaved();
    } catch (error) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.profileSaveFailed('$error'))));
    }
  }

  Future<void> _setNightMode(bool enabled) async {
    final l10n = AppLocalizations.of(context);
    try {
      await ref.read(nightModeProvider.notifier).setEnabled(enabled);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.profileAppearanceFailed('$error'))),
      );
    }
  }

  void _cancelChanges() {
    setState(() {
      _nameController.text = _savedName;
      _selectedLanguage = _savedLanguage;
      _qiratNotifications = _savedQiratNotifications;
      _eventNotifications = _savedEventNotifications;
      _attemptedSave = false;
    });
    ref
        .read(localeProvider.notifier)
        .setLanguage(_localeCodeFor(_savedLanguage));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final nameError = _nameError(l10n);
    final showValidation = _attemptedSave && nameError != null;
    final nightMode = ref.watch(nightModeProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.profileTitle,
            style: TextStyle(
              color: AppColors.green,
              fontSize: AppTypography.mainTitle,
              height: 1.1,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 20),
          _ProfileHeaderCard(
            profile: widget.profile,
            onEdit: () => _toggleSection(_sectionName),
          ),
          const SizedBox(height: 18),
          _SettingsTile(
            icon: Icons.person_outline_rounded,
            title: l10n.profileDisplayName,
            subtitle: l10n.profileDisplayNameSubtitle,
            expanded: _expandedSection == _sectionName,
            onTap: () => _toggleSection(_sectionName),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (showValidation) ...[
                  _ValidationBanner(message: nameError),
                  const SizedBox(height: 12),
                ],
                TextField(
                  controller: _nameController,
                  style: const TextStyle(
                    fontSize: AppTypography.body,
                    fontWeight: FontWeight.w400,
                  ),
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: l10n.profileEnterName,
                    hintStyle: const TextStyle(
                      fontSize: AppTypography.body,
                      fontWeight: FontWeight.w400,
                    ),
                    errorStyle: const TextStyle(
                      fontSize: AppTypography.metadata,
                      fontWeight: FontWeight.w500,
                    ),
                    errorText: showValidation ? nameError : null,
                    suffixIcon: showValidation
                        ? Icon(Icons.error_outline, color: AppColors.error)
                        : null,
                  ),
                ),
              ],
            ),
          ),
          _SettingsTile(
            icon: Icons.public_rounded,
            title: l10n.profileLanguage,
            subtitle: l10n.profileLanguageSubtitle,
            expanded: _expandedSection == _sectionLanguage,
            onTap: () => _toggleSection(_sectionLanguage),
            child: Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final language in _languages)
                  _LanguageButton(
                    label: _languageDisplayName(language, l10n),
                    selected: _selectedLanguage == language,
                    onTap: () => _selectLanguage(language),
                  ),
              ],
            ),
          ),
          _SettingsTile(
            icon: Icons.notifications_none_rounded,
            title: l10n.profileNotifications,
            subtitle: l10n.profileNotificationsSubtitle,
            expanded: _expandedSection == _sectionNotifications,
            onTap: () => _toggleSection(_sectionNotifications),
            child: Column(
              children: [
                _NotificationRow(
                  label: l10n.profileQiratUpdates,
                  value: _qiratNotifications,
                  onChanged: (value) =>
                      setState(() => _qiratNotifications = value),
                ),
                const SizedBox(height: 8),
                _NotificationRow(
                  label: l10n.profileCampusReminders,
                  value: _eventNotifications,
                  onChanged: (value) =>
                      setState(() => _eventNotifications = value),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          _SettingsTile(
            icon: Icons.settings_rounded,
            title: l10n.profileSettings,
            subtitle: l10n.profileSettingsSubtitle,
            expanded: _expandedSection == _sectionSettings,
            onTap: () => _toggleSection(_sectionSettings),
            child: _NightModeRow(
              enabled: nightMode.value ?? false,
              isLoading: nightMode.isLoading,
              onChanged: _setNightMode,
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            height: 58,
            child: ElevatedButton(
              key: const Key('save-profile-button'),
              onPressed: _isDirty && !_saving ? _saveChanges : null,
              style: ElevatedButton.styleFrom(
                disabledBackgroundColor: AppColors.line,
                disabledForegroundColor: AppColors.mutedInk,
                backgroundColor: AppColors.green,
                foregroundColor: AppColors.canvas,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: _saving
                  ? SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.canvas,
                      ),
                    )
                  : Text(
                      l10n.profileSaveChanges,
                      style: TextStyle(
                        fontSize: AppTypography.button,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
            ),
          ),
          if (showValidation) ...[
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              height: 58,
              child: OutlinedButton(
                onPressed: _cancelChanges,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.green,
                  side: BorderSide(color: AppColors.green, width: 2),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  l10n.profileCancelEdits,
                  style: TextStyle(
                    fontSize: AppTypography.button,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ProfileHeaderCard extends StatelessWidget {
  const _ProfileHeaderCard({required this.profile, required this.onEdit});

  final DeviceProfile profile;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final displayName = profile.profileName?.trim().isNotEmpty == true
        ? profile.profileName!.trim()
        : l10n.profileStudent;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.greenWash, AppColors.card],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.line),
      ),
      child: Stack(
        children: [
          Positioned(
            left: isRtl ? -4 : null,
            right: isRtl ? null : -4,
            bottom: -4,
            child: SizedBox(
              width: 132,
              height: 72,
              child: CustomPaint(
                painter: _MosqueSkylinePainter(
                  color: Theme.of(context).brightness == Brightness.dark
                      ? AppColors.green.withValues(alpha: 0.14)
                      : const Color(0xFF14401D).withValues(alpha: 0.8),
                ),
              ),
            ),
          ),
          Row(
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  CircleAvatar(
                    radius: 34,
                    backgroundColor: AppColors.green.withValues(alpha: 0.18),
                    child: Icon(
                      Icons.person_rounded,
                      size: 42,
                      color: AppColors.green,
                    ),
                  ),
                  Positioned(
                    right: -2,
                    bottom: -2,
                    child: GestureDetector(
                      onTap: onEdit,
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: AppColors.green,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.edit_rounded,
                          size: 14,
                          color: AppColors.canvas,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      displayName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: AppColors.ink,
                        fontSize: AppTypography.greeting,
                        height: 1.1,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      l10n.profileDeviceLabel(profile.platform),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: AppColors.mutedInk,
                        fontSize: AppTypography.metadata,
                        height: 1.35,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  const _SettingsTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.expanded,
    required this.onTap,
    required this.child,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool expanded;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: AppColors.greenWash,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(icon, color: AppColors.green, size: 26),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: TextStyle(
                            color: AppColors.ink,
                            fontSize: AppTypography.cardTitle,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          subtitle,
                          style: TextStyle(
                            color: AppColors.mutedInk,
                            fontSize: AppTypography.supporting,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                  ),
                  AnimatedRotation(
                    turns: expanded ? 0.25 : 0,
                    duration: const Duration(milliseconds: 200),
                    child: Icon(
                      Icons.chevron_right_rounded,
                      color: AppColors.green,
                      size: 28,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (expanded)
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 16),
              child: Column(
                children: [
                  Divider(color: AppColors.line, height: 1),
                  const SizedBox(height: 14),
                  child,
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _ValidationBanner extends StatelessWidget {
  const _ValidationBanner({required this.message});

  final String? message;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: AppColors.error, width: 2),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.error_outline, color: AppColors.error, size: 24),
              const SizedBox(width: 8),
              Text(
                l10n.profileChangesNotSaved,
                style: TextStyle(
                  color: AppColors.error,
                  fontSize: AppTypography.body,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            message ?? l10n.profileValidationBody,
            style: TextStyle(
              color: AppColors.ink,
              fontSize: AppTypography.supporting,
              height: 1.4,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }
}

class _NightModeRow extends StatelessWidget {
  const _NightModeRow({
    required this.enabled,
    required this.isLoading,
    required this.onChanged,
  });

  final bool enabled;
  final bool isLoading;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(
      children: [
        Icon(Icons.dark_mode_outlined, color: AppColors.green, size: 22),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.profileNightMode,
                style: TextStyle(
                  color: AppColors.ink,
                  fontSize: AppTypography.body,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                l10n.profileNightModeSubtitle,
                style: TextStyle(
                  color: AppColors.mutedInk,
                  fontSize: AppTypography.metadata,
                ),
              ),
            ],
          ),
        ),
        Switch.adaptive(
          key: const Key('night-mode-switch'),
          value: enabled,
          onChanged: isLoading ? null : onChanged,
        ),
      ],
    );
  }
}

class _LanguageButton extends StatelessWidget {
  const _LanguageButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        foregroundColor: selected ? AppColors.green : AppColors.mutedInk,
        backgroundColor: selected ? AppColors.greenWash : AppColors.surface,
        side: BorderSide(
          color: selected ? AppColors.green : AppColors.line,
          width: selected ? 2 : 1,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            selected
                ? Icons.radio_button_checked
                : Icons.radio_button_unchecked,
            size: 18,
          ),
          const SizedBox(width: 8),
          Text(
            label,
            style: const TextStyle(
              fontSize: AppTypography.body,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _NotificationRow extends StatelessWidget {
  const _NotificationRow({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              color: AppColors.ink,
              fontSize: AppTypography.body,
              height: 1.3,
              fontWeight: FontWeight.w400,
            ),
          ),
        ),
        Switch(
          value: value,
          onChanged: onChanged,
          activeThumbColor: AppColors.canvas,
          activeTrackColor: AppColors.green,
        ),
      ],
    );
  }
}

class _MosqueSkylinePainter extends CustomPainter {
  const _MosqueSkylinePainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final w = size.width;
    final h = size.height;
    final path = Path();

    path.addRect(Rect.fromLTRB(0, h * 0.78, w, h));

    void onionDome(double cx, double top, double r) {
      final cy = top + r;
      path.addOval(Rect.fromCircle(center: Offset(cx, cy), radius: r));
      final tip = Path()
        ..moveTo(cx - r * 0.55, cy - r * 0.72)
        ..quadraticBezierTo(cx - r * 0.2, cy - r * 1.25, cx, cy - r * 1.55)
        ..quadraticBezierTo(
          cx + r * 0.2,
          cy - r * 1.25,
          cx + r * 0.55,
          cy - r * 0.72,
        )
        ..close();
      path.addPath(tip, Offset.zero);
    }

    onionDome(w * 0.52, h * 0.30, h * 0.32);
    onionDome(w * 0.26, h * 0.48, h * 0.22);
    onionDome(w * 0.08, h * 0.62, h * 0.13);

    final mx = w * 0.82;
    path.addRect(Rect.fromLTRB(mx - 5, h * 0.16, mx + 5, h));
    path.addRect(Rect.fromLTRB(mx - 8, h * 0.30, mx + 8, h * 0.35));
    final cap = Path()
      ..moveTo(mx - 5, h * 0.16)
      ..quadraticBezierTo(mx - 1, h * 0.06, mx, h * 0.02)
      ..quadraticBezierTo(mx + 1, h * 0.06, mx + 5, h * 0.16)
      ..close();
    path.addPath(cap, Offset.zero);

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_MosqueSkylinePainter oldDelegate) =>
      oldDelegate.color != color;
}

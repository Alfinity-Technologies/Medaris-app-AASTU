import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/network/api_session.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/async_view.dart';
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
  late final TextEditingController _nameController;
  late String _savedName;
  late String _selectedLanguage;
  late String _savedLanguage;
  late bool _qiratNotifications;
  late bool _eventNotifications;
  late bool _savedQiratNotifications;
  late bool _savedEventNotifications;
  bool _attemptedSave = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _savedName = widget.profile.profileName ?? '';
    _nameController = TextEditingController(text: _savedName);
    _savedLanguage = widget.profile.languageCode == 'am' ? 'Amharic' : 'English';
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

  bool get _isDirty =>
      _nameController.text != _savedName ||
      _selectedLanguage != _savedLanguage ||
      _qiratNotifications != _savedQiratNotifications ||
      _eventNotifications != _savedEventNotifications;

  String? get _nameError {
    final length = _nameController.text.trim().length;
    if (length < 2 || length > 50) {
      return 'Enter a display name (2–50 characters).';
    }
    return null;
  }

  Future<void> _saveChanges() async {
    if (_nameError != null) {
      setState(() => _attemptedSave = true);
      return;
    }

    setState(() => _saving = true);
    try {
      final session = await ref.read(apiSessionProvider.future);
      final store = ref.read(installationStoreProvider);
      final updated = await DeviceRepository(session, store).updateProfile(
        profileName: _nameController.text.trim(),
        languageCode: _selectedLanguage == 'Amharic' ? 'am' : 'en',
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
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile saved.')),
      );
      widget.onSaved();
    } catch (error) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not save profile: $error')),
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
  }

  @override
  Widget build(BuildContext context) {
    final nameError = _nameError;
    final showValidation = _attemptedSave && nameError != null;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(8, 18, 8, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Profile and Settings',
            style: TextStyle(
              color: AppColors.green,
              fontSize: AppTypography.mainTitle,
              height: 1.1,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 26),
          Text(
            widget.profile.displayName,
            style: const TextStyle(
              color: AppColors.ink,
              fontSize: AppTypography.greeting,
              height: 1.1,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${widget.profile.platform} device · Qirat Program',
            style: const TextStyle(
              color: AppColors.mutedInk,
              fontSize: AppTypography.supporting,
              height: 1.35,
              fontWeight: FontWeight.w400,
            ),
          ),
          const SizedBox(height: 22),
          const Text(
            'Display name (required)',
            style: TextStyle(
              color: AppColors.ink,
              fontSize: AppTypography.sectionHeading,
              height: 1.2,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          if (showValidation)
            Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF5F5),
                border: Border.all(color: const Color(0xFFF2A7A7), width: 2),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.error_outline,
                        color: Color(0xFFE33C55),
                        size: 28,
                      ),
                      SizedBox(width: 10),
                      Text(
                        'Changes not saved',
                        style: TextStyle(
                          color: Color(0xFFD72E45),
                          fontSize: AppTypography.sectionHeading,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 10),
                  Text(
                    'Please correct the display name below. Your previously saved profile is unchanged.',
                    style: TextStyle(
                      color: AppColors.ink,
                      fontSize: AppTypography.body,
                      height: 1.45,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),
          TextField(
            controller: _nameController,
            style: const TextStyle(
              fontSize: AppTypography.body,
              fontWeight: FontWeight.w400,
            ),
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: 'Enter your name',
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
                  ? const Icon(Icons.error_outline, color: Color(0xFFE33C55))
                  : null,
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Language preference',
            style: TextStyle(
              color: AppColors.ink,
              fontSize: AppTypography.sectionHeading,
              height: 1.2,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _LanguageButton(
                  label: 'English',
                  selected: _selectedLanguage == 'English',
                  onTap: () => setState(() => _selectedLanguage = 'English'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _LanguageButton(
                  label: 'Amharic',
                  selected: _selectedLanguage == 'Amharic',
                  onTap: () => setState(() => _selectedLanguage = 'Amharic'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          const Text(
            'Notification preferences',
            style: TextStyle(
              color: AppColors.ink,
              fontSize: AppTypography.sectionHeading,
              height: 1.15,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          _NotificationRow(
            label: 'Qirat updates & new materials',
            value: _qiratNotifications,
            onChanged: (value) => setState(() => _qiratNotifications = value),
          ),
          const SizedBox(height: 12),
          _NotificationRow(
            label: 'Campus event reminders',
            value: _eventNotifications,
            onChanged: (value) => setState(() => _eventNotifications = value),
          ),
          const SizedBox(height: 28),
          SizedBox(
            width: double.infinity,
            height: 58,
            child: ElevatedButton(
              onPressed: _isDirty && !_saving ? _saveChanges : null,
              style: ElevatedButton.styleFrom(
                disabledBackgroundColor: const Color(0xFFDDE2E5),
                disabledForegroundColor: const Color(0xFF8A9197),
                backgroundColor: AppColors.green,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: _saving
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text(
                      'Save changes',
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
                  side: const BorderSide(color: AppColors.green, width: 2),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Cancel edits → Profile and Settings',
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
    return SizedBox(
      height: 58,
      child: OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          foregroundColor: selected ? AppColors.green : AppColors.mutedInk,
          backgroundColor: selected ? const Color(0xFFF7FBF9) : Colors.white,
          side: BorderSide(
            color: selected ? AppColors.green : AppColors.line,
            width: selected ? 2 : 1,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              selected
                  ? Icons.radio_button_checked
                  : Icons.radio_button_unchecked,
              size: 20,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: const TextStyle(
                fontSize: AppTypography.body,
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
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
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.line)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                color: AppColors.ink,
                fontSize: AppTypography.body,
                height: 1.3,
                fontWeight: FontWeight.w400,
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Switch(
                value: value,
                onChanged: onChanged,
                activeThumbColor: Colors.white,
                activeTrackColor: AppColors.green,
              ),
              Text(
                '${value ? 'On' : 'Off'} · Change',
                style: const TextStyle(
                  color: AppColors.green,
                  fontSize: AppTypography.metadata,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

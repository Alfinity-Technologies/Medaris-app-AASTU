import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:just_audio/just_audio.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/date_format.dart';
import '../../../core/utils/link_launcher.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../kitabs/application/kitab_providers.dart';
import '../../kitabs/domain/kitab.dart';

const _noAudioTrackError = '__no_audio_track__';

class AudioPlayerScreen extends ConsumerStatefulWidget {
  const AudioPlayerScreen({super.key, this.kitabId, this.fileId});

  final String? kitabId;
  final String? fileId;

  @override
  ConsumerState<AudioPlayerScreen> createState() => _AudioPlayerScreenState();
}

class _AudioPlayerScreenState extends ConsumerState<AudioPlayerScreen> {
  final AudioPlayer _player = AudioPlayer();
  MaterialFile? _file;
  String? _kitabTitle;
  String? _audioUrl;
  String? _error;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      Kitab? kitab;
      if (widget.kitabId != null) {
        kitab = await ref.read(kitabByIdProvider(widget.kitabId!).future);
      }

      final audioFiles = kitab?.audioFiles ?? const <MaterialFile>[];
      MaterialFile? file;
      for (final candidate in audioFiles) {
        if (candidate.id == widget.fileId) {
          file = candidate;
          break;
        }
      }
      file ??= widget.fileId == null && audioFiles.isNotEmpty
          ? audioFiles.first
          : null;

      final fileId = widget.fileId ?? file?.id;
      if (fileId == null) {
        throw _noAudioTrackError;
      }

      final url = await ref.read(materialFileUrlProvider(fileId).future);
      await _player.setUrl(url);

      if (!mounted) return;
      setState(() {
        _file = file;
        _kitabTitle = kitab?.title;
        _audioUrl = url;
        _loading = false;
      });
      await _player.play();
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.toString();
        _loading = false;
      });
    }
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  Future<void> _openDownload() async {
    final url = _audioUrl;
    if (url == null) return;
    try {
      await openExternalUrl(url);
    } catch (error) {
      if (!mounted) return;
      final l10n = AppLocalizations.of(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.audioDownloadFailed('$error'))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final primary = Theme.of(context).colorScheme.primary;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            InkWell(
              onTap: () => context.go(AppRoutes.qirat),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.chevron_left, size: 24, color: AppColors.green),
                  Text(
                    l10n.audioKitabDetails,
                    style: TextStyle(
                      color: AppColors.green,
                      fontSize: AppTypography.supporting,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Text(
              l10n.audioPlayerTitle,
              style:
                  Theme.of(context).textTheme.displayLarge?.copyWith(
                    fontSize: AppTypography.mainTitle,
                    fontWeight: FontWeight.w800,
                    color: AppColors.green,
                  ) ??
                  TextStyle(
                    fontSize: AppTypography.mainTitle,
                    fontWeight: FontWeight.w800,
                    color: AppColors.green,
                  ),
            ),
            const SizedBox(height: 18),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 40),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                children: [
                  Icon(
                    Icons.headset_outlined,
                    size: 48,
                    color: AppColors.mutedInk,
                  ),
                  const SizedBox(height: 18),
                  Text(
                    _loading
                        ? l10n.audioLoading
                        : _error != null
                        ? l10n.audioUnavailable
                        : l10n.audioStreaming,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.ink,
                      fontSize: AppTypography.supporting,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),
            if (_loading)
              const Center(child: CircularProgressIndicator())
            else if (_error != null)
              _ErrorPanel(
                message: _error == _noAudioTrackError
                    ? l10n.audioNoTrack
                    : _error!,
                primary: primary,
              )
            else
              _PlayerControls(
                player: _player,
                primary: primary,
                title: _file?.fileName ?? l10n.audioLesson,
                subtitle: _kitabTitle == null
                    ? l10n.audioProgram
                    : l10n.audioProgramWithKitab(_kitabTitle!),
                onDownload: _openDownload,
                downloadLabel: _file == null
                    ? l10n.audioDownloadAudio
                    : l10n.audioDownloadAudioWithSize(
                        formatFileSize(_file!.fileSizeBytes),
                      ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ErrorPanel extends StatelessWidget {
  const _ErrorPanel({required this.message, required this.primary});

  final String message;
  final Color primary;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: AppColors.error),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Text(
        message,
        style: TextStyle(
          color: AppColors.error,
          fontSize: AppTypography.body,
          height: 1.4,
        ),
      ),
    );
  }
}

class _PlayerControls extends StatelessWidget {
  const _PlayerControls({
    required this.player,
    required this.primary,
    required this.title,
    required this.subtitle,
    required this.onDownload,
    required this.downloadLabel,
  });

  final AudioPlayer player;
  final Color primary;
  final String title;
  final String subtitle;
  final VoidCallback onDownload;
  final String downloadLabel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style:
              Theme.of(context).textTheme.displayLarge?.copyWith(
                fontSize: AppTypography.lessonTitle,
                fontWeight: FontWeight.w600,
                color: AppColors.ink,
              ) ??
              TextStyle(
                fontSize: AppTypography.lessonTitle,
                fontWeight: FontWeight.w600,
                color: AppColors.ink,
              ),
        ),
        const SizedBox(height: 14),
        Text(
          subtitle,
          style: TextStyle(
            color: AppColors.ink,
            fontSize: AppTypography.supporting,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 14),
        StreamBuilder<PlayerState>(
          stream: player.playerStateStream,
          builder: (context, snapshot) {
            final state = snapshot.data;
            final playing = state?.playing ?? false;
            final processing = state?.processingState;
            return Text(
              processing == ProcessingState.completed
                  ? l10n.audioFinished
                  : playing
                  ? l10n.audioNowPlaying
                  : l10n.audioPaused,
              style: TextStyle(
                color: AppColors.ink,
                fontSize: AppTypography.supporting,
                fontWeight: FontWeight.w500,
              ),
            );
          },
        ),
        const SizedBox(height: 26),
        StreamBuilder<Duration>(
          stream: player.positionStream,
          builder: (context, positionSnapshot) {
            return StreamBuilder<Duration?>(
              stream: player.durationStream,
              builder: (context, durationSnapshot) {
                final position = positionSnapshot.data ?? Duration.zero;
                final duration = durationSnapshot.data ?? Duration.zero;
                final max = duration.inMilliseconds.toDouble();
                final value = position.inMilliseconds
                    .clamp(0, duration.inMilliseconds)
                    .toDouble();
                return Column(
                  children: [
                    SliderTheme(
                      data: SliderTheme.of(context).copyWith(
                        activeTrackColor: primary,
                        inactiveTrackColor: AppColors.line,
                        thumbColor: primary,
                        overlayColor: primary.withValues(alpha: 0.12),
                        thumbShape: const RoundSliderThumbShape(
                          enabledThumbRadius: 10,
                        ),
                        trackHeight: 5,
                      ),
                      child: Slider(
                        value: max == 0 ? 0 : value,
                        max: max == 0 ? 1 : max,
                        onChanged: max == 0
                            ? null
                            : (newValue) => player.seek(
                                Duration(milliseconds: newValue.round()),
                              ),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          l10n.audioElapsed(formatClockDuration(position)),
                          style: TextStyle(
                            fontSize: AppTypography.metadata,
                            color: AppColors.ink,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Text(
                          l10n.audioTotal(formatClockDuration(duration)),
                          style: TextStyle(
                            fontSize: AppTypography.metadata,
                            color: AppColors.ink,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ],
                );
              },
            );
          },
        ),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _MiniControl(
              label: l10n.audioBack30,
              icon: Icons.replay_30_rounded,
              onTap: () {
                final target = player.position - const Duration(seconds: 30);
                player.seek(target < Duration.zero ? Duration.zero : target);
              },
            ),
            StreamBuilder<PlayerState>(
              stream: player.playerStateStream,
              builder: (context, snapshot) {
                final playing = snapshot.data?.playing ?? false;
                return InkWell(
                  onTap: playing ? player.pause : player.play,
                  borderRadius: BorderRadius.circular(18),
                  child: Container(
                    width: 112,
                    height: 64,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: primary,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Text(
                      playing ? 'Pause' : 'Play',
                      style: TextStyle(
                        color: AppColors.canvas,
                        fontSize: AppTypography.button,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                );
              },
            ),
            _MiniControl(
              label: l10n.audioForward30,
              icon: Icons.forward_30_rounded,
              onTap: () {
                final target = player.position + const Duration(seconds: 30);
                final duration = player.duration;
                player.seek(
                  duration != null && target > duration ? duration : target,
                );
              },
            ),
          ],
        ),
        const SizedBox(height: 34),
        InkWell(
          onTap: onDownload,
          borderRadius: BorderRadius.circular(18),
          child: Container(
            width: double.infinity,
            height: 56,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: primary,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Text(
              downloadLabel,
              style: TextStyle(
                color: AppColors.canvas,
                fontSize: AppTypography.button,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _MiniControl extends StatelessWidget {
  const _MiniControl({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 120,
        child: Column(
          children: [
            Icon(icon, size: 28, color: AppColors.green),
            const SizedBox(height: 8),
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.green,
                fontSize: AppTypography.metadata,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String formatClockDuration(Duration value) {
  final minutes = value.inMinutes;
  final seconds = value.inSeconds % 60;
  return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
}

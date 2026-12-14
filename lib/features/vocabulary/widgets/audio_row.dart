import 'package:material_ui/material_ui.dart';
import 'package:vocabulaire/core/theme/app_spacing.dart';
import 'package:vocabulaire/core/theme/app_typography.dart';
import 'package:vocabulaire/core/theme/theme_context_ext.dart';
import 'package:vocabulaire/core/widgets/app_progress_indicator.dart';
import 'package:vocabulaire/core/widgets/text_link_button.dart';
import 'package:vocabulaire/features/vocabulary/controllers/audio_clip_controller.dart';
import 'package:vocabulaire/l10n/app_localizations.dart';

/// Play, record, generate and delete controls of a vocabulary recording.
class AudioRow extends StatelessWidget {
  final AudioClipController audio;
  final bool showGenerate;
  final bool canGenerateText;
  final VoidCallback onRecord;
  final VoidCallback onGenerate;

  const AudioRow({
    super.key,
    required this.audio,
    required this.showGenerate,
    required this.canGenerateText,
    required this.onRecord,
    required this.onGenerate,
  });

  /// Formats the given duration as mm:ss.
  static String _format(Duration d) {
    final minutes = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = AppLocalizations.of(context)!;
    final canGenerate =
        canGenerateText && !audio.isRecording && !audio.isGenerating;
    final canPlay = audio.hasRecording && !audio.isGenerating;
    final canDelete = audio.hasRecording && !audio.isGenerating;

    return Material(
      type: MaterialType.transparency,
      child: Row(
        children: [
          GestureDetector(
            onTap: canPlay ? audio.togglePlayback : null,
            behavior: HitTestBehavior.opaque,
            child: SizedBox(
              width: 32,
              height: 32,
              child: Icon(
                audio.isPlaying ? Icons.stop : Icons.play_arrow,
                size: 24,
                color: canPlay ? colors.textPrimary : colors.borderStrong,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.gapMedium),
          GestureDetector(
            onTap: audio.isGenerating ? null : onRecord,
            behavior: HitTestBehavior.opaque,
            child: SizedBox(
              width: 32,
              height: 32,
              child: Center(
                child: Container(
                  width: audio.isRecording ? 20 : 14,
                  height: audio.isRecording ? 20 : 14,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: colors.danger,
                    border: audio.isRecording
                        ? Border.all(
                            color: colors.danger.withValues(alpha: 0.3),
                            width: 3,
                          )
                        : null,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.gapMedium),
          Text(
            _format(audio.duration),
            style: AppTypography.captionSans.copyWith(
              color: colors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const Spacer(),
          if (showGenerate)
            if (audio.isGenerating)
              const Padding(
                padding: EdgeInsets.all(AppSpacing.gapMedium),
                child: AppProgressIndicator(size: 16),
              )
            else
              Opacity(
                opacity: canGenerate ? 1 : 0.35,
                child: TextLinkButton(
                  label: l10n.editVocabGenerateAudio,
                  onPressed: canGenerate ? onGenerate : null,
                ),
              ),
          // TextLinkButton carries its own EdgeInsets.all(gapMedium) hit
          // padding (intentional, larger tap target). Shift the trailing
          // one back by that amount so its visible edge lines up with the
          // page's right margin instead of shrinking the tap target.
          Transform.translate(
            offset: const Offset(AppSpacing.gapMedium, 0),
            child: Opacity(
              opacity: canDelete ? 1 : 0.35,
              child: TextLinkButton(
                label: l10n.boxDetailDelete,
                color: colors.danger,
                onPressed: canDelete ? audio.delete : null,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

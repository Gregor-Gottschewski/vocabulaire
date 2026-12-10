import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:auto_size_text/auto_size_text.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vocabulaire/core/errors/app_exception.dart';
import 'package:vocabulaire/core/errors/app_exception_ui.dart';
import 'package:vocabulaire/core/theme/app_spacing.dart';
import 'package:vocabulaire/core/theme/app_typography.dart';
import 'package:vocabulaire/core/theme/theme_context_ext.dart';
import 'package:vocabulaire/core/widgets/app_progress_indicator.dart';
import 'package:vocabulaire/core/widgets/app_scaffold.dart';
import 'package:vocabulaire/core/widgets/text_link_button.dart';
import 'package:vocabulaire/features/boxes/models/vocabulary_box.dart';
import 'package:vocabulaire/features/sentence_finder/controllers/sentence_finder_controller.dart';
import 'package:vocabulaire/features/sentence_finder/controllers/sentence_repository.dart';
import 'package:vocabulaire/features/sentence_finder/models/sentence_suggestion.dart';
import 'package:vocabulaire/l10n/app_localizations.dart';

/// [SentenceFinderView] is a view that shows suggestions of new cards to add based
/// on [lookupWord].
class SentenceFinderView extends StatefulWidget {
  final String lookupWord;
  final VocabularyBox vocabularyBox;
  final int sugestionsNums;

  /// Create new [SentenceFinderView] with:
  ///   - [lookupWord]: The word to lookup; phrases base on this word.
  ///   - [vocabularyBox]: The [VocabularyBox] to use for write back.
  ///   - [sugestionsNums]: Number of suggestions.
  const SentenceFinderView({
    super.key,
    required this.lookupWord,
    required this.vocabularyBox,
    this.sugestionsNums = 5,
  });

  @override
  State<StatefulWidget> createState() {
    return _SentenceFinderView();
  }
}

class _SentenceFinderView extends State<SentenceFinderView> {
  late final SentenceFinderController _controller;
  late final StreamSubscription<void> _playerCompleteSubscription;
  final _player = AudioPlayer();
  late AppLocalizations _l10n;

  /// Position of the shown suggestion in [SentenceFinderController.sentences].
  int _index = 0;
  bool _saving = false;
  bool _closing = false;
  bool _audioRequested = false;

  /// Identifies the latest request, so that outdated ones can be ignored.
  int _audioRequest = 0;

  @override
  void initState() {
    super.initState();
    _controller = SentenceFinderController(
      repository: ApiSentenceRepository(),
      targetCount: widget.sugestionsNums,
    );
    _controller.addListener(_onControllerUpdate);
    _playerCompleteSubscription = _player.onPlayerComplete.listen((_) {
      if (mounted) setState(() => _audioRequested = false);
    });
    _search();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _l10n = AppLocalizations.of(context)!;
  }

  @override
  void dispose() {
    _controller.removeListener(_onControllerUpdate);
    _controller.dispose();
    _player.dispose();
    _playerCompleteSubscription.cancel();
    super.dispose();
  }

  /// The sentence is in the target language, its translation in the source
  /// language of the box.
  Future<void> _search() {
    final box = widget.vocabularyBox;
    final target = box.targetAppLanguage;
    final source = box.sourceAppLanguage;
    if (target == null || source == null) return Future.value();
    _index = 0;
    return _controller.search(widget.lookupWord, target, source);
  }

  void _onControllerUpdate() {
    if (!mounted) return;
    setState(() {});
    _closeIfFinished();
  }

  SentenceSuggestion? get _current {
    final sentences = _controller.sentences;
    return _index < sentences.length ? sentences[_index] : null;
  }

  /// Closes the view once every suggestion has been handled or none was found
  /// to handle.
  void _closeIfFinished() {
    if (_closing || _controller.isLoading || _current != null) return;
    if (_controller.error != null || _controller.sentences.isEmpty) return;
    _closing = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Navigator.of(context).maybePop();
    });
  }

  void _next() {
    _player.stop();
    _audioRequest++;
    setState(() {
      _audioRequested = false;
      _index++;
    });
    _closeIfFinished();
  }

  Future<void> _play() async {
    final url = _current?.audioUrl;
    if (url == null || _audioRequested) return;
    final request = ++_audioRequest;
    setState(() => _audioRequested = true);
    var failed = false;
    try {
      await _player.play(UrlSource(url.toString()));
    } catch (_) {
      // The recording could not be loaded; there is nothing to play.
      failed = true;
    }
    if (!mounted) return;
    if (request != _audioRequest) {
      if (!_audioRequested) await _player.stop();
      return;
    }
    setState(() {
      if (failed) _audioRequested = false;
    });
  }

  VoidCallback? get _onPlay => _audioRequested || _saving ? null : _play;

  bool get _isLoadingAudio =>
      _audioRequested && _player.state != PlayerState.playing;

  Future<void> _save() async {
    _player.stop();
    final suggestion = _current;
    if (suggestion == null || _saving) return;
    setState(() => _saving = true);
    try {
      final audioSaved = await _controller.save(
        suggestion,
        widget.vocabularyBox.id,
      );
      if (!mounted) return;
      if (!audioSaved) {
        await context.showAppError(AppException(AppError.audioDownloadFailed));
      }
      if (mounted) _next();
    } on AppException catch (e) {
      if (mounted) await context.showAppError(e);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  /// Reserves the height of the audio button to avoid layout jumps.
  static const Widget _audioPlaceholder = Visibility(
    visible: false,
    maintainSize: true,
    maintainAnimation: true,
    maintainState: true,
    child: TextLinkButton(label: ''),
  );

  Widget _buildAudioButton(SentenceSuggestion suggestion) {
    if (suggestion.audioUrl == null) return _audioPlaceholder;
    return Transform.translate(
      offset: const Offset(-AppSpacing.gapMedium, 0),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IntrinsicWidth(
            child: TextLinkButton(
              label: _l10n.sentenceFinderPlay,
              onPressed: _onPlay,
            ),
          ),
          if (_isLoadingAudio) const AppProgressIndicator(),
        ],
      ),
    );
  }

  Widget _buildMessage(String text, {bool retry = false}) {
    final colors = context.colors;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            text,
            textAlign: TextAlign.center,
            style: AppTypography.bodySans.copyWith(color: colors.textSecondary),
          ),
          if (retry) ...[
            const SizedBox(height: AppSpacing.gapMedium),
            TextLinkButton(
              label: _l10n.sentenceFinderRetry,
              onPressed: _search,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildCard(SentenceSuggestion suggestion) {
    final colors = context.colors;
    final vocabulary = suggestion.vocabulary;
    return Column(
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: _buildAudioButton(suggestion),
        ),
        Expanded(
          child: Center(
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: AutoSizeText(
                      vocabulary.word,
                      textAlign: TextAlign.center,
                      style: AppTypography.headlineSerif.copyWith(
                        color: colors.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sectionGap),
                  Container(
                    width: 48,
                    height: AppSpacing.hairline,
                    color: colors.borderStrong,
                  ),
                  const SizedBox(height: AppSpacing.sectionGap),
                  SizedBox(
                    width: double.infinity,
                    child: AutoSizeText(
                      vocabulary.meaning,
                      textAlign: TextAlign.center,
                      style: AppTypography.headlineSerif.copyWith(
                        fontSize: 22,
                        color: colors.textPrimary,
                      ),
                    ),
                  ),
                  if (vocabulary.example.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.gapMedium),
                    Text(
                      vocabulary.example,
                      textAlign: TextAlign.center,
                      style: AppTypography.labelSans.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.sectionGap),
        Row(
          children: [
            Expanded(
              child: _ActionButton(
                label: _l10n.sentenceFinderDiscard,
                color: colors.ratingAgain,
                textColor: colors.background,
                onPressed: _saving ? null : _next,
              ),
            ),
            const SizedBox(width: AppSpacing.gapSmall),
            Expanded(
              child: _ActionButton(
                label: _l10n.editVocabSave,
                color: colors.ratingEasy,
                textColor: colors.background,
                onPressed: _saving ? null : _save,
              ),
            ),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final suggestion = _current;
    final Widget body;
    if (suggestion != null) {
      body = _buildCard(suggestion);
    } else if (_controller.isLoading) {
      body = const Center(child: AppProgressIndicator());
    } else if (_controller.error != null) {
      body = _buildMessage(_l10n.sentenceFinderError, retry: true);
    } else {
      body = _buildMessage(_l10n.sentenceFinderEmpty);
    }

    return AppScaffold(backLabel: _l10n.back, body: body);
  }
}

class _ActionButton extends StatelessWidget {
  final String label;
  final Color color;
  final Color textColor;
  final VoidCallback? onPressed;

  const _ActionButton({
    required this.label,
    required this.color,
    required this.textColor,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      type: MaterialType.transparency,
      child: GestureDetector(
        onTap: onPressed,
        behavior: HitTestBehavior.opaque,
        child: Opacity(
          opacity: onPressed == null ? 0.5 : 1,
          child: Container(
            color: color,
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.gapLarge),
            alignment: Alignment.center,
            child: Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.bodySans.copyWith(
                fontWeight: FontWeight.w600,
                color: textColor,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

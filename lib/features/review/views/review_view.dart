import 'dart:async';
import 'dart:ui';

import 'package:audioplayers/audioplayers.dart';
import 'package:auto_size_text/auto_size_text.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vocabulaire/features/boxes/controllers/box_controller.dart';
import 'package:vocabulaire/features/settings/controllers/settings_controller.dart';
import 'package:vocabulaire/l10n/app_localizations.dart';
import 'package:fsrs/fsrs.dart' hide State;
import 'package:vocabulaire/features/review/controllers/review_controller.dart';
import 'package:vocabulaire/core/models/group_type.dart';
import 'package:vocabulaire/features/review/models/review_session.dart';
import 'package:vocabulaire/features/review/models/reviewable_item.dart';
import 'package:vocabulaire/core/errors/app_exception.dart';
import 'package:vocabulaire/core/errors/app_exception_ui.dart';
import 'package:vocabulaire/core/services/app_paths.dart';
import 'package:vocabulaire/features/review/views/review_summary_view.dart';
import 'package:vocabulaire/core/widgets/primary_action_button.dart';

import 'package:vocabulaire/features/vocabulary/services/audio_upload_queue_service.dart';
import 'package:vocabulaire/features/vocabulary/services/tts_service.dart';
import 'package:vocabulaire/core/theme/app_page_route.dart';
import 'package:vocabulaire/core/theme/app_spacing.dart';
import 'package:vocabulaire/core/theme/app_typography.dart';
import 'package:vocabulaire/core/theme/theme_context_ext.dart';
import 'package:vocabulaire/core/widgets/app_scaffold.dart';
import 'package:vocabulaire/core/widgets/text_link_button.dart';

class ReviewView extends StatefulWidget {
  final String boxKey;
  final bool onlyTimely;
  final LearningMethod learningMethod;
  final bool reversed;

  const ReviewView({
    super.key,
    required this.boxKey,
    required this.onlyTimely,
    required this.learningMethod,
    this.reversed = false,
  });

  @override
  State<ReviewView> createState() => _ReviewViewState();
}

class _ReviewViewState extends State<ReviewView>
    with SingleTickerProviderStateMixin {
  late final ReviewController _reviewController;
  late final AnimationController _flipController;
  late final StreamSubscription<void> _audioPlayerCompletedSubscription;
  late final AppLifecycleListener _lifecycleListener;
  final _settingsController = SettingsController();
  final _player = AudioPlayer();
  late AppLocalizations _l10n;
  bool _flipped = false;
  bool _wasFinished = false;
  bool _generatingAudio = false;

  /// The shown card. The last one stays visible while the summary opens.
  ReviewableItem? get _shown =>
      _reviewController.current ?? _reviewController.cards.lastOrNull;

  ReviewableItem get _current => _shown!;

  bool get _isVocabulary => _current is VocabularyItem;

  bool get _hasRecording =>
      _isVocabulary && AppPaths.audioFile(_current.id).existsSync();

  bool get _ttsGenerationAllowed =>
      _current.backText.length <= TtsService.maxChars;

  @override
  void initState() {
    super.initState();
    _reviewController = ReviewController(
      boxKey: widget.boxKey,
      onlyTimely: widget.onlyTimely,
      learningMethod: widget.learningMethod,
      reversed: widget.reversed,
    );
    _reviewController.addListener(_onControllerUpdate);
    _reviewController.load();
    _flipController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
    );
    _audioPlayerCompletedSubscription = _player.onPlayerComplete.listen((_) {
      if (mounted) setState(() {});
    });
    // A held back rating would be lost if the app gets terminated.
    _lifecycleListener = AppLifecycleListener(
      onHide: _reviewController.commitPendingRating,
      onExitRequested: () async {
        _reviewController.commitPendingRating();
        return AppExitResponse.exit;
      },
    );
  }

  @override
  void dispose() {
    _lifecycleListener.dispose();
    _reviewController.removeListener(_onControllerUpdate);
    _reviewController.dispose();
    _flipController.dispose();
    _player.dispose();
    _audioPlayerCompletedSubscription.cancel();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _l10n = AppLocalizations.of(context)!;
  }

  /// Reloads the state on change of list.
  /// Shows the session summary if the session finished.
  /// Because this function can be called multiple times after session finish, only the first call opens the summary.
  void _onControllerUpdate() {
    final isFinished =
        _reviewController.box == null || _reviewController.isFinished;

    if (isFinished) {
      if (_wasFinished) return;
      _wasFinished = true;
      if (!mounted) return;
      WidgetsBinding.instance.addPostFrameCallback((_) => _showSummary());
      return;
    }

    if (!mounted) return;
    setState(() {});
  }

  /// Opens the summary. Continuing loads the next queue, otherwise the
  /// review view is closed. Sessions without rated cards are closed directly.
  Future<void> _showSummary() async {
    if (!mounted) return;
    if (_reviewController.box == null || _reviewController.length == 0) {
      Navigator.of(context).pop();
      return;
    }

    final proceed = await Navigator.of(context).push<bool>(
      AppPageRoute(
        builder: (_) => ReviewSummaryView(
          ratedCount: _reviewController.length,
          hasNext: _reviewController.hasNext,
        ),
      ),
    );
    if (!mounted) return;

    if (proceed != true) {
      Navigator.of(context).pop();
      return;
    }

    _wasFinished = false;
    _resetView();
    _reviewController.loadNext();
  }

  bool get _cardAnimationsEnabled => _settingsController.getCardAnimations();

  void _reveal() {
    setState(() => _flipped = true);
    if (_cardAnimationsEnabled) {
      _flipController.forward();
    } else {
      _flipController.value = 1;
    }
  }

  void _resetView() {
    _flipped = false;
    _flipController.value = 0;
    _generatingAudio = false;
  }

  /// Resets the card unless it is the last one, which stays as it is while the
  /// summary opens.
  void _resetViewForNext() {
    if (_reviewController.length != _reviewController.index + 1) {
      _resetView();
    }
  }

  void _playAudio() async {
    if (_current case VocabularyItem(:final vocabulary)) {
      await _player.play(
        DeviceFileSource(AppPaths.audioFilePath(vocabulary.id)),
      );
      if (mounted) setState(() {});
    }
  }

  void _rate(Rating rating) {
    _resetViewForNext();
    _player.stop();
    _reviewController.rate(rating);
  }

  void _revert() {
    _resetView();
    _player.stop();
    _reviewController.revert();
  }

  void _skip() {
    _resetViewForNext();
    _player.stop();
    _reviewController.skip();
  }

  Future<void> _generateAudio() async {
    if (_generatingAudio) return;

    final text = _current.backText.trim();
    if (text.length > TtsService.maxChars) return;

    final box = BoxController().getBox(widget.boxKey);
    if (box == null) return;

    final language = box.targetAppLanguage;
    if (language == null) return;

    final vocabularyId = _current.id;
    setState(() => _generatingAudio = true);

    try {
      await TtsService.instance.synthesizeAndSave(
        text: text,
        cardId: vocabularyId,
        languageId: language.code,
        destination: AppPaths.audioFile(vocabularyId),
      );
      if (!BoxController().isLocal(widget.boxKey)) {
        AudioUploadQueueService.instance.enqueue(
          box.groupId,
          widget.boxKey,
          vocabularyId,
        );
      }
    } on AppException catch (e) {
      if (!mounted) return;
      await context.showAppError(e);
    } finally {
      if (mounted) setState(() => _generatingAudio = false);
    }
  }

  Widget _translateOffsetLeft(Widget child) {
    return Transform.translate(
      offset: const Offset(-AppSpacing.gapMedium, 0),
      child: child,
    );
  }

  Widget _translateOffsetRight(Widget child) {
    return Transform.translate(
      offset: const Offset(AppSpacing.gapMedium, 0),
      child: child,
    );
  }

  /// Card shows only a play button instead of the question text.
  bool get _showListeningOnly => _reviewController.listeningActive && !_flipped;

  /// Reserves the height of the listener button to avoid layout jumps.
  static const Widget _listenerPlaceholder = Visibility(
    visible: false,
    maintainSize: true,
    maintainAnimation: true,
    maintainState: true,
    child: TextLinkButton(label: ''),
  );

  Widget _buildListenerButton() {
    if (_showListeningOnly) return _listenerPlaceholder;

    if (widget.reversed ? _hasRecording : _flipped && _hasRecording) {
      return _translateOffsetLeft(
        TextLinkButton(
          label: _l10n.reviewPlay,
          onPressed: _player.state != PlayerState.playing ? _playAudio : null,
        ),
      );
    }

    if (_isVocabulary &&
        (widget.reversed || _flipped) &&
        _ttsGenerationAllowed) {
      return _translateOffsetLeft(
        TextLinkButton(
          label: _l10n.editVocabGenerateAudio,
          onPressed: _generatingAudio ? null : _generateAudio,
        ),
      );
    }

    return _listenerPlaceholder;
  }

  Widget _buildHeader(int index, int indexDisplay, int total) {
    final colors = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: _ProgressBar(value: total == 0 ? 0.0 : index / total),
            ),
            const SizedBox(width: AppSpacing.gapMedium),
            Text(
              _l10n.reviewCard(indexDisplay, total),
              style: AppTypography.captionSans.copyWith(
                color: colors.textSecondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.gapSmall),
        _buildListenerButton(),
      ],
    );
  }

  Widget _buildCard(ReviewableItem current, bool isVocabularyBox) {
    final colors = context.colors;
    final showBackLabel = isVocabularyBox
        ? _l10n.reviewShowTranslation
        : _l10n.reviewShowBack;
    final example = current is VocabularyItem ? current.vocabulary.example : '';

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: double.infinity,
          child: _showListeningOnly
              ? Center(
                  child: PrimaryActionButton(
                    label: _l10n.reviewPlayToListen,
                    onPressed: _player.state != PlayerState.playing
                        ? _playAudio
                        : null,
                    fillWidth: false,
                  ),
                )
              : AutoSizeText(
                  widget.reversed ? current.backText : current.frontText,
                  textAlign: TextAlign.center,
                  style: AppTypography.headlineSerif.copyWith(
                    color: colors.textPrimary,
                  ),
                ),
        ),
        if (!_flipped) ...[
          const SizedBox(height: AppSpacing.sectionGap),
          TextLinkButton(label: showBackLabel, onPressed: _reveal),
        ],
        SizeTransition(
          sizeFactor: CurvedAnimation(
            parent: _flipController,
            curve: Curves.easeOut,
          ),
          alignment: Alignment.topCenter,
          child: FadeTransition(
            opacity: _flipController,
            child: Padding(
              padding: const EdgeInsets.only(top: AppSpacing.sectionGap),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 48,
                    height: AppSpacing.hairline,
                    color: colors.borderStrong,
                  ),
                  const SizedBox(height: AppSpacing.sectionGap),
                  SizedBox(
                    width: double.infinity,
                    child: AutoSizeText(
                      widget.reversed ? current.frontText : current.backText,
                      textAlign: TextAlign.center,
                      style: AppTypography.headlineSerif.copyWith(
                        fontSize: 22,
                        color: colors.textPrimary,
                      ),
                    ),
                  ),
                  if (example.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.gapMedium),
                    Text(
                      _l10n.reviewExample(example),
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
      ],
    );
  }

  Widget _buildRatingSection() {
    final colors = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            _translateOffsetLeft(
              TextLinkButton(
                label: _l10n.reviewRevert,
                onPressed: _reviewController.canRevert ? _revert : null,
              ),
            ),
            const Spacer(),
            _translateOffsetRight(
              TextLinkButton(label: _l10n.reviewSkip, onPressed: _skip),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.gapMedium,),
        Row(
          children: [
            Expanded(
              child: _RatingButton(
                label: _l10n.reviewAgain,
                color: colors.ratingAgain,
                textColor: colors.background,
                onPressed: () => _rate(Rating.again),
              ),
            ),
            const SizedBox(width: AppSpacing.gapSmall),
            Expanded(
              child: _RatingButton(
                label: _l10n.reviewHard,
                color: colors.ratingHard,
                textColor: colors.background,
                onPressed: () => _rate(Rating.hard),
              ),
            ),
            const SizedBox(width: AppSpacing.gapSmall),
            Expanded(
              child: _RatingButton(
                label: _l10n.reviewGood,
                color: colors.ratingGood,
                textColor: colors.background,
                onPressed: () => _rate(Rating.good),
              ),
            ),
            const SizedBox(width: AppSpacing.gapSmall),
            Expanded(
              child: _RatingButton(
                label: _l10n.reviewEasy,
                color: colors.ratingEasy,
                textColor: colors.background,
                onPressed: () => _rate(Rating.easy),
              ),
            ),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final total = _reviewController.length;
    final indexDisplay = total == 0 ? 0 : (_reviewController.index + 1);
    final isVocabularyBox =
        _reviewController.box?.groupType == GroupType.vocabulary;

    if (_shown == null) {
      return AppScaffold(backLabel: _l10n.back, body: const SizedBox.shrink());
    }

    return AppScaffold(
      backLabel: _l10n.back,
      body: Column(
        children: [
          _buildHeader(_reviewController.index, indexDisplay, total),
          Expanded(
            child: Center(
              child: SingleChildScrollView(
                child: _buildCard(_current, isVocabularyBox),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sectionGap),
          _buildRatingSection(),
        ],
      ),
    );
  }
}

class _ProgressBar extends StatelessWidget {
  final double value;

  const _ProgressBar({required this.value});

  static const double _height = 3.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      height: _height,
      color: colors.borderSubtle,
      alignment: Alignment.centerLeft,
      child: FractionallySizedBox(
        alignment: Alignment.centerLeft,
        widthFactor: value.clamp(0.0, 1.0),
        child: Container(height: _height, color: colors.highlight),
      ),
    );
  }
}

class _RatingButton extends StatelessWidget {
  final String label;
  final Color color;
  final Color textColor;
  final VoidCallback onPressed;

  const _RatingButton({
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
    );
  }
}

import 'dart:async';
import 'dart:ui';

import 'package:audioplayers/audioplayers.dart';
import 'package:fsrs/fsrs.dart' hide State;
import 'package:material_ui/material_ui.dart';
import 'package:vocabulaire/core/errors/app_exception.dart';
import 'package:vocabulaire/core/errors/app_exception_ui.dart';
import 'package:vocabulaire/core/theme/app_page_route.dart';
import 'package:vocabulaire/core/theme/app_spacing.dart';
import 'package:vocabulaire/core/widgets/app_scaffold.dart';
import 'package:vocabulaire/core/widgets/text_link_button.dart';
import 'package:vocabulaire/features/review/controllers/review_controller.dart';
import 'package:vocabulaire/features/review/models/review_session.dart';
import 'package:vocabulaire/features/review/views/review_summary_view.dart';
import 'package:vocabulaire/features/review/widgets/rating_section.dart';
import 'package:vocabulaire/features/review/widgets/review_card.dart';
import 'package:vocabulaire/features/review/widgets/review_header.dart';
import 'package:vocabulaire/l10n/app_localizations.dart';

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
  final _player = AudioPlayer();
  late AppLocalizations _l10n;
  bool _flipped = false;
  bool _wasFinished = false;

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

  void _reveal() {
    setState(() => _flipped = true);
    if (_reviewController.cardAnimationsEnabled) {
      _flipController.forward();
    } else {
      _flipController.value = 1;
    }
  }

  void _resetView() {
    _flipped = false;
    _flipController.value = 0;
  }

  /// Resets the card unless it is the last one, which stays as it is while the
  /// summary opens.
  void _resetViewForNext() {
    if (_reviewController.length != _reviewController.index + 1) {
      _resetView();
    }
  }

  Future<void> _playAudio() async {
    final path = _reviewController.recordingPath;
    if (path == null) return;
    await _player.play(DeviceFileSource(path));
    if (mounted) setState(() {});
  }

  VoidCallback? get _onPlay =>
      _player.state != PlayerState.playing ? _playAudio : null;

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
    try {
      await _reviewController.generateAudio();
    } on AppException catch (e) {
      if (mounted) await context.showAppError(e);
    }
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

    final answerVisible = widget.reversed || _flipped;
    final TextLinkButton button;
    if (answerVisible && _reviewController.recordingPath != null) {
      button = TextLinkButton(label: _l10n.reviewPlay, onPressed: _onPlay);
    } else if (answerVisible && _reviewController.canGenerateAudio) {
      button = TextLinkButton(
        label: _l10n.editVocabGenerateAudio,
        onPressed: _reviewController.isGeneratingAudio ? null : _generateAudio,
      );
    } else {
      return _listenerPlaceholder;
    }
    return Transform.translate(
      offset: const Offset(-AppSpacing.gapMedium, 0),
      child: button,
    );
  }

  @override
  Widget build(BuildContext context) {
    final item = _reviewController.displayItem;
    if (item == null) {
      return AppScaffold(backLabel: _l10n.back, body: const SizedBox.shrink());
    }

    return AppScaffold(
      backLabel: _l10n.back,
      body: Column(
        children: [
          ReviewHeader(
            index: _reviewController.index,
            total: _reviewController.length,
            action: _buildListenerButton(),
          ),
          Expanded(
            child: Center(
              child: SingleChildScrollView(
                child: ReviewCard(
                  item: item,
                  isVocabularyBox: _reviewController.isVocabularyBox,
                  reversed: widget.reversed,
                  flipped: _flipped,
                  listeningOnly: _showListeningOnly,
                  flipAnimation: _flipController,
                  onReveal: _reveal,
                  onPlay: _onPlay,
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sectionGap),
          RatingSection(
            onRate: _rate,
            onSkip: _skip,
            onRevert: _reviewController.canRevert ? _revert : null,
          ),
        ],
      ),
    );
  }
}

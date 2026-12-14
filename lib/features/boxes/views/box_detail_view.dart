import 'package:vocabulaire/features/boxes/widgets/daily_limit_sheet.dart';
import 'package:vocabulaire/features/boxes/controllers/box_detail_controller.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vocabulaire/l10n/app_localizations.dart';
import 'package:vocabulaire/features/boxes/repositories/box_repository.dart';
import 'package:vocabulaire/features/review/views/review_view.dart';

import 'package:vocabulaire/features/review/models/review_session.dart';
import 'package:vocabulaire/features/review/widgets/learning_method_label.dart';
import 'package:vocabulaire/features/boxes/models/vocabulary_box.dart';
import 'package:vocabulaire/core/theme/app_page_route.dart';
import 'package:vocabulaire/core/theme/app_spacing.dart';
import 'package:vocabulaire/core/theme/app_typography.dart';
import 'package:vocabulaire/core/theme/theme_context_ext.dart';
import 'package:vocabulaire/features/vocabulary/views/vocabulary_list_view.dart';
import 'package:vocabulaire/core/widgets/app_bottom_sheet.dart';
import 'package:vocabulaire/features/review/widgets/due_refresh_mixin.dart';
import 'package:vocabulaire/core/widgets/key_value_row.dart';
import 'package:vocabulaire/core/widgets/primary_action_button.dart';
import 'package:vocabulaire/core/widgets/selectable_option_card.dart';
import 'package:vocabulaire/core/widgets/text_link_button.dart';

/// The [BoxDetailView] contains a box description, review options, start
/// session button and edit vocabulary list button.
class BoxDetailView extends StatefulWidget {
  final VocabularyBox box;
  final String boxKey;

  const BoxDetailView({super.key, required this.box, required this.boxKey});

  @override
  State<BoxDetailView> createState() => _BoxDetailWidget();
}

class _BoxDetailWidget extends State<BoxDetailView>
    with DueRefreshMixin<BoxDetailView> {
  late final ValueNotifier<List<MapEntry<String, VocabularyBox>>> _boxNotifier;
  late final BoxDetailController _options;
  late AppLocalizations _l10n;

  @override
  void initState() {
    super.initState();
    _boxNotifier = BoxRepository().listenableForKeys([widget.boxKey]);
    _options = BoxDetailController(widget.box, boxKey: widget.boxKey)
      ..addListener(_onOptionsChanged);
  }

  void _onOptionsChanged() => setState(() {});

  @override
  void dispose() {
    _boxNotifier.dispose();
    _options.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _l10n = AppLocalizations.of(context)!;
  }

  Future<void> _pickMethod() async {
    final result = await showAppPicker<LearningMethod>(
      context: context,
      title: _l10n.boxDetailMethod,
      children: [
        for (final method in LearningMethod.values)
          SelectableOptionCard(
            title: method.label(_l10n),
            selected: method == _options.method,
            onTap: () => Navigator.of(context).pop(method),
          ),
      ],
    );
    if (result != null) _options.method = result;
  }

  Future<void> _editDailyLimit() async {
    final result = await showDailyLimitSheet(
      context,
      enabled: _options.dailyLimitEnabled,
      limit: _options.dailyLimit,
    );
    if (!mounted) return;
    _options.setDailyLimit(enabled: result.enabled, limit: result.limit);
  }

  void _openVocabularyList() {
    Navigator.of(context).push(
      AppPageRoute(
        builder: (_) => VocabularyListView(
          multipleBoxes: false,
          boxListenable: _boxNotifier,
        ),
      ),
    );
  }

  void _startSession() {
    Navigator.of(context).push(
      AppPageRoute(
        builder: (_) => ReviewView(
          boxKey: widget.boxKey,
          onlyTimely: _options.onlyTimely,
          learningMethod: _options.method,
          reversed: _options.reversed,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final box = widget.box;

    final items = ReviewSession.reviewableItemsForBox(box);
    scheduleDueRebuild(items);

    final matchingCards = _options.matching(box, items);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          box.name,
          style: AppTypography.headlineSerif.copyWith(
            color: colors.textPrimary,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          _l10n.boxDetailSubline(items.length, matchingCards.length),
          style: AppTypography.captionSans.copyWith(
            color: colors.textSecondary,
          ),
        ),
        if (box.description.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.sectionGap),
          Text(
            _l10n.boxDetailDescription,
            style: AppTypography.labelSans.copyWith(color: colors.textLabel),
          ),
          const SizedBox(height: 6),
          Text(
            box.description,
            style: AppTypography.bodySans.copyWith(color: colors.textPrimary),
          ),
        ],
        const SizedBox(height: AppSpacing.sectionGap),
        KeyValueRowGroup(
          children: [
            if (_options.canReverse(box))
              KeyValueRow.toggle(
                label: _l10n.boxDetailFlipLanguages,
                value: _options.reversed,
                onChanged: (v) => _options.reversed = v,
              ),

            KeyValueRow.toggle(
              label: _l10n.boxDetailDueVocabs,
              value: _options.onlyTimely,
              onChanged: (v) => _options.onlyTimely = v,
            ),
            KeyValueRow.value(
              label: _l10n.boxDetailMethod,
              value: _options.method.label(_l10n),
              onTap: _pickMethod,
            ),
            KeyValueRow.value(
              label: _l10n.boxDetailDailyLimit,
              value: _options.dailyLimitEnabled
                  ? _l10n.boxDetailDailyLimitValue(_options.dailyLimit)
                  : _l10n.boxDetailDailyLimitOff,
              onTap: _editDailyLimit,
            ),
          ],
        ),
        const Spacer(),
        TextLinkButton(
          label: _l10n.boxDetailEditVocabs,
          onPressed: _openVocabularyList,
        ),
        const SizedBox(height: AppSpacing.gapMedium),
        PrimaryActionButton(
          label: _l10n.boxDetailStart,
          onPressed: matchingCards.isNotEmpty ? _startSession : null,
        ),
      ],
    );
  }
}

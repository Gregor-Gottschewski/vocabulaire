import 'package:material_ui/material_ui.dart';
import 'package:vocabulaire/features/groups/repositories/group_repository.dart';
import 'package:vocabulaire/l10n/app_localizations.dart';
import 'package:vocabulaire/features/boxes/repositories/box_repository.dart';
import 'package:vocabulaire/core/models/group_type.dart';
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
import 'package:vocabulaire/features/boxes/widgets/daily_limit_stepper.dart';
import 'package:vocabulaire/features/review/widgets/due_refresh_mixin.dart';
import 'package:vocabulaire/core/widgets/key_value_row.dart';
import 'package:vocabulaire/core/widgets/pill_toggle.dart';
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
  late AppLocalizations _l10n;
  bool _onlyTimely = true;
  bool _reversed = false;
  LearningMethod _selectedOption = LearningMethod.all;
  bool _dailyLimitEnabled = false;
  int _dailyLimit = 20;

  @override
  void initState() {
    super.initState();
    _boxNotifier = BoxRepository().listenableForKeys([widget.boxKey]);
    _dailyLimitEnabled = widget.box.dailyLimitEnabled;
    _dailyLimit = widget.box.dailyLimit;
  }

  /// Persists the daily-limit settings, reading the box fresh from
  /// [BoxRepository] rather than relying on the possibly stale [widget.box].
  void _persistDailyLimit({bool? enabled, int? limit}) {
    final current = BoxRepository().getBox(widget.boxKey) ?? widget.box;
    final updated = current.copyWith(
      dailyLimitEnabled: enabled,
      dailyLimit: limit,
    );
    BoxRepository().updateBox(widget.boxKey, updated);
  }

  @override
  void dispose() {
    _boxNotifier.dispose();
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
            selected: method == _selectedOption,
            onTap: () => Navigator.of(context).pop(method),
          ),
      ],
    );
    if (result != null) setState(() => _selectedOption = result);
  }

  Future<void> _editDailyLimit() async {
    var enabled = _dailyLimitEnabled;
    var limit = _dailyLimit;

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: context.colors.background,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (sheetContext, setSheetState) {
            final colors = sheetContext.colors;
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.pageHorizontal,
                  AppSpacing.sectionGap,
                  AppSpacing.pageHorizontal,
                  AppSpacing.sectionGap,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            _l10n.boxDetailDailyLimitEnable,
                            style: AppTypography.bodySans.copyWith(
                              color: colors.textPrimary,
                            ),
                          ),
                        ),
                        PillToggle(
                          value: enabled,
                          onChanged: (v) => setSheetState(() => enabled = v),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sectionGap),
                    Opacity(
                      opacity: enabled ? 1 : 0.35,
                      child: IgnorePointer(
                        ignoring: !enabled,
                        child: DailyLimitStepper(
                          value: limit,
                          onChanged: (v) => setSheetState(() => limit = v),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    setState(() {
      _dailyLimitEnabled = enabled;
      _dailyLimit = limit;
    });
    _persistDailyLimit(enabled: enabled, limit: limit);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final box = widget.box;

    final items = ReviewSession.reviewableItemsForBox(box);
    scheduleDueRebuild(items);

    final matchingCards = ReviewSession.filterItems(
      items,
      onlyTimely: _onlyTimely,
      method: _selectedOption,
      dailyLimitEnabled: box.dailyLimitEnabled,
      remainingNewCards: box.remainingNewCardsToday,
    );

    final groupType = GroupRepository().getGroup(widget.box.groupId)?.type;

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
            if (groupType == GroupType.vocabulary.name)
              KeyValueRow.toggle(
                label: _l10n.boxDetailFlipLanguages,
                value: _reversed,
                onChanged: (v) => setState(() => _reversed = v),
              ),

            KeyValueRow.toggle(
              label: _l10n.boxDetailDueVocabs,
              value: _onlyTimely,
              onChanged: (v) => setState(() => _onlyTimely = v),
            ),
            KeyValueRow.value(
              label: _l10n.boxDetailMethod,
              value: _selectedOption.label(_l10n),
              onTap: _pickMethod,
            ),
            KeyValueRow.value(
              label: _l10n.boxDetailDailyLimit,
              value: _dailyLimitEnabled
                  ? _l10n.boxDetailDailyLimitValue(_dailyLimit)
                  : _l10n.boxDetailDailyLimitOff,
              onTap: _editDailyLimit,
            ),
          ],
        ),
        const Spacer(),
        TextLinkButton(
          label: _l10n.boxDetailEditVocabs,
          onPressed: () {
            Navigator.of(context).push(
              AppPageRoute(
                builder: (_) => VocabularyListView(
                  multipleBoxes: false,
                  boxListenable: _boxNotifier,
                ),
              ),
            );
          },
        ),
        const SizedBox(height: AppSpacing.gapMedium),
        PrimaryActionButton(
          label: _l10n.boxDetailStart,
          onPressed: matchingCards.isNotEmpty
              ? () {
                  Navigator.of(context).push(
                    AppPageRoute(
                      builder: (_) => ReviewView(
                        boxKey: widget.boxKey,
                        onlyTimely: _onlyTimely,
                        learningMethod: _selectedOption,
                        reversed: _reversed,
                      ),
                    ),
                  );
                }
              : null,
        ),
      ],
    );
  }
}

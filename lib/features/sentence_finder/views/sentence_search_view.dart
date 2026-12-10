import 'package:material_ui/material_ui.dart';
import 'package:vocabulaire/core/theme/app_spacing.dart';
import 'package:vocabulaire/core/theme/app_typography.dart';
import 'package:vocabulaire/core/theme/theme_context_ext.dart';
import 'package:vocabulaire/core/theme/app_page_route.dart';
import 'package:vocabulaire/core/widgets/app_scaffold.dart';
import 'package:vocabulaire/core/widgets/app_text_field.dart';
import 'package:vocabulaire/core/widgets/primary_action_button.dart';
import 'package:vocabulaire/features/boxes/models/vocabulary_box.dart';
import 'package:vocabulaire/features/sentence_finder/views/sentence_finder_view.dart';
import 'package:vocabulaire/l10n/app_localizations.dart';

/// Lets the user define the exact search before [SentenceFinderView] looks
/// for sentences, e.g. drop the article of "la maison" or special characters.
class SentenceSearchView extends StatefulWidget {
  final String word;
  final VocabularyBox vocabularyBox;

  const SentenceSearchView({
    super.key,
    required this.word,
    required this.vocabularyBox,
  });

  @override
  State<SentenceSearchView> createState() => _SentenceSearchViewState();
}

class _SentenceSearchViewState extends State<SentenceSearchView> {
  late final TextEditingController _field;

  @override
  void initState() {
    super.initState();
    _field = TextEditingController(text: widget.word);
  }

  @override
  void dispose() {
    _field.dispose();
    super.dispose();
  }

  Future<void> _start() async {
    final query = _field.text.trim();
    if (query.isEmpty) return;
    await Navigator.push(
      context,
      AppPageRoute(
        builder: (context) => SentenceFinderView(
          lookupWord: query,
          vocabularyBox: widget.vocabularyBox,
        ),
      ),
    );
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final canSearch = _field.text.trim().isNotEmpty;
    return AppScaffold(
      backLabel: l10n.back,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.sentenceSearchTitle,
            style: AppTypography.headlineSerif.copyWith(
              color: colors.textPrimary,
            ),
          ),
          const SizedBox(height: AppSpacing.gapMedium),
          Text(
            l10n.sentenceSearchHint,
            style: AppTypography.bodySans.copyWith(color: colors.textSecondary),
          ),
          const SizedBox(height: AppSpacing.sectionGap),
          AppTextField(
            controller: _field,
            placeholder: l10n.sentenceSearchField,
            textInputAction: TextInputAction.search,
            onSubmitted: (_) => _start(),
          ),
          const Spacer(),
          PrimaryActionButton(
            label: l10n.sentenceSearchStart,
            onPressed: canSearch ? _start : null,
          ),
        ],
      ),
    );
  }
}

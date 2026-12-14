import 'package:material_ui/material_ui.dart';
import 'package:vocabulaire/l10n/app_localizations.dart';
import 'package:vocabulaire/features/vocabulary/views/vocabulary_list_view.dart';
import 'package:vocabulaire/features/boxes/repositories/box_repository.dart';
import 'package:vocabulaire/features/boxes/models/vocabulary_box.dart';
import 'package:vocabulaire/core/theme/theme_context_ext.dart';
import 'package:vocabulaire/features/groups/views/groups_list_view.dart';
import 'package:vocabulaire/features/settings/views/settings_view.dart';
import 'package:vocabulaire/core/widgets/app_tab_bar.dart';

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  late final ValueNotifier<List<MapEntry<String, VocabularyBox>>>
  _allBoxesNotifier;
  late final List<Widget> _views;
  final List<GlobalKey<NavigatorState>> _tabNavigatorKeys = List.generate(
    3,
    (_) => GlobalKey<NavigatorState>(),
  );
  final BoxRepository _boxRepository = BoxRepository();
  late AppLocalizations _l10n;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _allBoxesNotifier = _boxRepository.listenableForAll();
    _views = [
      const GroupsListView(),
      VocabularyListView(multipleBoxes: true, boxListenable: _allBoxesNotifier),
      const SettingsView(),
    ];
  }

  @override
  void dispose() {
    _allBoxesNotifier.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _l10n = AppLocalizations.of(context)!;
  }

  void _onItemTapped(int index) {
    if (index == _selectedIndex) {
      _tabNavigatorKeys[index].currentState?.popUntil((route) => route.isFirst);
      return;
    }
    setState(() => _selectedIndex = index);
  }

  Widget _buildTab(int index) {
    return Navigator(
      key: _tabNavigatorKeys[index],
      onGenerateRoute: (settings) => PageRouteBuilder(
        settings: settings,
        pageBuilder: (context, animation, secondaryAnimation) => _views[index],
        transitionDuration: Duration.zero,
        reverseTransitionDuration: Duration.zero,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colors.background,
      body: IndexedStack(
        index: _selectedIndex,
        children: List.generate(_views.length, _buildTab),
      ),
      bottomNavigationBar: AppTabBar(
        items: [_l10n.tabGroups, _l10n.tabVokabeln, _l10n.tabEinstellungen],
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
      ),
    );
  }
}

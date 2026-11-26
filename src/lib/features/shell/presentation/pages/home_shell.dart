import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/providers.dart';
import '../../../../core/logging/app_logger.dart';
import '../../../../core/logging/log_messages.dart';
import '../../../../core/widgets/app_background.dart';
import '../../../../data/models/notebook/notebook.dart';
import '../../../../data/models/server/server_config.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../notebooks/presentation/pages/notebook_detail_page.dart';
import '../../../notebooks/presentation/pages/notebook_list_page.dart';
import '../../../practice/presentation/pages/practice_home_page.dart';
import '../../../settings/presentation/pages/settings_page.dart';
import '../widgets/app_bottom_nav.dart';

/// P2 main shell: notebook list (home), practice and settings.
///
/// Each tab keeps its own widget state through [IndexedStack]. Secondary pages
/// are pushed on the root Navigator so the bottom navigation is hidden.
class HomeShell extends ConsumerStatefulWidget {
  const HomeShell({super.key});

  @override
  ConsumerState<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends ConsumerState<HomeShell> {
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    AppLogger.debug(AppLogMessages.homeShellOpened);
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(authControllerProvider).session;
    if (session == null) {
      return const SizedBox.shrink();
    }

    return AppBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: IndexedStack(
          index: _selectedIndex,
          children: [
            NotebookListPage(onOpenNotebook: _openNotebook),
            const PracticeHomePage(),
            SettingsPage(
              session: session,
              configService: ref.read(serverConfigServiceProvider),
              showBackButton: false,
              embedded: true,
              onLogout: _handleLogout,
              onClearSavedCredentials: _handleClearSavedCredentials,
              onServerChanged: _handleServerChanged,
            ),
          ],
        ),
        bottomNavigationBar: AppBottomNav(
          selectedIndex: _selectedIndex,
          onDestinationSelected: _selectTab,
        ),
      ),
    );
  }

  void _selectTab(int index) {
    if (index == _selectedIndex) {
      return;
    }
    setState(() {
      _selectedIndex = index;
    });
  }

  Future<void> _openNotebook(Notebook notebook) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(builder: (_) => NotebookDetailPage(notebook: notebook)),
    );
  }

  Future<void> _handleLogout() async {
    await ref.read(authControllerProvider.notifier).logout();
  }

  Future<void> _handleClearSavedCredentials() async {
    await ref.read(authControllerProvider.notifier).clearSavedCredentials();
  }

  Future<void> _handleServerChanged(ServerConfig config) async {
    await ref
        .read(authControllerProvider.notifier)
        .returnToLoginAfterServerChange(config);
  }
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/models/server/server_config.dart';
import '../../data/models/word/word.dart';
import '../../features/auth/presentation/controllers/auth_controller.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/bootstrap/presentation/pages/bootstrap_gate.dart';
import '../../features/notebooks/presentation/pages/notebook_detail_page.dart';
import '../../features/notebooks/presentation/pages/notebook_edit_page.dart';
import '../../features/notebooks/presentation/pages/notebook_list_page.dart';
import '../../features/practice/presentation/pages/practice_home_page.dart';
import '../../features/practice/presentation/pages/practice_scope_page.dart';
import '../../features/practice/presentation/pages/practice_session_page.dart';
import '../../features/settings/presentation/pages/about_page.dart';
import '../../features/settings/presentation/pages/language_settings_page.dart';
import '../../features/settings/presentation/pages/legal_document_page.dart';
import '../../features/settings/presentation/pages/password_change_page.dart';
import '../../features/settings/presentation/pages/self_test_page.dart';
import '../../features/settings/presentation/pages/server_settings_page.dart';
import '../../features/settings/presentation/pages/settings_page.dart';
import '../../features/settings/presentation/pages/storage_settings_page.dart';
import '../../features/shell/presentation/pages/home_shell.dart';
import '../../features/words/presentation/pages/word_detail_page.dart';
import '../../features/words/presentation/pages/word_edit_page.dart';
import '../../features/words/presentation/pages/word_search_page.dart';
import '../../services/practice/models/practice_session.dart';
import '../providers.dart';
import 'route_args.dart';
import 'route_guard.dart';
import 'route_paths.dart';

/// Application route table and guards.
final goRouterProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier<int>(0);
  ref.listen(authControllerProvider, (_, _) => refresh.value++);
  ref.onDispose(refresh.dispose);

  return GoRouter(
    initialLocation: RoutePaths.splash,
    refreshListenable: refresh,
    redirect: (context, state) => authRedirect(ref, state),
    routes: <RouteBase>[
      GoRoute(
        path: RoutePaths.splash,
        builder: (context, state) => const BootstrapGate(),
      ),
      GoRoute(
        path: RoutePaths.login,
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: RoutePaths.setupServer,
        builder: (context, state) => SettingsPage(
          initialConfig: _extra<ServerConfig>(state),
          configService: ref.read(serverConfigServiceProvider),
        ),
      ),

      // Secondary pages are full-screen routes above the tab shell.
      GoRoute(
        path: RoutePaths.notebooksNew,
        builder: (context, state) => const NotebookEditPage.create(),
      ),
      GoRoute(
        path: '/notebooks/:id/edit',
        builder: (context, state) => NotebookEditPage.edit(
          notebook: _require<NotebookRouteArgs>(state).notebook,
        ),
      ),
      GoRoute(
        path: '/notebooks/:id',
        builder: (context, state) => NotebookDetailPage(
          notebook: _require<NotebookRouteArgs>(state).notebook,
        ),
      ),
      GoRoute(
        path: RoutePaths.wordSearch,
        builder: (context, state) => const WordSearchPage(),
      ),
      GoRoute(
        path: RoutePaths.wordsNew,
        builder: (context, state) => WordEditPage.create(
          addToNotebook: _extra<WordCreateRouteArgs>(state)?.addToNotebook,
        ),
      ),
      GoRoute(
        path: '/words/:id/edit',
        builder: (context, state) =>
            WordEditPage.edit(word: _require<Word>(state)),
      ),
      GoRoute(
        path: '/words/:id',
        builder: (context, state) {
          final args = _require<WordDetailRouteArgs>(state);
          return WordDetailPage(
            word: args.word,
            currentNotebook: args.currentNotebook,
          );
        },
      ),
      GoRoute(
        path: RoutePaths.practiceScope,
        builder: (context, state) => PracticeScopePage(
          initialSelection: _extra<List<Word>>(state) ?? const <Word>[],
        ),
      ),
      GoRoute(
        path: RoutePaths.practiceSession,
        builder: (context, state) =>
            PracticeSessionPage(session: _require<PracticeSession>(state)),
      ),
      GoRoute(
        path: RoutePaths.settingsServer,
        builder: (context, state) {
          final args = _extra<ServerSettingsRouteArgs>(state);
          return ServerSettingsPage(
            configService:
                args?.configService ?? ref.read(serverConfigServiceProvider),
            initialConfig: args?.initialConfig,
            currentServerIdentity: args?.currentServerIdentity,
          );
        },
      ),
      GoRoute(
        path: RoutePaths.settingsPassword,
        builder: (context, state) => const PasswordChangePage(),
      ),
      GoRoute(
        path: RoutePaths.settingsLanguage,
        builder: (context, state) => const LanguageSettingsPage(),
      ),
      GoRoute(
        path: RoutePaths.settingsStorage,
        builder: (context, state) => const StorageSettingsPage(),
      ),
      GoRoute(
        path: RoutePaths.settingsAbout,
        builder: (context, state) => const AboutPage(),
      ),
      GoRoute(
        path: RoutePaths.settingsAboutTerms,
        builder: (context, state) =>
            const LegalDocumentPage(kind: LegalDocumentKind.userAgreement),
      ),
      GoRoute(
        path: RoutePaths.settingsAboutPrivacy,
        builder: (context, state) =>
            const LegalDocumentPage(kind: LegalDocumentKind.privacyPolicy),
      ),
      GoRoute(
        path: RoutePaths.settingsAboutSelfTest,
        builder: (context, state) => const SelfTestPage(),
      ),

      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            HomeShell(navigationShell: navigationShell),
        branches: <StatefulShellBranch>[
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: RoutePaths.notebooks,
                builder: (context, state) => NotebookListPage(
                  onOpenNotebook: (notebook) => context.push(
                    RoutePaths.notebookDetail(notebook.id),
                    extra: NotebookRouteArgs(notebook),
                  ),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: RoutePaths.practice,
                builder: (context, state) => const PracticeHomePage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: RoutePaths.settings,
                builder: (context, state) => const _SettingsTabPage(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
});

T? _extra<T>(GoRouterState state) {
  final extra = state.extra;
  return extra is T ? extra : null;
}

T _require<T>(GoRouterState state) {
  final extra = state.extra;
  if (extra is T) {
    return extra;
  }
  throw StateError('Missing route data for ${state.matchedLocation}');
}

class _SettingsTabPage extends ConsumerWidget {
  const _SettingsTabPage();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(authControllerProvider).session;
    if (session == null) {
      return const SizedBox.shrink();
    }

    return SettingsPage(
      session: session,
      configService: ref.read(serverConfigServiceProvider),
      showBackButton: false,
      embedded: true,
      onLogout: () => ref.read(authControllerProvider.notifier).logout(),
      onClearSavedCredentials: () =>
          ref.read(authControllerProvider.notifier).clearSavedCredentials(),
      onServerChanged: (config) => ref
          .read(authControllerProvider.notifier)
          .returnToLoginAfterServerChange(config),
    );
  }
}

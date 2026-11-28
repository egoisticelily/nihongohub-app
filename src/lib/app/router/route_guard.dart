import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/models/word/word.dart';
import '../../features/auth/presentation/controllers/auth_controller.dart';
import 'route_args.dart';
import 'route_paths.dart';

/// Redirects based on authentication state.
///
/// While the stored session is being restored the app stays on the splash
/// route. Unauthenticated users only see the login and pre-login server setup;
/// authenticated users are moved back to the notebook tab.
String? authRedirect(Ref ref, GoRouterState state) {
  final auth = ref.read(authControllerProvider);
  final location = state.matchedLocation;

  if (auth.status == AuthStatus.restoring) {
    return location == RoutePaths.splash ? null : RoutePaths.splash;
  }

  if (auth.status == AuthStatus.unauthenticated) {
    if (location == RoutePaths.login ||
        location == RoutePaths.setupServer ||
        location == RoutePaths.settingsLanguage ||
        location == RoutePaths.settingsAbout ||
        location == RoutePaths.settingsAboutTerms ||
        location == RoutePaths.settingsAboutPrivacy ||
        location == RoutePaths.settingsAboutSelfTest) {
      return null;
    }
    return RoutePaths.login;
  }

  if (location == RoutePaths.splash ||
      location == RoutePaths.login ||
      location == RoutePaths.setupServer) {
    return RoutePaths.notebooks;
  }

  // Secondary pages carry their model through `extra`; a bookmark or deep link
  // without it falls back to a safe list page instead of crashing.
  if (location.startsWith('/notebooks/') &&
      location != RoutePaths.notebooksNew &&
      state.extra is! NotebookRouteArgs) {
    return RoutePaths.notebooks;
  }
  if (location.startsWith('/words/') && location != RoutePaths.wordsNew) {
    if (location.endsWith('/edit')) {
      if (state.extra is! Word) {
        return RoutePaths.notebooks;
      }
    } else if (state.extra is! WordDetailRouteArgs) {
      return RoutePaths.notebooks;
    }
  }
  if (location == RoutePaths.practiceSession && state.extra == null) {
    return RoutePaths.practice;
  }

  return null;
}

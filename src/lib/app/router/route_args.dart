import '../../data/models/notebook/notebook.dart';
import '../../data/models/server/server_config.dart';
import '../../data/models/word/word.dart';
import '../../services/server_config/server_config_service.dart';

/// Extra data for the notebook detail/edit routes.
class NotebookRouteArgs {
  const NotebookRouteArgs(this.notebook);

  final Notebook notebook;
}

/// Extra data for the word detail route, including the notebook it came from.
class WordDetailRouteArgs {
  const WordDetailRouteArgs({required this.word, this.currentNotebook});

  final Word word;
  final Notebook? currentNotebook;
}

/// Extra data for the word create route.
class WordCreateRouteArgs {
  const WordCreateRouteArgs({this.addToNotebook});

  final Notebook? addToNotebook;
}

/// Extra data for the server settings page.
class ServerSettingsRouteArgs {
  const ServerSettingsRouteArgs({
    required this.configService,
    this.initialConfig,
    this.currentServerIdentity,
  });

  final ServerConfigService configService;
  final ServerConfig? initialConfig;
  final String? currentServerIdentity;
}

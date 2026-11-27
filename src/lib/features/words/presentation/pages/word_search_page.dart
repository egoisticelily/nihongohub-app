import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nihongohub_app/l10n/generated/app_localizations.dart';

import '../../../../app/providers.dart';
import '../../../../app/router/route_args.dart';
import '../../../../app/router/route_paths.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/errors/error_mapper.dart';
import '../../../../core/widgets/app_background.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/empty_state_view.dart';
import '../../../../core/widgets/error_state_view.dart';
import '../../../../core/widgets/loading_state_view.dart';
import '../../../../data/models/common/api_message.dart';
import '../../../../data/models/word/word.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../auth/presentation/utils/auth_failure_handler.dart';
import '../utils/word_actions.dart';
import '../widgets/word_card.dart';

/// Global word search page opened from the notebook list.
///
/// Results are not tied to a notebook, so the word action panel hides
/// "remove from current notebook" and adding to another notebook starts from a
/// blank current-notebook context.
class WordSearchPage extends ConsumerStatefulWidget {
  const WordSearchPage({super.key});

  @override
  ConsumerState<WordSearchPage> createState() => _WordSearchPageState();
}

class _WordSearchPageState extends ConsumerState<WordSearchPage> {
  final _searchController = TextEditingController();
  bool _isLoading = false;
  AppException? _error;
  List<Word> _words = const <Word>[];
  List<ApiMessage> _messages = const <ApiMessage>[];
  String _query = '';
  bool _hasSearched = false;
  int _searchSequence = 0;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return AppBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text(
            l10n.wordSearchPageTitle,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
          ),
        ),
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.sm,
                  AppSpacing.lg,
                  AppSpacing.sm,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AppTextField(
                      label: l10n.wordGlobalSearchLabel,
                      hint: l10n.wordSearchHint,
                      prefixIcon: Icons.search,
                      controller: _searchController,
                      textInputAction: TextInputAction.search,
                      onFieldSubmitted: (_) => _search(_searchController.text),
                      suffixIcon: IconButton(
                        onPressed: () => _search(_searchController.text),
                        tooltip: l10n.wordSearchAction,
                        icon: const Icon(Icons.arrow_forward_rounded, size: 20),
                      ),
                    ),
                    if (_hasSearched)
                      Align(
                        alignment: Alignment.centerLeft,
                        child: TextButton.icon(
                          onPressed: _clearSearch,
                          icon: const Icon(Icons.close_rounded, size: 18),
                          label: Text(l10n.clearSearchAction),
                        ),
                      ),
                    Text(
                      l10n.wordGlobalEffectHint,
                      style: const TextStyle(
                        color: AppColors.textTertiary,
                        fontSize: 11,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(child: _buildResults(l10n)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildResults(AppLocalizations l10n) {
    if (!_hasSearched && !_isLoading && _error == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.search_rounded,
                size: 48,
                color: AppColors.textTertiary,
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                l10n.wordSearchInitialHint,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (_isLoading && _words.isEmpty) {
      return const LoadingStateView();
    }

    final error = _error;
    if (error != null && _words.isEmpty) {
      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: ErrorStateView(
              message: ErrorMapper.userMessage(error, l10n),
              onRetry: () => _search(_query),
            ),
          ),
        ),
      );
    }

    if (_hasSearched && _words.isEmpty && !_isLoading) {
      return EmptyStateView(
        icon: Icons.search_off_rounded,
        title: l10n.wordSearchEmptyTitle,
        description: l10n.wordSearchEmptyDescription,
        actionLabel: l10n.clearSearchAction,
        onAction: _clearSearch,
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.sm,
        AppSpacing.lg,
        AppSpacing.xl,
      ),
      children: [
        if (_isLoading) ...[
          const LinearProgressIndicator(minHeight: 2),
          const SizedBox(height: AppSpacing.md),
        ],
        if (_messages.isNotEmpty) ...[
          _PartialLoadBanner(
            message: l10n.wordPartialLoadWarning(_messages.length),
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        ..._words.map(
          (word) => Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: WordCard(
              word: word,
              onTap: () => _openWordDetail(word),
              onManage: () => _manageWord(word),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _search(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      _clearSearch();
      return;
    }
    final session = ref.read(authControllerProvider).session;
    if (session == null) {
      return;
    }
    final requestId = ++_searchSequence;

    setState(() {
      _words = const <Word>[];
      _messages = const <ApiMessage>[];
      _isLoading = true;
      _error = null;
      _query = trimmed;
      _hasSearched = true;
    });

    try {
      final result = await ref
          .read(wordServiceProvider)
          .search(session, trimmed);
      if (!mounted || requestId != _searchSequence) {
        return;
      }
      setState(() {
        _words = result.words;
        _messages = result.messages;
        _isLoading = false;
      });
    } on AppException catch (error) {
      if (!mounted || requestId != _searchSequence) {
        return;
      }
      if (error.isAuthenticationFailure) {
        await handleAuthFailure(context, ref);
        return;
      }
      setState(() {
        _isLoading = false;
        _error = error;
      });
    } catch (error) {
      if (!mounted || requestId != _searchSequence) {
        return;
      }
      setState(() {
        _isLoading = false;
        _error = AppException(AppErrorType.unknown, cause: error);
      });
    }
  }

  void _clearSearch() {
    _searchSequence++;
    _searchController.clear();
    setState(() {
      _isLoading = false;
      _error = null;
      _words = const <Word>[];
      _messages = const <ApiMessage>[];
      _query = '';
      _hasSearched = false;
    });
  }

  Future<void> _openWordDetail(Word word) async {
    final changed = await context.push<bool>(
      RoutePaths.wordDetail(word.id),
      extra: WordDetailRouteArgs(word: word),
    );
    if (!mounted || changed != true) {
      return;
    }
    await _search(_query);
  }

  Future<void> _manageWord(Word word) async {
    final changed = await showAndHandleWordActions(
      context: context,
      ref: ref,
      word: word,
      currentNotebook: null,
    );
    if (!mounted || !changed) {
      return;
    }
    await _search(_query);
  }
}

class _PartialLoadBanner extends StatelessWidget {
  const _PartialLoadBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.warningSurface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        border: Border.all(color: AppColors.warningBorder),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.warning_amber_rounded,
            color: AppColors.warning,
            size: 18,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                color: AppColors.warning,
                fontSize: 12,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

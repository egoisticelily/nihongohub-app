import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nihongohub_app/l10n/generated/app_localizations.dart';

import '../../../../app/providers.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/errors/api_error_code.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/errors/error_mapper.dart';
import '../../../../core/widgets/app_background.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../data/models/auth/auth_session.dart';
import '../../../../data/models/notebook/notebook.dart';
import '../../../../data/models/word/word.dart';
import '../../../../services/word/word_service.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../auth/presentation/utils/auth_failure_handler.dart';

/// P4 word create/edit page.
///
/// Creating a word from a normal notebook first persists the word and then
/// associates it with that notebook. The create API does not return an id, so
/// the new word is located with a global search before the association call.
class WordEditPage extends ConsumerStatefulWidget {
  const WordEditPage.create({super.key, this.addToNotebook}) : word = null;

  const WordEditPage.edit({super.key, required Word this.word})
    : addToNotebook = null;

  final Word? word;

  /// Target normal notebook for a create flow. Null or the virtual default
  /// notebook means "create only".
  final Notebook? addToNotebook;

  bool get isEditing => word != null;

  bool get isAddingToNotebook =>
      addToNotebook != null && !addToNotebook!.isVirtual;

  @override
  ConsumerState<WordEditPage> createState() => _WordEditPageState();
}

class _WordEditPageState extends ConsumerState<WordEditPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _kannjiController;
  late final TextEditingController _kanaController;
  late final TextEditingController _accentController;
  late final TextEditingController _meaningController;
  late final TextEditingController _noteController;
  bool _isSaving = false;
  AppException? _error;
  bool _createSubmitted = false;
  int? _createdWordId;

  bool get _isFormEnabled => !_isSaving && !_createSubmitted;

  @override
  void initState() {
    super.initState();
    final word = widget.word;
    _kannjiController = TextEditingController(text: word?.kannji ?? '');
    _kanaController = TextEditingController(text: word?.kana ?? '');
    _accentController = TextEditingController(
      text: word?.akusennto?.toString() ?? '',
    );
    _meaningController = TextEditingController(text: word?.meaning ?? '');
    _noteController = TextEditingController(text: word?.note ?? '');
  }

  @override
  void dispose() {
    _kannjiController.dispose();
    _kanaController.dispose();
    _accentController.dispose();
    _meaningController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final error = _error;
    final targetNotebook = widget.addToNotebook;
    final infoMessage = widget.isEditing
        ? l10n.wordEditGlobalHint
        : (targetNotebook != null && !targetNotebook.isVirtual)
        ? l10n.wordCreateAndAddHint(targetNotebook.name)
        : l10n.wordCreateGlobalHint;

    return AppBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text(
            widget.isEditing ? l10n.wordEditTitle : l10n.wordCreateTitle,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
          ),
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.sm,
              AppSpacing.lg,
              AppSpacing.xl,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _InfoBanner(message: infoMessage),
                      const SizedBox(height: AppSpacing.md),
                      AppCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            AppTextField(
                              label: l10n.wordKannjiLabel,
                              hint: l10n.wordKannjiHint,
                              prefixIcon: Icons.translate,
                              controller: _kannjiController,
                              enabled: _isFormEnabled,
                              keyboardType: TextInputType.text,
                              textInputAction: TextInputAction.next,
                            ),
                            const SizedBox(height: AppSpacing.md),
                            AppTextField(
                              label: l10n.wordKanaLabel,
                              hint: l10n.wordKanaHint,
                              prefixIcon: Icons.text_fields,
                              controller: _kanaController,
                              enabled: _isFormEnabled,
                              keyboardType: TextInputType.text,
                              textInputAction: TextInputAction.next,
                              validator: (value) {
                                if (value?.trim().isEmpty ?? true) {
                                  return l10n.validationKanaRequired;
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: AppSpacing.md),
                            AppTextField(
                              label: l10n.wordAccentLabel,
                              hint: l10n.wordAccentHint,
                              prefixIcon: Icons.numbers,
                              controller: _accentController,
                              enabled: _isFormEnabled,
                              keyboardType: TextInputType.number,
                              textInputAction: TextInputAction.next,
                              validator: (value) {
                                final text = value?.trim() ?? '';
                                if (text.isEmpty) {
                                  return null;
                                }
                                if (int.tryParse(text) == null) {
                                  return l10n.validationAccentInvalid;
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: AppSpacing.md),
                            AppTextField(
                              label: l10n.wordMeaningLabel,
                              hint: l10n.wordMeaningHint,
                              prefixIcon: Icons.subject_outlined,
                              controller: _meaningController,
                              enabled: _isFormEnabled,
                              keyboardType: TextInputType.text,
                              textInputAction: TextInputAction.next,
                              validator: (value) {
                                if (value?.trim().isEmpty ?? true) {
                                  return l10n.validationMeaningRequired;
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: AppSpacing.md),
                            AppTextField(
                              label: l10n.wordNoteLabel,
                              hint: l10n.wordNoteHint,
                              prefixIcon: Icons.notes_outlined,
                              controller: _noteController,
                              enabled: _isFormEnabled,
                              keyboardType: TextInputType.multiline,
                              textInputAction: TextInputAction.newline,
                              maxLines: 3,
                              minLines: 2,
                            ),
                            if (error != null) ...[
                              const SizedBox(height: AppSpacing.md),
                              _ErrorBanner(
                                message: ErrorMapper.userMessage(error, l10n),
                              ),
                            ],
                            if (_createSubmitted && !_isSaving) ...[
                              const SizedBox(height: AppSpacing.md),
                              _InfoBanner(
                                message: _createdWordId == null
                                    ? l10n.wordCreateLookupPendingHint
                                    : l10n.wordCreatePendingAssociationHint,
                              ),
                            ],
                            const SizedBox(height: AppSpacing.lg),
                            AppButton(
                              label: _createSubmitted
                                  ? l10n.retryAction
                                  : l10n.saveButton,
                              isLoading: _isSaving,
                              onPressed: _isSaving ? null : _save,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _save() async {
    if (!_createSubmitted && !(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    final session = ref.read(authControllerProvider).session;
    if (session == null) {
      return;
    }

    final service = ref.read(wordServiceProvider);
    final accentText = _accentController.text.trim();
    final accent = accentText.isEmpty ? null : int.tryParse(accentText);
    if (accentText.isNotEmpty && accent == null) {
      setState(() {
        _error = const AppException(
          AppErrorType.api,
          message: 'Invalid accent value',
        );
      });
      return;
    }

    setState(() {
      _isSaving = true;
      _error = null;
    });

    try {
      final word = widget.word;
      if (word == null) {
        if (widget.isAddingToNotebook) {
          await _createAndAddToNotebook(
            session: session,
            service: service,
            accent: accent,
          );
        } else {
          await service.create(
            session: session,
            kannji: _kannjiController.text,
            kana: _kanaController.text,
            akusennto: accent,
            meaning: _meaningController.text,
            note: _noteController.text,
          );
        }
      } else {
        await service.update(
          session: session,
          id: word.id,
          kannji: _kannjiController.text,
          kana: _kanaController.text,
          akusennto: accent,
          meaning: _meaningController.text,
          note: _noteController.text,
        );
      }
    } on AppException catch (error) {
      if (!mounted) {
        return;
      }
      if (error.isAuthenticationFailure) {
        await handleAuthFailure(context, ref);
        return;
      }
      if (!mounted) {
        return;
      }
      setState(() {
        _isSaving = false;
        _error = error;
      });
      return;
    } catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _isSaving = false;
        _error = AppException(AppErrorType.unknown, cause: error);
      });
      return;
    }

    if (!mounted) {
      return;
    }
    Navigator.of(context).pop(true);
  }

  Future<void> _createAndAddToNotebook({
    required AuthSession session,
    required WordService service,
    required int? accent,
  }) async {
    final notebook = widget.addToNotebook!;

    if (!_createSubmitted) {
      final createdId = await service.create(
        session: session,
        kannji: _kannjiController.text,
        kana: _kanaController.text,
        akusennto: accent,
        meaning: _meaningController.text,
        note: _noteController.text,
      );
      if (!mounted) {
        return;
      }
      setState(() {
        _createSubmitted = true;
        _createdWordId = createdId;
      });
    }

    if (_createdWordId == null) {
      final resolvedId = await service.findCreatedWordId(
        session: session,
        kannji: _kannjiController.text,
        kana: _kanaController.text,
        akusennto: accent,
        meaning: _meaningController.text,
        note: _noteController.text,
      );
      if (!mounted) {
        return;
      }
      setState(() {
        _createdWordId = resolvedId;
      });
    }

    try {
      await ref
          .read(vocabularyNotebookServiceProvider)
          .addWord(
            session: session,
            wordId: _createdWordId!,
            notebookId: notebook.id,
          );
    } on AppException catch (error) {
      // A retried request can hit an association that already exists. The
      // backend reports that as 1004; for this freshly created word it means
      // the desired end state is already reached.
      if (error.apiCode == ApiErrorCode.invalidParameter) {
        return;
      }
      rethrow;
    }
  }
}

class _InfoBanner extends StatelessWidget {
  const _InfoBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.12)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.info_outline_rounded,
            color: AppColors.primary,
            size: 18,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.errorSurface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        border: Border.all(color: AppColors.errorBorder),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.error_outline_rounded,
            color: AppColors.error,
            size: 18,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                color: AppColors.error,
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

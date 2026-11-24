import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nihongohub_app/l10n/generated/app_localizations.dart';

import '../../../../app/providers.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/errors/error_mapper.dart';
import '../../../../core/widgets/app_background.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/tag_chip.dart';
import '../../../../data/models/notebook/notebook.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../auth/presentation/utils/auth_failure_handler.dart';

/// P6 notebook create/edit page.
///
/// `name` and `note` are user-editable. `tags` are system-maintained and are
/// never editable here; on update the existing tags are preserved.
class NotebookEditPage extends ConsumerStatefulWidget {
  const NotebookEditPage.create({super.key}) : notebook = null;

  const NotebookEditPage.edit({super.key, required Notebook this.notebook});

  final Notebook? notebook;

  bool get isEditing => notebook != null;

  @override
  ConsumerState<NotebookEditPage> createState() => _NotebookEditPageState();
}

class _NotebookEditPageState extends ConsumerState<NotebookEditPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _noteController;
  bool _isSaving = false;
  AppException? _error;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.notebook?.name ?? '');
    _noteController = TextEditingController(text: widget.notebook?.note ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final notebook = widget.notebook;
    final error = _error;

    return AppBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text(
            widget.isEditing
                ? l10n.notebookEditTitle
                : l10n.notebookCreateTitle,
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
                      _InfoBanner(message: l10n.notebookFieldsHint),
                      if (notebook != null) ...[
                        const SizedBox(height: AppSpacing.md),
                        _ReadOnlyTagsInfo(notebook: notebook),
                      ],
                      const SizedBox(height: AppSpacing.md),
                      AppCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            AppTextField(
                              label: l10n.notebookNameLabel,
                              hint: l10n.notebookNameHint,
                              prefixIcon: Icons.drive_file_rename_outline,
                              controller: _nameController,
                              enabled: !_isSaving,
                              keyboardType: TextInputType.text,
                              textInputAction: TextInputAction.next,
                              validator: (value) {
                                if (value?.trim().isEmpty ?? true) {
                                  return l10n.validationNotebookNameRequired;
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: AppSpacing.md),
                            AppTextField(
                              label: l10n.notebookNoteLabel,
                              hint: l10n.notebookNoteHint,
                              prefixIcon: Icons.notes_outlined,
                              controller: _noteController,
                              enabled: !_isSaving,
                              keyboardType: TextInputType.multiline,
                              textInputAction: TextInputAction.newline,
                              maxLines: 4,
                              minLines: 3,
                            ),
                            if (error != null) ...[
                              const SizedBox(height: AppSpacing.md),
                              _ErrorBanner(
                                message: ErrorMapper.userMessage(error, l10n),
                              ),
                            ],
                            const SizedBox(height: AppSpacing.lg),
                            AppButton(
                              label: l10n.saveButton,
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
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    final session = ref.read(authControllerProvider).session;
    if (session == null) {
      return;
    }

    final service = ref.read(vocabularyNotebookServiceProvider);
    final name = _nameController.text;
    final note = _noteController.text;

    setState(() {
      _isSaving = true;
      _error = null;
    });

    try {
      final notebook = widget.notebook;
      if (notebook == null) {
        await service.create(
          session: session,
          name: name,
          note: note,
          tags: const <String>[],
        );
      } else {
        await service.update(
          session: session,
          notebook: notebook,
          name: name,
          note: note,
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
}

class _ReadOnlyTagsInfo extends StatelessWidget {
  const _ReadOnlyTagsInfo({required this.notebook});

  final Notebook notebook;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tags = notebook.tags;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.tagsLabel,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          if (tags.isEmpty)
            Text(
              l10n.notebookNoTagsLabel,
              style: const TextStyle(
                color: AppColors.textTertiary,
                fontSize: 12,
              ),
            )
          else
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: tags.map((tag) => TagChip(label: tag)).toList(),
            ),
        ],
      ),
    );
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

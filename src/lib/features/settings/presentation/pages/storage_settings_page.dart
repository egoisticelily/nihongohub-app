import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nihongohub_app/l10n/generated/app_localizations.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../app/providers.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/utils/date_time_utils.dart';
import '../../../../core/widgets/app_background.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/confirm_dialog.dart';
import '../../../../core/widgets/empty_state_view.dart';
import '../../../../core/widgets/error_state_view.dart';
import '../../../../core/widgets/loading_state_view.dart';
import '../../../../services/diagnostics/error_report_service.dart';

/// Storage settings page: scan local operation logs, show their size, export
/// them through the system share sheet, and delete individual files or all
/// files.
class StorageSettingsPage extends ConsumerStatefulWidget {
  const StorageSettingsPage({super.key});

  @override
  ConsumerState<StorageSettingsPage> createState() =>
      _StorageSettingsPageState();
}

class _StorageSettingsPageState extends ConsumerState<StorageSettingsPage> {
  bool _isLoading = true;
  bool _isExporting = false;
  Object? _error;
  List<AppLogFileInfo> _files = const <AppLogFileInfo>[];
  int _totalBytes = 0;

  @override
  void initState() {
    super.initState();
    Future<void>.microtask(_load);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return AppBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text(
            l10n.storageSettingsTitle,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
          ),
          actions: [
            IconButton(
              onPressed:
                  _isLoading || _isExporting || _error != null || _files.isEmpty
                  ? null
                  : () => _exportFiles(_files),
              tooltip: l10n.storageExportAllAction,
              icon: const Icon(Icons.share_rounded),
            ),
            IconButton(
              onPressed: _isLoading ? null : _load,
              tooltip: l10n.storageRefreshAction,
              icon: const Icon(Icons.refresh_rounded),
            ),
            const SizedBox(width: AppSpacing.sm),
          ],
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
                child: _buildBody(context, l10n),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, AppLocalizations l10n) {
    if (_isLoading) {
      return const SizedBox(height: 320, child: LoadingStateView());
    }

    final error = _error;
    if (error != null) {
      return SizedBox(
        height: 320,
        child: ErrorStateView(message: l10n.storageScanFailed, onRetry: _load),
      );
    }

    if (_files.isEmpty) {
      return EmptyStateView(
        icon: Icons.storage_rounded,
        title: l10n.storageEmptyTitle,
        description: l10n.storageEmptyDescription,
        actionLabel: l10n.storageRefreshAction,
        onAction: _load,
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppCard(
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.sd_storage_outlined,
                  color: AppColors.primary,
                  size: 21,
                ),
              ),
              const SizedBox(width: AppSpacing.sm + 4),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.storageLogsLabel,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l10n.storageTotalSummary(
                        _files.length,
                        _formatBytes(_totalBytes),
                      ),
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: _confirmDeleteAll,
                style: TextButton.styleFrom(foregroundColor: AppColors.error),
                child: Text(l10n.storageDeleteAllAction),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        ..._files.map(
          (file) => Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: AppCard(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.description_outlined,
                    color: AppColors.textTertiary,
                    size: 20,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          file.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          l10n.storageFileMeta(
                            file.sizeLabel,
                            DateTimeUtils.formatLocalDateTime(file.modifiedAt),
                          ),
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: _isExporting
                        ? null
                        : () => _exportFiles(<AppLogFileInfo>[file]),
                    tooltip: l10n.storageExportAction,
                    icon: const Icon(
                      Icons.share_rounded,
                      color: AppColors.primary,
                      size: 20,
                    ),
                  ),
                  IconButton(
                    onPressed: () => _confirmDeleteFile(file),
                    tooltip: l10n.deleteAction,
                    icon: const Icon(
                      Icons.delete_outline_rounded,
                      color: AppColors.error,
                      size: 20,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _load() async {
    if (!mounted) {
      return;
    }
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final service = ref.read(errorReportServiceProvider);
      final files = await service.scanLogFiles();
      if (!mounted) {
        return;
      }
      var total = 0;
      for (final file in files) {
        total += file.sizeBytes;
      }
      setState(() {
        _files = files;
        _totalBytes = total;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _isLoading = false;
        _error = error;
      });
    }
  }

  Future<void> _confirmDeleteFile(AppLogFileInfo file) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showConfirmDialog(
      context: context,
      title: l10n.storageDeleteFileConfirmTitle,
      message: l10n.storageDeleteFileConfirmMessage,
      confirmLabel: l10n.confirmAction,
      cancelLabel: l10n.cancelAction,
      isDestructive: true,
    );
    if (confirmed != true || !mounted) {
      return;
    }
    await _delete(() async {
      await ref.read(errorReportServiceProvider).deleteLogFile(file);
    });
  }

  Future<void> _confirmDeleteAll() async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showConfirmDialog(
      context: context,
      title: l10n.storageDeleteAllConfirmTitle,
      message: l10n.storageDeleteAllConfirmMessage,
      confirmLabel: l10n.confirmAction,
      cancelLabel: l10n.cancelAction,
      isDestructive: true,
    );
    if (confirmed != true || !mounted) {
      return;
    }
    await _delete(
      () => ref.read(errorReportServiceProvider).deleteAllLogFiles(),
    );
  }

  Future<void> _exportFiles(List<AppLogFileInfo> files) async {
    if (_isExporting || files.isEmpty) {
      return;
    }

    final l10n = AppLocalizations.of(context);
    final title = files.length == 1 ? files.single.name : l10n.storageLogsLabel;
    setState(() {
      _isExporting = true;
    });

    try {
      final result = await SharePlus.instance.share(
        ShareParams(
          files: files
              .map((file) => XFile(file.file.path, mimeType: 'text/plain'))
              .toList(),
          subject: title,
          title: title,
        ),
      );
      if (!mounted) {
        return;
      }
      _showMessage(
        result.status == ShareResultStatus.dismissed
            ? l10n.storageExportDismissed
            : l10n.storageExported,
      );
    } catch (_) {
      if (!mounted) {
        return;
      }
      _showMessage(l10n.storageExportFailed);
    } finally {
      if (mounted) {
        setState(() {
          _isExporting = false;
        });
      }
    }
  }

  Future<void> _delete(Future<void> Function() action) async {
    final l10n = AppLocalizations.of(context);
    try {
      await action();
      if (!mounted) {
        return;
      }
      _showMessage(l10n.storageDeleted);
      await _load();
    } catch (_) {
      if (!mounted) {
        return;
      }
      _showMessage(l10n.storageDeleteFailed);
    }
  }

  void _showMessage(String message) {
    final messenger = ScaffoldMessenger.of(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  String _formatBytes(int bytes) {
    if (bytes < 1024) {
      return '$bytes B';
    }
    if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)} KB';
    }
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}

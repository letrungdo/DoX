import 'package:do_x/extensions/context_extensions.dart';
import 'package:do_x/l10n/app_localizations.dart';
import 'package:do_x/services/movie_service.dart';
import 'package:do_x/services/storage_service.dart';
import 'package:do_x/widgets/dialog/app_modal.dart';
import 'package:do_x/widgets/dialog/dialog_action_button.dart';
import 'package:do_x/widgets/surface/app_button.dart';
import 'package:material_ui/material_ui.dart';

/// Big enough to hit comfortably while its shadow still clears the row.
const _actionButtonSize = 38.0;

/// Add / edit / pick the movie server the app talks to.
class MovieServerDialog extends StatefulWidget {
  final VoidCallback onServerChanged;

  const MovieServerDialog({super.key, required this.onServerChanged});

  @override
  State<MovieServerDialog> createState() => _MovieServerDialogState();
}

class _MovieServerDialogState extends State<MovieServerDialog> {
  late List<String> _servers;
  late String? _currentBaseUrl;
  late String? _primaryServer;

  final _urlController = TextEditingController();

  /// Held explicitly rather than left to the field's `autofocus`: autofocus is
  /// only honoured when nothing in the scope holds focus yet, and on a TV
  /// something always does — the button the remote was resting on when it
  /// opened the row. Without this the field appears with the focus still on
  /// that button, two blind presses away, and the user has no way to tell.
  final _urlFocusNode = FocusNode(debugLabel: 'movie-server-url');
  String? _editingUrl;
  bool _isAdding = false;
  bool _isSaving = false;

  /// What is wrong with the address in the field, shown under it.
  String? _urlError;

  @override
  void initState() {
    super.initState();
    _loadServers();
  }

  @override
  void dispose() {
    _urlController.dispose();
    _urlFocusNode.dispose();
    super.dispose();
  }

  /// Shows the URL field and puts the caret in it, whether the row was opened
  /// to add a server or to edit one.
  void _enterInputMode(VoidCallback mutate) {
    setState(() {
      mutate();
      _urlError = null;
    });
    // After the frame that builds the field: it does not exist yet, so its node
    // has nothing to attach to until then.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _urlFocusNode.requestFocus();
    });
  }

  void _loadServers() {
    _servers = movieService.getServers();
    _currentBaseUrl = movieService.baseUrl;
    _primaryServer = movieService.primaryServer;
  }

  void _refreshServers() {
    if (!mounted) return;
    setState(() {
      _loadServers();
    });
  }

  Future<void> _selectServer(String url) async {
    if (_isAdding || _editingUrl != null) return;
    if (url == _currentBaseUrl) return;
    await movieService.updateBaseUrl(url);
    widget.onServerChanged();
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _handleSave() async {
    if (_isSaving) return;
    // `https://` is optional in the field; the service fills it in. What is
    // saved is what the user typed — a server that has moved answers with a
    // redirect, and that is resolved on every launch rather than baked in here.
    if (!movieService.isValidServerUrl(_urlController.text)) {
      setState(() => _urlError = context.l10n.invalidMovieServerUrl);
      _urlFocusNode.requestFocus();
      return;
    }
    final url = movieService.normalizeServerUrl(_urlController.text);

    setState(() => _isSaving = true);
    if (_isAdding) {
      await movieService.updateBaseUrl(url);
    } else if (_editingUrl != null) {
      final isPrimary = movieService.isPrimary(_editingUrl);
      final servers = storageService.getMovieServers();
      final index = servers.indexOf(_editingUrl!);

      if (index != -1) {
        servers[index] = url;
        // The edit can rename a server onto one already in the list.
        await storageService.setMovieServers(servers.toSet().toList());
        if (isPrimary) {
          await storageService.setPrimaryMovieServer(url);
        }
        if (movieService.baseUrl == _editingUrl) {
          await movieService.updateBaseUrl(url);
        }
      }
    }

    if (!mounted) return;
    setState(() {
      _isSaving = false;
      _isAdding = false;
      _editingUrl = null;
      _urlController.clear();
      _loadServers();
    });
    widget.onServerChanged();
  }

  Future<void> _deleteServer(String url) async {
    final l10n = context.l10n;
    final isConfirmed = await showAppConfirmDialog(
      context,
      title: l10n.deleteMovieServer,
      message: l10n.confirmDeleteMovieServer(movieService.getLabelForUrl(url)),
      confirmText: l10n.delete,
      isDestructive: true,
    );
    if (!isConfirmed) return;
    final wasInUse = url == _currentBaseUrl;
    await movieService.deleteServer(url);
    _refreshServers();
    if (wasInUse) widget.onServerChanged();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final isInputMode = _isAdding || _editingUrl != null;

    return AppDialog(
      contentPadding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      titleWidget: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Expanded + ellipsis: a long localized title must not push the
          // add button out of the dialog.
          Expanded(
            child: Text(
              isInputMode
                  ? (_isAdding
                        ? l10n.addMovieServerUrl
                        : l10n.editMovieServerUrl)
                  : l10n.movieServerUrl,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (!isInputMode)
            AppIconButton(
              size: _actionButtonSize,
              iconSize: 20,
              icon: Icons.add_rounded,
              tooltip: l10n.addMovieServerUrl,
              onPressed: () => _enterInputMode(() {
                _isAdding = true;
                _urlController.clear();
              }),
            ),
        ],
      ),
      content: Container(
        width: double.maxFinite,
        constraints: const BoxConstraints(maxHeight: 400),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isInputMode)
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: TextField(
                  controller: _urlController,
                  focusNode: _urlFocusNode,
                  autofocus: true,
                  keyboardType: TextInputType.url,
                  autocorrect: false,
                  onChanged: (_) {
                    if (_urlError != null) setState(() => _urlError = null);
                  },
                  decoration: InputDecoration(
                    hintText: l10n.serverUrlHint,
                    errorText: _urlError,
                    suffixIcon: _isSaving
                        ? const Padding(
                            padding: EdgeInsets.all(14),
                            child: SizedBox.square(
                              dimension: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          )
                        : IconButton(
                            tooltip: l10n.save,
                            icon: const Icon(
                              Icons.check_circle_outline_rounded,
                            ),
                            onPressed: _handleSave,
                          ),
                  ),
                  onSubmitted: (_) => _handleSave(),
                ),
              ),
            Flexible(
              child: _servers.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(20.0),
                        child: Text(l10n.noServersFound),
                      ),
                    )
                  : ListView.separated(
                      shrinkWrap: true,
                      itemCount: _servers.length,
                      separatorBuilder: (_, _) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final url = _servers[index];
                        final isPrimary = url == _primaryServer;
                        final isSelected = url == _currentBaseUrl;
                        final isCurrentlyEditing = url == _editingUrl;

                        return ListTile(
                          enabled: !isInputMode,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 8,
                          ),
                          horizontalTitleGap: 8,
                          leading: Icon(
                            isSelected
                                ? Icons.radio_button_checked_rounded
                                : Icons.radio_button_off_rounded,
                            color: isSelected
                                ? theme.colorScheme.primary
                                : null,
                            size: 22,
                          ),
                          title: Text(
                            movieService.getLabelForUrl(url),
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: isSelected
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                              color: isSelected
                                  ? theme.colorScheme.primary
                                  : null,
                            ),
                          ),
                          subtitle: Text(
                            url,
                            style: TextStyle(
                              fontSize: 12,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          trailing: isInputMode
                              ? (isCurrentlyEditing
                                    ? Icon(
                                        Icons.edit_note_rounded,
                                        color: context.colors.warning,
                                      )
                                    : null)
                              : Row(
                                  mainAxisSize: MainAxisSize.min,
                                  spacing: 8,
                                  children: [
                                    // The primary server cannot be deleted, so
                                    // its row only keeps the edit button.
                                    if (!isPrimary)
                                      AppIconButton(
                                        size: _actionButtonSize,
                                        iconSize: 20,
                                        color: theme.colorScheme.error,
                                        icon: Icons.delete_outline_rounded,
                                        tooltip: l10n.deleteMovieServer,
                                        onPressed: () => _deleteServer(url),
                                      ),
                                    AppIconButton(
                                      size: _actionButtonSize,
                                      iconSize: 20,
                                      icon: Icons.edit_outlined,
                                      tooltip: l10n.editMovieServerUrl,
                                      onPressed: () => _enterInputMode(() {
                                        _editingUrl = url;
                                        _urlController.text = url;
                                        _isAdding = false;
                                      }),
                                    ),
                                  ],
                                ),
                          onTap: () => _selectServer(url),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
      actions: [
        if (isInputMode)
          DialogActionButton(
            text: l10n.cancel,
            kind: DialogActionKind.cancel,
            onPressed: () {
              setState(() {
                _isAdding = false;
                _editingUrl = null;
                _urlController.clear();
              });
            },
          )
        else
          DialogActionButton(
            text: l10n.close,
            kind: DialogActionKind.cancel,
            onPressed: () => Navigator.pop(context),
          ),
        if (isInputMode)
          DialogActionButton(
            text: l10n.save,
            loading: _isSaving,
            onPressed: _handleSave,
          ),
      ],
    );
  }
}

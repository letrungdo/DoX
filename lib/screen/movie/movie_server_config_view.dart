import 'package:do_x/constants/dimens.dart';
import 'package:do_x/extensions/context_extensions.dart';
import 'package:do_x/services/movie_service.dart';
import 'package:do_x/view_model/movie/movie_view_model.dart';
import 'package:do_x/widgets/loading.dart';
import 'package:do_x/widgets/surface/app_button.dart';
import 'package:material_ui/material_ui.dart';

/// What the movie page shows before there is a server to read films from: the
/// address to type, and the button that saves it.
class MovieServerConfigView extends StatefulWidget {
  const MovieServerConfigView({
    super.key,
    required this.vm,
    required this.onUpdated,
  });

  final MovieViewModel vm;

  /// Called once the new server has been read.
  final VoidCallback onUpdated;

  @override
  State<MovieServerConfigView> createState() => _MovieServerConfigViewState();
}

class _MovieServerConfigViewState extends State<MovieServerConfigView> {
  final _controller = TextEditingController(text: movieService.baseUrl ?? '');
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (widget.vm.isFetching) return;
    final l10n = context.l10n;
    if (!movieService.isValidServerUrl(_controller.text)) {
      setState(() => _error = l10n.invalidMovieServerUrl);
      return;
    }

    // `https://` is optional in the field; the service fills it in.
    final url = movieService.normalizeServerUrl(_controller.text);
    final isUpdated = await widget.vm.updateMovieServer(url);
    // Saved, the page swaps this form for the films, and may already have by
    // now — the caller hears about it either way.
    if (isUpdated) {
      widget.onUpdated();
      return;
    }
    if (mounted) setState(() => _error = l10n.updateMovieServerFailed);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = context.theme.colorScheme;
    final isFetching = widget.vm.isFetching;

    // Scrolls, because a landscape phone with its keyboard up has room for
    // little more than the field.
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(Dimens.pagePadding * 2),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: Dimens.dialogMaxWidth),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.link_rounded,
                size: Dimens.emptyStateIconSize,
                color: scheme.primary,
              ),
              const SizedBox(height: 16),
              Text(
                l10n.enterMovieServerUrl,
                textAlign: TextAlign.center,
                style: TextStyle(color: scheme.onSurfaceVariant),
              ),
              const SizedBox(height: 24),
              TextField(
                controller: _controller,
                enabled: !isFetching,
                keyboardType: TextInputType.url,
                autocorrect: false,
                decoration: InputDecoration(
                  hintText: l10n.serverUrlHint,
                  prefixIcon: const Icon(Icons.dns_rounded),
                  errorText: _error,
                ),
                onChanged: (_) {
                  if (_error != null) setState(() => _error = null);
                },
                onSubmitted: (_) => _submit(),
              ),
              const SizedBox(height: 14),
              AppButton(
                onPressed: isFetching ? null : _submit,
                accent: scheme.primary,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 8,
                  children: [
                    if (isFetching)
                      const Loading(size: 18, strokeWidth: 2)
                    else
                      const Icon(Icons.sync_rounded),
                    Text(isFetching ? l10n.syncing : l10n.saveAndSync),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

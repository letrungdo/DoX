import 'package:do_x/model/movie_model.dart';
import 'package:do_x/widgets/surface/app_chip.dart';
import 'package:material_ui/material_ui.dart';

/// The episodes of a series, a page at a time.
///
/// A long-running series has more than a thousand of them. All at once they
/// push the description and the related films dozens of screens down, and
/// every one is a control to build — so past [pageSize] they are split, with a
/// row of ranges above to move between the pages.
class MovieEpisodePicker extends StatefulWidget {
  const MovieEpisodePicker({
    super.key,
    required this.episodes,
    required this.selected,
    required this.onSelected,
  });

  final List<MovieEpisode> episodes;
  final MovieEpisode? selected;
  final ValueChanged<MovieEpisode> onSelected;

  static const pageSize = 50;

  @override
  State<MovieEpisodePicker> createState() => _MovieEpisodePickerState();
}

class _MovieEpisodePickerState extends State<MovieEpisodePicker> {
  static const _pageSize = MovieEpisodePicker.pageSize;

  late int _page = _pageOfSelected() ?? 0;

  final _rangeController = ScrollController();
  final _selectedRangeKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _revealSelectedRange();
  }

  @override
  void dispose() {
    _rangeController.dispose();
    super.dispose();
  }

  /// Brings the open range into its row, which may hold more than fit across.
  ///
  /// Through the row's own position rather than `Scrollable.ensureVisible`:
  /// that one scrolls every list around the chip, and the page would jump down
  /// to the episodes each time a film opens.
  void _revealSelectedRange() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final chip = _selectedRangeKey.currentContext?.findRenderObject();
      if (!mounted || chip == null || !_rangeController.hasClients) return;
      _rangeController.position.ensureVisible(chip, alignment: 0.5);
    });
  }

  /// The page the episode now playing is on; null when it is not in the list.
  int? _pageOfSelected() {
    final slug = widget.selected?.slug;
    final index = widget.episodes.indexWhere((ep) => ep.slug == slug);
    return index < 0 ? null : index ~/ _pageSize;
  }

  @override
  void didUpdateWidget(MovieEpisodePicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Follows the film into the next episode, and starts over on another
    // server's list; any other rebuild leaves the page the viewer turned to.
    if (oldWidget.selected?.slug != widget.selected?.slug ||
        !identical(oldWidget.episodes, widget.episodes)) {
      _page = _pageOfSelected() ?? 0;
      _revealSelectedRange();
    }
  }

  @override
  Widget build(BuildContext context) {
    final episodes = widget.episodes;
    final pageCount = (episodes.length / _pageSize).ceil();
    final visible = episodes.skip(_page * _pageSize).take(_pageSize);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        if (pageCount > 1)
          SingleChildScrollView(
            controller: _rangeController,
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              spacing: 8,
              children: [
                for (var page = 0; page < pageCount; page++)
                  AppChip(
                    key: page == _page ? _selectedRangeKey : null,
                    label: _rangeLabel(page),
                    isSelected: page == _page,
                    fontSize: 12,
                    onTap: () => setState(() => _page = page),
                  ),
              ],
            ),
          ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final episode in visible)
              AppChip(
                label: episode.name,
                isSelected: episode.slug == widget.selected?.slug,
                fontSize: 12,
                onTap: () => widget.onSelected(episode),
              ),
          ],
        ),
      ],
    );
  }

  /// The first and last episode of a page by their own names: a server may
  /// list them newest first, or start from a special.
  String _rangeLabel(int page) {
    final first = page * _pageSize;
    final last = (first + _pageSize).clamp(0, widget.episodes.length) - 1;
    if (first == last) return widget.episodes[first].name;
    return '${widget.episodes[first].name} – ${widget.episodes[last].name}';
  }
}

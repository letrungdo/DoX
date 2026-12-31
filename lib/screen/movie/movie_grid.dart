import 'package:do_x/constants/dimens.dart';
import 'package:do_x/extensions/context_extensions.dart';
import 'package:do_x/model/movie_model.dart';
import 'package:do_x/screen/movie/movie_poster_card.dart';
import 'package:do_x/view_model/movie/movie_view_model.dart';
import 'package:do_x/widgets/loading.dart';
import 'package:do_x/widgets/surface/app_button.dart';
import 'package:do_x/widgets/surface/app_card.dart';
import 'package:do_x/widgets/tv_focus_ride.dart';
import 'package:material_ui/material_ui.dart';

/// The posters of [vm]'s list, with what is going on at the end of it: the
/// next page on its way, or a button for the one that did not arrive.
///
/// The movie page and its search page both draw this, so a film is the same
/// card wherever it was found.
class MovieGridSliver extends StatelessWidget {
  const MovieGridSliver({
    super.key,
    required this.vm,
    required this.onTap,
    this.onLongPress,
    this.selectedIds = const {},
    this.focusNodeAt,
    this.bottomPadding = Dimens.gridBottomPadding,
  });

  final MovieViewModel vm;

  /// Receives the film and its card's rect on screen.
  final void Function(Movie movie, Rect cardRect) onTap;
  final ValueChanged<Movie>? onLongPress;
  final Set<String> selectedIds;

  /// The focus node of the tile at an index, for a page that puts a remote
  /// back on a particular one.
  final FocusNode Function(int index)? focusNodeAt;

  /// Room under the last row, on top of the system's own inset.
  final double bottomPadding;

  /// Placeholder tiles shown while the next page loads.
  static const _loadingTiles = 2;

  /// How far a list is faded while the one that replaces it loads.
  static const _supersededOpacity = 0.4;

  @override
  Widget build(BuildContext context) {
    final movies = vm.movies;
    // One film with a second line gives every card the room for one, so the
    // posters of a row stay the same height.
    final hasSubtitles = movies.any((movie) => movie.alternateTitle != null);

    return SliverPadding(
      padding: EdgeInsets.fromLTRB(
        Dimens.pagePadding,
        8,
        Dimens.pagePadding,
        MediaQuery.paddingOf(context).bottom + bottomPadding,
      ),
      sliver: SliverMainAxisGroup(
        slivers: [
          SliverAnimatedOpacity(
            // The films of the category, or the search, just left: still here
            // so the page does not go blank, but visibly not the answer yet.
            opacity: vm.isLoading ? _supersededOpacity : 1,
            duration: const Duration(milliseconds: 150),
            sliver: SliverGrid.builder(
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: Dimens.moviePosterTileMaxWidth,
                childAspectRatio: Dimens.moviePosterTileAspect,
                crossAxisSpacing: Dimens.moviePosterTileSpacing,
                mainAxisSpacing: Dimens.moviePosterTileSpacing,
              ),
              itemCount: movies.length + (vm.isLoadingMore ? _loadingTiles : 0),
              itemBuilder: (context, index) {
                if (index >= movies.length) {
                  return const AppCard(
                    margin: EdgeInsets.zero,
                    child: Center(child: Loading()),
                  );
                }
                final movie = movies[index];
                final libraryState = vm.libraryStates[movie.id];
                final onLongPress = this.onLongPress;
                return TvFocusRide(
                  child: MoviePosterCard(
                    movie: movie,
                    isWatched: libraryState?.watchedAt != null,
                    isFavorite: libraryState?.isFavorite ?? false,
                    libraryState: libraryState,
                    isSelected: selectedIds.contains(movie.id),
                    reserveSubtitle: hasSubtitles,
                    focusNode: focusNodeAt?.call(index),
                    onTap: (cardRect) => onTap(movie, cardRect),
                    onLongPress: onLongPress == null
                        ? null
                        : () => onLongPress(movie),
                  ),
                );
              },
            ),
          ),
          if (vm.hasLoadMoreError)
            SliverToBoxAdapter(
              child: _LoadMoreError(onRetry: vm.retryLoadMore),
            ),
        ],
      ),
    );
  }
}

/// The end of a list whose next page failed: what happened, and the button
/// that asks for it again.
class _LoadMoreError extends StatelessWidget {
  const _LoadMoreError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.only(top: Dimens.pagePadding),
      child: Column(
        spacing: Dimens.modalItemSpacing,
        children: [
          Text(
            l10n.loadMoreMoviesFailed,
            textAlign: TextAlign.center,
            style: TextStyle(color: context.theme.colorScheme.onSurfaceVariant),
          ),
          AppButton(onPressed: onRetry, child: Text(l10n.retry)),
        ],
      ),
    );
  }
}

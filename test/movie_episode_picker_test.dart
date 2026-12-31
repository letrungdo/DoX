import 'package:do_x/model/movie_model.dart';
import 'package:do_x/screen/movie/movie_episode_picker.dart';
import 'package:do_x/theme/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

List<MovieEpisode> _episodes(int count) => [
  for (var i = 1; i <= count; i++) MovieEpisode(name: '$i', slug: 'tap-$i'),
];

void main() {
  Future<void> pump(
    WidgetTester tester, {
    required List<MovieEpisode> episodes,
    MovieEpisode? selected,
    ValueChanged<MovieEpisode>? onSelected,
  }) {
    return tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: Scaffold(
          body: SingleChildScrollView(
            child: MovieEpisodePicker(
              episodes: episodes,
              selected: selected,
              onSelected: onSelected ?? (_) {},
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('a short series is one list with no ranges', (tester) async {
    final episodes = _episodes(MovieEpisodePicker.pageSize);
    await pump(tester, episodes: episodes, selected: episodes.first);

    expect(find.text('1'), findsOneWidget);
    expect(find.text('50'), findsOneWidget);
    expect(find.textContaining('–'), findsNothing);
  });

  testWidgets('a long one opens on the page of the episode playing', (
    tester,
  ) async {
    final episodes = _episodes(120);
    MovieEpisode? picked;
    await pump(
      tester,
      episodes: episodes,
      selected: episodes[59],
      onSelected: (episode) => picked = episode,
    );

    expect(find.text('1 – 50'), findsOneWidget);
    expect(find.text('51 – 100'), findsOneWidget);
    expect(find.text('101 – 120'), findsOneWidget);
    expect(find.text('60'), findsOneWidget);
    expect(find.text('2'), findsNothing);

    await tester.tap(find.text('1 – 50'));
    await tester.pumpAndSettle();
    expect(find.text('60'), findsNothing);
    await tester.tap(find.text('2'));
    await tester.pumpAndSettle();
    expect(picked?.slug, 'tap-2');
  });

  testWidgets('it follows the film into the next page', (tester) async {
    final episodes = _episodes(120);
    await pump(tester, episodes: episodes, selected: episodes[49]);
    expect(find.text('50'), findsOneWidget);

    await pump(tester, episodes: episodes, selected: episodes[50]);
    expect(find.text('51'), findsOneWidget);
    expect(find.text('50'), findsNothing);
  });

  testWidgets('the open range is in sight however far along it is', (
    tester,
  ) async {
    final episodes = _episodes(1000);
    await pump(tester, episodes: episodes, selected: episodes[979]);
    await tester.pumpAndSettle();

    final range = tester.getRect(find.text('951 – 1000'));
    final screen = tester.getRect(find.byType(Scaffold));
    expect(screen.contains(range.topLeft), isTrue);
    expect(screen.contains(range.bottomRight), isTrue);
  });
}

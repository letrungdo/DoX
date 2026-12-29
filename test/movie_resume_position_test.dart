import 'package:do_x/view_model/movie/movie_detail_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const film = Duration(minutes: 90);

  test('a film left part way through resumes there', () {
    expect(resumePositionFor(1200, film), const Duration(minutes: 20));
  });

  test('a film barely started, or never, starts from the beginning', () {
    expect(resumePositionFor(null, film), isNull);
    expect(resumePositionFor(3, film), isNull);
  });

  test('a film watched to the end starts over', () {
    expect(resumePositionFor(film.inSeconds, film), isNull);
    expect(resumePositionFor(film.inSeconds - 10, film), isNull);
  });
}

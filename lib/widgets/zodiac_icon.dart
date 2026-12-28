import 'package:do_x/gen/assets.gen.dart';
import 'package:do_x/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// The twelve Vietnamese zodiac animals, in chi order (0 = Tý). Names are l10n
/// select keys of `lunarZodiacName`.
enum Zodiac {
  rat,
  buffalo,
  tiger,
  cat,
  dragon,
  snake,
  horse,
  goat,
  monkey,
  rooster,
  dog,
  pig;

  static Zodiac ofChi(int chi) => values[chi % 12];

  SvgGenImage get image => switch (this) {
    rat => Assets.images.zodiacRat,
    buffalo => Assets.images.zodiacBuffalo,
    tiger => Assets.images.zodiacTiger,
    cat => Assets.images.zodiacCat,
    dragon => Assets.images.zodiacDragon,
    snake => Assets.images.zodiacSnake,
    horse => Assets.images.zodiacHorse,
    goat => Assets.images.zodiacGoat,
    monkey => Assets.images.zodiacMonkey,
    rooster => Assets.images.zodiacRooster,
    dog => Assets.images.zodiacDog,
    pig => Assets.images.zodiacPig,
  };
}

/// Zodiac animal of an earthly branch, announced by its localized name.
class ZodiacIcon extends StatelessWidget {
  const ZodiacIcon({super.key, required this.chi, required this.size});

  /// 0 = Tý.
  final int chi;
  final double size;

  @override
  Widget build(BuildContext context) {
    final zodiac = Zodiac.ofChi(chi);
    return zodiac.image.svg(
      width: size,
      height: size,
      semanticsLabel: AppLocalizations.of(context).lunarZodiacName(zodiac.name),
    );
  }
}

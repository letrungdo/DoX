import 'package:dio/dio.dart';
import 'package:do_x/constants/enum/overlay_type.dart';
import 'package:do_x/constants/overlay_style.dart';
import 'package:do_x/extensions/color_extensions.dart';
import 'package:do_x/model/weather_data.dart';
import 'package:do_x/services/location_service.dart';
import 'package:do_x/services/weather_service.dart';
import 'package:do_x/utils/logger.dart';
import 'package:do_x/view_model/core/core_view_model.dart';
import 'package:do_x/widgets/dialog/app_modal.dart';
import 'package:do_x/widgets/dialog/dialog_action_button.dart';
import 'package:flex_color_picker/flex_color_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

mixin MyLifeOverlays on CoreViewModel {
  late final LocationService _locationService;
  late final WeatherService _weatherService;

  @override
  void initState() {
    _locationService = context.read<LocationService>();
    _weatherService = context.read<WeatherService>();
    super.initState();
  }

  String? _currentLocation;
  String? get currentLocation => _currentLocation;

  CurrentWeather? _weatherData;
  CurrentWeather? get weatherData => _weatherData;

  CancelToken? _cancelTokenWeather;

  String? _reviewCaption;
  String get reviewCaption => _reviewCaption ?? "";
  double _reviewRating = 0;
  double get reviewRating => _reviewRating;

  String? _caption;
  String get caption => _caption ?? "";

  DateTime? _currentTime;
  DateTime? get currentTime => _currentTime;

  int _overlayIndex = 0;
  int get overlayIndex => _overlayIndex;

  /// With no background color picked the caption sits on a blurred surface,
  /// so it starts - and resets - at the light text the moment API expects.
  Color overlayTextColor = OverlayStyle.text;
  Color? overlayBgColor;

  void setOverlayIndex(int index) async {
    _overlayIndex = index;
    switch (OverlayType.options[index]) {
      case OverlayType.time:
        _currentTime = DateTime.now();
        break;
      case OverlayType.location:
        _getLocation();
        break;
      case OverlayType.weather:
        _getWeather();
        break;
      default:
        break;
    }
    notifyListenersSafe();
  }

  void onCaptionChanged(String value) {
    _caption = value;
    notifyListenersSafe();
  }

  void setReviewRating(double rating) {
    _reviewRating = rating;
    notifyListenersSafe();
  }

  void onReviewCaptionChanged(String value) {
    _reviewCaption = value;
    notifyListenersSafe();
  }

  void clearOverlayInput() {
    _reviewCaption = null;
    _reviewRating = 0;
    _caption = null;
    // The carousel is rebuilt on its first page for the next photo, without
    // reporting it.
    _overlayIndex = 0;
  }

  void _getLocation() async {
    try {
      final position = await _locationService.getCurrentPosition();
      if (position == null) throw "can't get position";
      _currentLocation = await _locationService.getLocationName(position);
      notifyListenersSafe();
    } catch (e) {
      logger.e(e.toString());
    }
  }

  void _getWeather() async {
    _cancelTokenWeather?.cancel();
    _cancelTokenWeather = CancelToken();
    final position = await _locationService.getCurrentPosition();
    final result = await _weatherService.getCurrentWeather(
      latitude: position?.latitude, //
      longitude: position?.longitude,
      timezone: await _locationService.getCurrentTimeZone(),
      cancelToken: _cancelTokenWeather,
    );
    if (result.isError) {
      showAppError(
        // ignore: use_build_context_synchronously
        context,
        result.error,
        onRetry: () => _getWeather(),
      );
    }
    _weatherData = result.data?.current;
    notifyListenersSafe();
  }

  // Define custom colors. The 'guide' color values are from
  // https://material.io/design/color/the-color-system.html#color-theme-creation
  static const Color guidePrimary = Color(0xFF6200EE);
  static const Color guidePrimaryVariant = Color(0xFF3700B3);
  static const Color guideSecondary = Color(0xFF03DAC6);
  static const Color guideSecondaryVariant = Color(0xFF018786);
  static const Color guideError = Color(0xFFB00020);
  static const Color guideErrorDark = Color(0xFFCF6679);
  static const Color blueBlues = Color(0xFF174378);

  // Make a custom ColorSwatch to name map from the above custom colors.
  final Map<ColorSwatch<Object>, String>
  colorsNameMap = <ColorSwatch<Object>, String>{
    ColorTools.createPrimarySwatch(guidePrimary): 'Guide Purple',
    ColorTools.createPrimarySwatch(guidePrimaryVariant): 'Guide Purple Variant',
    ColorTools.createAccentSwatch(guideSecondary): 'Guide Teal',
    ColorTools.createAccentSwatch(guideSecondaryVariant): 'Guide Teal Variant',
    ColorTools.createPrimarySwatch(guideError): 'Guide Error',
    ColorTools.createPrimarySwatch(guideErrorDark): 'Guide Error Dark',
    ColorTools.createPrimarySwatch(blueBlues): 'Blue blues',
  };

  Future<bool> colorPickerDialog() async {
    Color tempColor = overlayBgColor ?? Colors.pink;

    final result = await showAppModal<bool>(
      context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AppDialog(
          contentPadding: EdgeInsets.zero,
          content: SingleChildScrollView(
            child: ColorPicker(
              color: tempColor,
              onColorChanged: (Color color) {
                tempColor = color;
              },
              width: 40,
              height: 40,
              borderRadius: 4,
              spacing: 5,
              runSpacing: 5,
              wheelDiameter: 155,
              heading: Text(
                'Select color',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              subheading: Text(
                'Select color shade',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              wheelSubheading: Text(
                'Selected color and its shades',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              copyPasteBehavior: const ColorPickerCopyPasteBehavior(
                longPressMenu: true,
              ),
              materialNameTextStyle: Theme.of(context).textTheme.bodySmall,
              colorNameTextStyle: Theme.of(context).textTheme.bodySmall,
              colorCodeTextStyle: Theme.of(context).textTheme.bodySmall,
              pickersEnabled: const <ColorPickerType, bool>{
                ColorPickerType.both: false,
                ColorPickerType.primary: true,
                ColorPickerType.accent: true,
                ColorPickerType.bw: false,
                ColorPickerType.custom: true,
                ColorPickerType.wheel: true,
              },
              customColorSwatchesAndNames: colorsNameMap,
            ),
          ),
          // Three buttons: an equal share of this dialog's width would squeeze
          // the labels, so they keep their own width here.
          expandActions: false,
          actions: <Widget>[
            DialogActionButton(
              text: 'Reset',
              kind: DialogActionKind.destructiveOutline,
              onPressed: () {
                overlayBgColor = null;
                overlayTextColor = OverlayStyle.text;
                notifyListeners();
                Navigator.of(context).pop(true);
              },
            ),
            DialogActionButton(
              text: 'Cancel',
              kind: DialogActionKind.cancel,
              onPressed: () {
                Navigator.of(context).pop(false);
              },
            ),
            DialogActionButton(
              text: 'OK',
              onPressed: () {
                // A color straight off the wheel is often one neither black nor
                // white text survives, so the pair is settled together.
                final readable = tempColor.readablePair();
                overlayBgColor = readable.background;
                overlayTextColor = readable.foreground;
                notifyListeners();
                Navigator.of(context).pop(true);
              },
            ),
          ],
        );
      },
    );

    return result ?? false;
  }
}

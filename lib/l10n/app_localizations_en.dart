// ignore_for_file: deprecated_member_use
// Use app_localization_delegates.dart for MaterialApp localization delegates.

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get ok => 'OK';

  @override
  String get cancel => 'Cancel';

  @override
  String get logout => 'Logout';

  @override
  String get login => 'Login';

  @override
  String get close => 'Close';

  @override
  String get priceOpen => 'Open';

  @override
  String get priceHigh => 'High';

  @override
  String get priceLow => 'Low';

  @override
  String get priceClose => 'Close';

  @override
  String get high52Week => '52W High';

  @override
  String get low52Week => '52W Low';

  @override
  String get priceRef => 'Prev close';

  @override
  String get changeYear => '1Y change';

  @override
  String get marketCap => 'Market cap';

  @override
  String get volume24h => '24h volume';

  @override
  String get tradeVolume => 'Volume';

  @override
  String get tradeValue => 'Turnover';

  @override
  String get retry => 'Retry';

  @override
  String get error => 'Error';

  @override
  String get crop => 'Crop';

  @override
  String get addMessage => 'Add a message';

  @override
  String get writeReview => 'Write a review…';

  @override
  String get pleaseLoginAgain => 'Please log in again!';

  @override
  String get sessionExpired => 'Session expired';

  @override
  String get anErrorOccurred => 'An error occurred.';

  @override
  String get meSystemMaintenance => 'System maintenance!';

  @override
  String get meRequestTimeout => 'Request timeout!';

  @override
  String get meNetworkError => 'Lost connect internet';

  @override
  String get videoTooLargeTitle => 'Video too large';

  @override
  String videoTooLargeMessage(String size) {
    return 'The compressed video is still ${size}MB, over My Life\'s 6MB limit.\n\nReduce quality to 480p, or go back and shorten the video?';
  }

  @override
  String get shortenVideo => 'Shorten it';

  @override
  String get reduceTo480p => 'Reduce to 480p';

  @override
  String get videoStillTooLargeAt480p =>
      'Still over 6MB at 480p — please shorten the video :(';

  @override
  String get settings => 'Settings';

  @override
  String get language => 'Language';

  @override
  String get vietnamese => 'Vietnamese';

  @override
  String get english => 'English';

  @override
  String get menu => 'Menu';

  @override
  String get electricity => 'Electricity';

  @override
  String get electricityTitle => 'Electricity management';

  @override
  String get pageLayout => 'Tabs & menu';

  @override
  String get menuTabAlwaysPinned => 'The Menu tab is always shown.';

  @override
  String get pageLayoutTvHint =>
      'Press OK on a page to pick it up, move it with up and down, then press OK again to drop it.';

  @override
  String get bottomTabs => 'Bottom tabs';

  @override
  String get moveToMenu => 'Move to menu';

  @override
  String get moveToBottomTabs => 'Move to bottom tabs';

  @override
  String get noPagesHere => 'Nothing here yet.';

  @override
  String maxTabsReached(int count) {
    return 'The bottom bar holds up to $count pages.';
  }

  @override
  String get electricReminder => 'Monthly electricity reminder';

  @override
  String get electricNotificationTitle => 'Electricity bill time ⚡';

  @override
  String get electricNotificationBody =>
      'Check last month\'s power usage and bill in the app!';

  @override
  String get electricLoginTitle => 'Sign in to CPC customer care';

  @override
  String get username => 'Username';

  @override
  String get password => 'Password';

  @override
  String get customerCode => 'Customer code';

  @override
  String get meterId => 'Meter ID';

  @override
  String get electricUsage => 'Power consumption';

  @override
  String get today => 'Today';

  @override
  String get yesterday => 'Yesterday';

  @override
  String get thisMonth => 'This month';

  @override
  String get lastMonth => 'Last month';

  @override
  String get latestMeterReading => 'Latest reading';

  @override
  String get spiderReadings => 'RF-SPIDER readings';

  @override
  String get dailyUsage => 'Daily consumption';

  @override
  String get seriesThisYear => 'This year';

  @override
  String get seriesLastYear => 'Same period last year';

  @override
  String get addAccount => 'Add account';

  @override
  String get savedAccounts => 'Saved accounts';

  @override
  String forgetAccountConfirm(String name) {
    return 'Remove the saved account $name? You will need to type the password again next time.';
  }

  @override
  String removeAccountConfirm(String name) {
    return 'Sign $name out of the app?';
  }

  @override
  String get billingHistory => 'Billing history';

  @override
  String monthLabel(String month, String year) {
    return '$month/$year';
  }

  @override
  String monthOnlyLabel(String month) {
    return 'Month $month';
  }

  @override
  String sameMonthLastYear(String value) {
    return 'Same month last year: $value';
  }

  @override
  String get mergedTab => 'Combined';

  @override
  String get mergedTabSubtitle => 'Meters of one customer';

  @override
  String get mergedSavingsTitle => 'Saved by splitting the meters';

  @override
  String get mergedSavingsTotal => 'Total saved';

  @override
  String get mergedSingleMeterCost => 'On one household meter';

  @override
  String get mergedActualCost => 'Actually paid';

  @override
  String get mergedAveragePerMonth => 'Average per month';

  @override
  String mergedMonthsCounted(String count) {
    return '$count months with both meters';
  }

  @override
  String mergedMeters(String count) {
    return '$count meters under the same customer name';
  }

  @override
  String get mergedMonthlyTitle => 'Combined bill by month';

  @override
  String get mergedSavingsLabel => 'Saved';

  @override
  String mergedSplitLabel(String residential, String other) {
    return 'Household $residential · Other $other';
  }

  @override
  String get mergedNeedsBothMeters =>
      'Sign in to both a household and a non-household account to compare.';

  @override
  String get mergedNoOverlap => 'No month has a bill from both meters yet.';

  @override
  String get mergedNoGroups =>
      'No customer here holds more than one meter. This tab only adds up meters under the same customer name.';

  @override
  String get mergedEstimateNote =>
      'Estimated with the progressive household tariff (one allowance), calibrated against the same month\'s real household bill.';

  @override
  String get news => 'News';

  @override
  String get chicken => 'Chicken';

  @override
  String get myLife => 'My Life';

  @override
  String get lunar => 'Lunar';

  @override
  String get lunarTab => 'Calendar';

  @override
  String get lunarCalendar => 'Lunar calendar';

  @override
  String get lunarToday => 'Today';

  @override
  String get lunarSolarDate => 'Solar';

  @override
  String get lunarLeapMonth => 'leap';

  @override
  String get lunarDayOfWeek => 'Day';

  @override
  String get lunarCanChiMonth => 'Month';

  @override
  String get lunarGoodDay => 'Auspicious day';

  @override
  String get lunarBadDay => 'Inauspicious day';

  @override
  String get lunarSolarTerm => 'Solar term';

  @override
  String get lunarNextSolarTerm => 'Next solar term';

  @override
  String get lunarTide => 'Tide';

  @override
  String get lunarGoodHours => 'Good hours';

  @override
  String lunarWeekNumber(int week) {
    return 'Week $week';
  }

  @override
  String lunarYearOf(String name) {
    return 'Year of $name';
  }

  @override
  String lunarFullDate(int day, int month, String leap) {
    return 'Day $day, month $month$leap';
  }

  @override
  String lunarMonthOf(int month, String leap) {
    return 'Month $month$leap';
  }

  @override
  String get lunarOfficer => 'Day officer';

  @override
  String get lunarShouldDo => 'Good for';

  @override
  String get lunarShouldAvoid => 'Avoid';

  @override
  String get lunarConflictAge => 'Conflicting sign';

  @override
  String get lunarHarmoniousAges => 'Harmonious signs';

  @override
  String get lunarTamNuong => 'Tam Nuong (unlucky)';

  @override
  String get lunarNguyetKy => 'Nguyet Ky (unlucky)';

  @override
  String get lunarFolkNote =>
      'From the 12 day officers of the old almanac; stars and birth year are not considered. For reference only.';

  @override
  String lunarUnluckyDayNote(String name) {
    return '$name: by custom no major undertaking starts on this day, even under a good officer.';
  }

  @override
  String get lunarDayOff => 'Day off';

  @override
  String get lunarUpcoming => 'Upcoming holidays';

  @override
  String lunarInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'In $days days',
      one: 'Tomorrow',
      zero: 'Today',
    );
    return '$_temp0';
  }

  @override
  String lunarTideName(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'spring': 'Spring tide',
      'neap': 'Neap tide',
      'medium': 'Moderate tide',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String lunarZodiacName(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'rat': 'Rat',
      'buffalo': 'Buffalo',
      'tiger': 'Tiger',
      'cat': 'Cat',
      'dragon': 'Dragon',
      'snake': 'Snake',
      'horse': 'Horse',
      'goat': 'Goat',
      'monkey': 'Monkey',
      'rooster': 'Rooster',
      'dog': 'Dog',
      'pig': 'Pig',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String lunarOfficerName(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'kien': 'Kiến (Establish)',
      'tru': 'Trừ (Remove)',
      'man': 'Mãn (Full)',
      'binh': 'Bình (Balance)',
      'dinh': 'Định (Stable)',
      'chap': 'Chấp (Hold)',
      'pha': 'Phá (Break)',
      'nguy': 'Nguy (Danger)',
      'thanh': 'Thành (Success)',
      'thu': 'Thu (Receive)',
      'khai': 'Khai (Open)',
      'be': 'Bế (Close)',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String lunarActivityName(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'wedding': 'weddings',
      'opening': 'opening a business',
      'construction': 'breaking ground',
      'travel': 'travel',
      'contract': 'signing contracts',
      'moving': 'moving house',
      'newJob': 'starting a new job',
      'study': 'starting studies',
      'wealth': 'seeking wealth',
      'worship': 'worship',
      'medical': 'medical treatment',
      'demolition': 'demolition',
      'harvest': 'harvesting, collecting debts',
      'storing': 'storing goods',
      'planting': 'planting',
      'reconcile': 'reconciliation',
      'cleaning': 'cleaning',
      'filling': 'filling and embanking',
      'burial': 'burials',
      'lawsuit': 'lawsuits, disputes',
      'risky': 'risky ventures',
      'repair': 'repairs',
      'hunting': 'hunting, fishing',
      'bed': 'setting up a bed',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String lunarHolidayName(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'newYear': 'New Year’s Day',
      'studentsDay': 'Vietnamese Students’ Day',
      'partyFounding': 'Communist Party Foundation Day',
      'valentine': 'Valentine’s Day',
      'doctorsDay': 'Vietnamese Doctors’ Day',
      'womensDay': 'International Women’s Day',
      'happinessDay': 'International Day of Happiness',
      'youthUnion': 'Youth Union Foundation Day',
      'bookDay': 'Vietnam Book Day',
      'reunification': 'Reunification Day',
      'labourDay': 'Labour Day',
      'dienBienPhu': 'Dien Bien Phu Victory Day',
      'pioneers': 'Young Pioneers Foundation Day',
      'hoChiMinhBirthday': 'Ho Chi Minh’s Birthday',
      'childrensDay': 'Children’s Day',
      'pressDay': 'Vietnam Press Day',
      'familyDay': 'Vietnamese Family Day',
      'warInvalids': 'War Invalids and Martyrs’ Day',
      'tradeUnion': 'Trade Union Foundation Day',
      'augustRevolution': 'August Revolution Day',
      'nationalDay': 'National Day',
      'capitalLiberation': 'Capital Liberation Day',
      'entrepreneursDay': 'Vietnamese Entrepreneurs’ Day',
      'vietnameseWomensDay': 'Vietnamese Women’s Day',
      'halloween': 'Halloween',
      'lawDay': 'Vietnam Law Day',
      'teachersDay': 'Vietnamese Teachers’ Day',
      'cultureDay': 'Vietnamese Culture Day',
      'nationalResistance': 'National Resistance Day',
      'armyDay': 'People’s Army Foundation Day',
      'christmasEve': 'Christmas Eve',
      'christmas': 'Christmas Day',
      'tetEve': 'Lunar New Year’s Eve',
      'tet1': 'Lunar New Year (Day 1)',
      'tet2': 'Lunar New Year (Day 2)',
      'tet3': 'Lunar New Year (Day 3)',
      'nguyenTieu': 'First Full Moon Festival',
      'hanThuc': 'Cold Food Festival',
      'hungKings': 'Hung Kings’ Commemoration Day',
      'buddhaBirthday': 'Buddha’s Birthday',
      'doanNgo': 'Doan Ngo Festival',
      'thatTich': 'That Tich Festival',
      'vuLan': 'Vu Lan Festival',
      'midAutumn': 'Mid-Autumn Festival',
      'kitchenGods': 'Kitchen Gods’ Day',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String lunarYearFrom(String name, String date) {
    return '$name from $date';
  }

  @override
  String lunarYearLine(String name) {
    return 'Lunar year of $name';
  }

  @override
  String lunarDayOf(String name) {
    return '$name day';
  }

  @override
  String get lunarFirstHour => 'Hour';

  @override
  String get tideStation => 'Tide station';

  @override
  String get tideChangeStation => 'Tap to change station';

  @override
  String tideNearestStation(int km) {
    return 'Nearest you, $km km away';
  }

  @override
  String get tideUseMyLocation => 'Use my location';

  @override
  String get tideLocationUnavailable =>
      'Couldn’t get your location. Check that location is on and allowed, or pick a station.';

  @override
  String get tideTooFar =>
      'You are too far from the Vietnamese coast. Pick a station instead.';

  @override
  String get tideHigh => 'High tide';

  @override
  String get tideLow => 'Low tide';

  @override
  String tideRising(String height, String time) {
    return 'Rising, now $height · high at $time';
  }

  @override
  String tideFalling(String height, String time) {
    return 'Falling, now $height · low at $time';
  }

  @override
  String get tideRange => 'Daily range';

  @override
  String get tideNextPeak => 'Next strong tide';

  @override
  String get tideNote =>
      'Astronomical prediction in Vietnam time, without wind or storm surge. Tides run later up rivers. For reference, not for navigation. Data: TICON-4, Open-Meteo, Copernicus Marine (CC BY 4.0).';

  @override
  String get rebootRouter => 'Reboot Router';

  @override
  String get about => 'About';

  @override
  String get loginDoX => 'Login Do X';

  @override
  String get logoutDoX => 'Logout Do X';

  @override
  String get vaccinationNotifications => 'Vaccination schedule notifications';

  @override
  String get editSaleRound => 'Edit sale';

  @override
  String get lunarDatePickerTitle => 'Pick a date (Lunar)';

  @override
  String get lunarShort => 'Lunar';

  @override
  String get solarShort => 'Solar';

  @override
  String get chickenLunarCalendarDesc =>
      'Show chicken dates on the lunar calendar';

  @override
  String get notificationPermissionDenied =>
      'Unable to update the notification schedule. Please check notification permission in the device settings.';

  @override
  String vaccinationNotificationTitle(String vaccination) {
    return 'Vaccination: $vaccination';
  }

  @override
  String vaccinationNotificationBody(String batch) {
    return 'Batch $batch is due for vaccination today.';
  }

  @override
  String get confirmLogout => 'Confirm Logout';

  @override
  String get confirmLogoutMessage => 'Are you sure you want to log out?';

  @override
  String get themeMode => 'Theme Mode';

  @override
  String get light => 'Light';

  @override
  String get dark => 'Dark';

  @override
  String get system => 'System';

  @override
  String get wifiManagement => 'Wifi Management';

  @override
  String get wifiShort => 'Wifi';

  @override
  String get fengShuiCompass => 'Feng shui compass';

  @override
  String get compass => 'Compass';

  @override
  String get fengShuiHouseFacing => 'House facing';

  @override
  String get fengShuiSitting => 'Sitting (back)';

  @override
  String get fengShuiTrigram => 'Trigram';

  @override
  String get fengShuiElement => 'Element';

  @override
  String get fengShuiMountain => 'Mountain';

  @override
  String get fengShuiCalibrateHint =>
      'Move the phone in a figure-8 to calibrate, and keep it away from metal or magnets.';

  @override
  String get fengShuiNoSensor => 'This device has no compass sensor.';

  @override
  String get fengShuiHoldFlat =>
      'Hold the phone flat, top edge pointing toward the house facing.';

  @override
  String get lanSpeed => 'LAN Speed';

  @override
  String get internetSpeed => 'Internet Speed';

  @override
  String get routerIpAddress => 'Router IP Address';

  @override
  String get adminPassword => 'Admin Password';

  @override
  String get rebootRouterXiaomi => 'Reboot Router Xiaomi';

  @override
  String get startSpeedTest => 'Start Speed Test';

  @override
  String get testing => 'Testing…';

  @override
  String speedMbps(String speed) {
    return '$speed Mbps';
  }

  @override
  String get marketPicker => 'Choose markets';

  @override
  String marketSelected(int count) {
    return '$count selected';
  }

  @override
  String get marketEmpty => 'No market selected yet.';

  @override
  String get selectAll => 'Select all';

  @override
  String get unselectAll => 'Clear all';

  @override
  String get marketGroupCommodity => 'Commodities';

  @override
  String get marketGroupCrypto => 'Crypto';

  @override
  String get marketGroupVnIndex => 'Vietnam indices';

  @override
  String get marketGroupWorldIndex => 'World indices';

  @override
  String get marketGroupUsStock => 'US stocks';

  @override
  String get goldPrice => 'Gold Price';

  @override
  String get exchangeRate => 'Exchange rate';

  @override
  String get market => 'Market';

  @override
  String get stormAlert => 'Storm alert';

  @override
  String get stormAdvice => 'What to do';

  @override
  String get stormSeverityWatch => 'Watch';

  @override
  String get stormSeverityWarning => 'Warning';

  @override
  String get stormSeverityEmergency => 'Emergency';

  @override
  String get goldNews => 'Gold price drivers';

  @override
  String get goldNewsEmpty => 'No digest for today yet.';

  @override
  String get goldNewsSources => 'Sources';

  @override
  String newsDetails(int count) {
    return 'Details ($count)';
  }

  @override
  String get newsCollapse => 'Collapse';

  @override
  String newsUpdatedAt(String time) {
    return 'Compiled $time';
  }

  @override
  String get trendUp => 'Trending up';

  @override
  String get trendDown => 'Trending down';

  @override
  String get trendNeutral => 'Sideways';

  @override
  String get index => 'Index';

  @override
  String get buy => 'Buy';

  @override
  String get sell => 'Sell';

  @override
  String get chickenManagement => 'Chicken Management';

  @override
  String get chickenSharing => 'Share chicken data';

  @override
  String get chickenSharingDescription =>
      'People you add can view all chicken data, but cannot add, edit, or delete anything.';

  @override
  String get shareWithEmail => 'Share with email';

  @override
  String get shareAction => 'Share';

  @override
  String get sharedWith => 'People with access';

  @override
  String get notSharedYet => 'Not shared with anyone yet.';

  @override
  String get shareAccessAdded => 'Read-only access granted.';

  @override
  String get shareAccessAddedEmailSent =>
      'Read-only access granted and notification email sent.';

  @override
  String get shareAccessAddedEmailFailed =>
      'Read-only access granted, but the notification email could not be sent.';

  @override
  String get shareEmailNotRegistered =>
      'No Do X account uses that email yet — ask them to sign up first.';

  @override
  String get shareEmailIsYourself =>
      'That is your own email — the data is already yours.';

  @override
  String shareAccessFailed(String error) {
    return 'Could not share: $error';
  }

  @override
  String get revokeAccess => 'Revoke access';

  @override
  String get revokeAccessFailed => 'Could not revoke access. Please try again.';

  @override
  String get marketNoChartData => 'No chart data for this timeframe.';

  @override
  String get electricLoginRejected => 'Wrong username or password.';

  @override
  String get viewChickenDataFrom => 'View chicken data from';

  @override
  String get myChickenData => 'My data';

  @override
  String sharedReadOnly(String email) {
    return 'Viewing $email · Read only';
  }

  @override
  String get readOnly => 'Read only';

  @override
  String get sellRoosterMeat => 'Sell rooster / meat';

  @override
  String get profitStatistics => 'Profit statistics';

  @override
  String get commonExpenses => 'Common expenses';

  @override
  String get exportData => 'Export data (JSON)';

  @override
  String get exportDataSubtitle => 'A file you can import back later.';

  @override
  String get exportDataSuccess => 'Chicken data exported.';

  @override
  String exportFileFailed(String error) {
    return 'Could not export the data: $error';
  }

  @override
  String get importData => 'Import data (JSON)';

  @override
  String get noBatchesYet => 'No batches yet. Press + to add.';

  @override
  String get yearPrefix => 'Year';

  @override
  String get yearLabel => 'Year';

  @override
  String get selectYear => 'Select year';

  @override
  String get all => 'All';

  @override
  String saleCount(int count) {
    return '$count sales';
  }

  @override
  String noBatchesInYear(int year) {
    return 'No chicken batches in $year.';
  }

  @override
  String get noCommonExpenses => 'No common expenses yet.';

  @override
  String noCommonExpensesInYear(int year) {
    return 'No common expenses in $year.';
  }

  @override
  String get addFirstExpense => 'Add the first expense';

  @override
  String get addCommonExpense => 'Add common expense';

  @override
  String get editCommonExpense => 'Edit common expense';

  @override
  String get update => 'Update';

  @override
  String get save => 'Save';

  @override
  String get expenseType => 'Expense type';

  @override
  String get amountLabel => 'Amount';

  @override
  String get noteLabel => 'Note';

  @override
  String get expenseDate => 'Expense date';

  @override
  String saveCommonExpenseFailed(String error) {
    return 'Could not save expense: $error';
  }

  @override
  String get delete => 'Delete';

  @override
  String get deleteCommonExpense => 'Delete expense';

  @override
  String confirmDeleteCommonExpense(String date, String amount) {
    return 'Delete the expense dated $date ($amount)?';
  }

  @override
  String deleteCommonExpenseFailed(String error) {
    return 'Could not delete expense: $error';
  }

  @override
  String get expenseFeed => 'Feed';

  @override
  String get expenseMedicine => 'Medicine / vaccine';

  @override
  String get expenseElectricity => 'Heating electricity';

  @override
  String get expenseWater => 'Water';

  @override
  String get expenseOther => 'Other';

  @override
  String newUpdateAvailable(String version) {
    return 'New update available v$version';
  }

  @override
  String get later => 'Later';

  @override
  String get appUpdate => 'App Update';

  @override
  String get downloadingUpdate => 'Downloading update…';

  @override
  String get downloadComplete => 'Download complete, opening installer…';

  @override
  String get preparing => 'Preparing…';

  @override
  String get resumeDownload => 'Resume download';

  @override
  String get downloadErrorGeneric =>
      'Could not download update. Please check your internet connection.';

  @override
  String get downloadErrorTimeout => 'Connection timeout. Please try again.';

  @override
  String get downloadErrorNotFound => 'Update file not found on server.';

  @override
  String downloadingUpdateVersion(String version) {
    return 'Downloading update v$version';
  }

  @override
  String updateReadyToInstall(String version) {
    return 'Update v$version ready';
  }

  @override
  String get install => 'Install';

  @override
  String get add => 'Add';

  @override
  String get confirm => 'Confirm';

  @override
  String get pleaseWait => 'Please wait…';

  @override
  String get deleteAllChickenData => 'Delete all chicken data';

  @override
  String statusWaitingHatch(String date) {
    return 'Hatching - $date';
  }

  @override
  String get statusSoldOut => 'Sold out';

  @override
  String statusDaysOld(int days) {
    return '$days days old';
  }

  @override
  String statusMonthsOld(int months) {
    return '$months months old';
  }

  @override
  String statusMonthsDaysOld(int months, int days) {
    return '${months}mo ${days}d old';
  }

  @override
  String chickenQuantity(int count) {
    return '$count chickens';
  }

  @override
  String soldOfTotal(int sold, int total) {
    return 'Sold $sold/$total';
  }

  @override
  String hatchedOnDate(String date) {
    return 'Hatched $date';
  }

  @override
  String soldOnDate(String date) {
    return 'Sold $date';
  }

  @override
  String get badgeRevenue => 'Revenue';

  @override
  String get badgeExpense => 'Expense';

  @override
  String get badgeProfit => 'Profit';

  @override
  String importedRecords(int count, String file) {
    return 'Imported $count records from $file.';
  }

  @override
  String importFileFailed(String error) {
    return 'Import failed: $error';
  }

  @override
  String get importingData => 'Importing data';

  @override
  String get confirmDeleteAllChickenData => 'Delete all chicken data?';

  @override
  String get deleteData => 'Delete data';

  @override
  String get deleteAllChickenDataWarning =>
      'All batches, revenue and expenses of the current account will be permanently deleted. This action cannot be undone.';

  @override
  String get confirmPasswordToDelete =>
      'Enter your password to confirm the deletion.';

  @override
  String get passwordRequired => 'Enter your password.';

  @override
  String get passwordIncorrect => 'That password is not correct.';

  @override
  String get deletingData => 'Deleting data';

  @override
  String get noDataToDelete => 'No data to delete.';

  @override
  String deletedAllData(int count) {
    return 'Deleted all data ($count main records).';
  }

  @override
  String deleteDataFailed(String error) {
    return 'Delete failed: $error';
  }

  @override
  String get addNewBatch => 'Add new batch';

  @override
  String get batchName => 'Batch name';

  @override
  String get batchNameHint => 'e.g. Flock 31';

  @override
  String batchNamePrefill(int number) {
    return 'Flock $number';
  }

  @override
  String get eggQuantity => 'Number of eggs/chicks';

  @override
  String get incubationDate => 'Incubation date';

  @override
  String get hatchDate => 'Hatch date';

  @override
  String get expectedHatchDateLabel => 'Expected hatch date';

  @override
  String get batchDetailTitle => 'Batch details';

  @override
  String get batchNotFound => 'Batch not found.';

  @override
  String get deleteThisBatch => 'Delete this batch';

  @override
  String get initialQuantity => 'Quantity';

  @override
  String get deadQuantityLabel => 'Dead quantity';

  @override
  String deadQuantityValue(int count) {
    return '$count dead';
  }

  @override
  String get keptQuantityLabel => 'Kept for raising';

  @override
  String keptQuantityValue(int count) {
    return '$count kept';
  }

  @override
  String get totalSoldLabel => 'Total sold';

  @override
  String soldQuantityValue(int count) {
    return '$count sold';
  }

  @override
  String get soldRemainingLabel => 'Sold / remaining';

  @override
  String get remainingLabel => 'Remaining';

  @override
  String soldRemainingValue(int sold, int remaining) {
    return '$sold / $remaining';
  }

  @override
  String get incubationDay => 'Incubation date';

  @override
  String get expectedHatch => 'Expected hatch';

  @override
  String get actualHatchDateLabel => 'Actual hatch date';

  @override
  String get ageLabel => 'Age';

  @override
  String daysCount(int days) {
    return '$days days';
  }

  @override
  String get statusLabel => 'Status';

  @override
  String notHatchedYet(int days) {
    return 'Not hatched ($days days left)';
  }

  @override
  String get vaccinationSchedule => 'Vaccination schedule';

  @override
  String dateValue(String date) {
    return 'Date: $date';
  }

  @override
  String expensesSectionTitle(String amount) {
    return 'Expenses (Total: $amount)';
  }

  @override
  String get expensesTitle => 'Expenses';

  @override
  String get noExpensesYet => 'No expenses yet.';

  @override
  String get saleAndProfit => 'Sales & Profit';

  @override
  String get notSoldHint =>
      'Not sold yet. A batch can be sold in multiple rounds.';

  @override
  String get suggestedPrice => 'Suggested price';

  @override
  String pricePerChicken(String amount) {
    return '$amount/chicken';
  }

  @override
  String get chickenSale => 'Chicken sale';

  @override
  String get soldLabel => 'Sold';

  @override
  String soldAndRemaining(int sold, int remaining) {
    return '$sold sold, $remaining remaining';
  }

  @override
  String get totalRevenueLabel => 'Total revenue';

  @override
  String get totalExpensesLabel => 'Total expenses';

  @override
  String get profitUpper => 'PROFIT';

  @override
  String get recordNewSale => 'Record new sale';

  @override
  String get deleteSaleRound => 'Delete sale';

  @override
  String confirmDeleteSaleRound(String date, String amount) {
    return 'Delete the sale on $date ($amount)?';
  }

  @override
  String get addExpense => 'Add expense';

  @override
  String get editExpense => 'Edit expense';

  @override
  String get deleteExpense => 'Delete expense';

  @override
  String confirmDeleteExpense(String label, String amount) {
    return 'Delete the expense $label ($amount)?';
  }

  @override
  String get recordSale => 'Record sale';

  @override
  String get quantityLabel => 'Quantity';

  @override
  String get pricePerUnit => 'Price each';

  @override
  String get totalAutoCalculated => 'Total received (auto)';

  @override
  String priceSuggestion(String price) {
    return 'Suggested $price/chicken';
  }

  @override
  String priceSuggestionBasis(int count, int age) {
    return 'From $count past sales around day $age';
  }

  @override
  String priceSuggestionBasisAll(int count, String min, String max) {
    return 'From all $count past sales ($min - $max)';
  }

  @override
  String get saleNoteHint => 'Note (sold to whom…)';

  @override
  String get saleDate => 'Sale date';

  @override
  String get deleteBatch => 'Delete batch';

  @override
  String confirmDeleteBatch(String name) {
    return 'Are you sure you want to delete batch \'$name\'? This action cannot be undone.';
  }

  @override
  String get editBatchInfo => 'Edit batch info';

  @override
  String get fightingChicken => 'Fighting rooster';

  @override
  String get meatChicken => 'Meat chicken';

  @override
  String get noCockSalesData => 'No sales data yet';

  @override
  String get noMatchingSales => 'No matching sales.';

  @override
  String noSalesInYear(int year) {
    return 'No sales in $year.';
  }

  @override
  String get enterFirstSale => 'Record your first sale';

  @override
  String get editSale => 'Edit sale';

  @override
  String get enterCockSale => 'Record chicken sale';

  @override
  String get soldMeatChickenNote => 'Meat chicken sale';

  @override
  String get soldFightingChickenNote => 'Fighting rooster sale';

  @override
  String saveFailed(String error) {
    return 'Save failed: $error';
  }

  @override
  String get fightingChickenFull => 'Fighting rooster';

  @override
  String get salePrice => 'Sale price';

  @override
  String get cockSaleNoteHint => 'Note (which chicken, condition…)';

  @override
  String get deleteSaleRecord => 'Delete sale';

  @override
  String confirmDeleteSaleRecord(String date, String amount) {
    return 'Delete the sale on $date ($amount)?';
  }

  @override
  String deleteFailed(String error) {
    return 'Delete failed: $error';
  }

  @override
  String get byMonth => 'Monthly';

  @override
  String get byYear => 'Yearly';

  @override
  String noDataInYear(int year) {
    return 'No data in $year.';
  }

  @override
  String get monthPrefix => 'Month';

  @override
  String get noStatsData => 'No statistics yet.';

  @override
  String get batchRevenue => 'Chick revenue';

  @override
  String get cockRevenue => 'Fighting rooster revenue';

  @override
  String get meatRevenue => 'Meat chicken revenue';

  @override
  String get profitLabel => 'Profit';

  @override
  String get profitMargin => 'Profit margin';

  @override
  String get revenueVsExpense => 'Revenue vs expense';

  @override
  String get revenueBreakdown => 'Revenue breakdown';

  @override
  String get monthlyDetails => 'Monthly breakdown';

  @override
  String get yearlyDetails => 'Yearly breakdown';

  @override
  String get averagePerMonth => 'Avg / month';

  @override
  String get averagePerYear => 'Avg / year';

  @override
  String get bestMonth => 'Best month';

  @override
  String get bestYear => 'Best year';

  @override
  String get allYearsLabel => 'All years';

  @override
  String monthShort(int month) {
    return 'M$month';
  }

  @override
  String activeMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count months with data',
      one: '1 month with data',
    );
    return '$_temp0';
  }

  @override
  String activeYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count years with data',
      one: '1 year with data',
    );
    return '$_temp0';
  }

  @override
  String get errorEnterAmount => 'Please enter an amount';

  @override
  String get errorEnterQuantity => 'Please enter a quantity';

  @override
  String errorQuantityExceedsRemaining(int remaining) {
    return 'Only $remaining chickens left to sell';
  }

  @override
  String get errorEnterBatchName => 'Please enter a batch name';

  @override
  String get errorEnterIncubationOrHatchDate =>
      'Pick either the incubation or the hatch date';

  @override
  String get revenue => 'Revenue';

  @override
  String get totalLabel => 'Total';

  @override
  String get sellGrownChicken => 'Sell grown chickens';

  @override
  String get tabReboot => 'Reboot';

  @override
  String get tabDevices => 'Devices';

  @override
  String get tabSpeed => 'Speed';

  @override
  String get processing => 'Processing…';

  @override
  String get rebootSuccessStartSpeedTest =>
      'Reboot successful, starting speed test';

  @override
  String get connectionSpeedTest => 'Check connection speed';

  @override
  String get selectInternetServer => 'Select internet test server';

  @override
  String get serverLabel => 'Server';

  @override
  String ttfbMs(int ms) {
    return 'TTFB: ${ms}ms';
  }

  @override
  String get stopLabel => 'STOP';

  @override
  String get stopSpeedTest => 'Stop';

  @override
  String get deviceConfig => 'Device configuration';

  @override
  String get adminPasswordHelper =>
      'Login password for the router admin page (MiWiFi)';

  @override
  String get progressTitle => 'Progress:';

  @override
  String routerNoResponse(int seconds) {
    return 'Still no response from the router (${seconds}s)…';
  }

  @override
  String get reconnectingEstimate => 'Reconnecting… (Estimated ~90 seconds)';

  @override
  String get skipWaiting => 'Skip waiting';

  @override
  String get skipWaitingNote =>
      'Note: If the router changed IP or the light turned green, you can skip this step.';

  @override
  String get errorLabel => 'Error!';

  @override
  String get successLabel => 'Success!';

  @override
  String get consoleLog => 'Detailed log (Console Log)';

  @override
  String get speedAnalysisLanWeak =>
      'LAN connection is very weak. Check the network cable or the distance to the repeater.';

  @override
  String get speedAnalysisInternetSlow =>
      'LAN connection is good, but the Internet is slow. The issue may be from the ISP or the main router.';

  @override
  String get speedAnalysisPerfect => 'The network is working perfectly!';

  @override
  String get speedAnalysisStable => 'Network speed is stable.';

  @override
  String get localNetworkDevices => 'Local network devices';

  @override
  String get activeDevices => 'Active devices';

  @override
  String scanningAddresses(int scanned, int total) {
    return 'Scanning $scanned/$total addresses';
  }

  @override
  String devicesDetected(int count) {
    return '$count devices detected';
  }

  @override
  String get rescan => 'Rescan';

  @override
  String get noDevicesFound =>
      'No devices found. Make sure your phone is connected to Wi-Fi and scan again.';

  @override
  String get deviceScanHint =>
      'Results include devices that respond on common network ports. Devices blocking connections may not appear.';

  @override
  String get thisDevice => 'This device';

  @override
  String thisDeviceNamed(String name) {
    return '$name (This device)';
  }

  @override
  String get routerLabel => 'Router';

  @override
  String get networkDevice => 'Network device';

  @override
  String macLabel(String mac) {
    return 'MAC: $mac';
  }

  @override
  String portsLabel(String ports) {
    return 'Ports: $ports';
  }

  @override
  String dataAsOf(String time) {
    return 'Data from $time — couldn\'t refresh';
  }

  @override
  String pendingChanges(int count) {
    return '$count changes waiting to sync — saved on this device';
  }

  @override
  String syncingChanges(int count) {
    return 'Syncing $count changes…';
  }

  @override
  String changesDiscarded(int count) {
    return '$count changes could not be synced and were dropped';
  }

  @override
  String get refreshFailedNoData => 'Couldn\'t load data';

  @override
  String get lowPriceWarningTitle => 'Double-check the price';

  @override
  String lowPriceWarningMessage(String price) {
    return '$price looks unusually low. Did you miss a zero?';
  }

  @override
  String get badgeNew => 'New';

  @override
  String get badgeUpdated => 'Edited';

  @override
  String get lowPriceWarningEdit => 'Fix the price';

  @override
  String get lowPriceWarningSaveAnyway => 'Save anyway';

  @override
  String get movie => 'Movies';

  @override
  String get movieTab => 'Movie Tab';

  @override
  String movieCountStatus(int count, String total) {
    return 'Loaded: $count/$total';
  }

  @override
  String get searchMoviesPlaceholder => 'Search movies, actors…';

  @override
  String get noMoviesFound => 'No movies found';

  @override
  String get loadMoviesFailed => 'Could not load movie library.';

  @override
  String get loadMoreMoviesFailed => 'Could not load more movies.';

  @override
  String get changeMovieServer => 'Change server';

  @override
  String get deleteMovieServer => 'Delete server';

  @override
  String confirmDeleteMovieServer(String name) {
    return 'Remove \'$name\' from the server list?';
  }

  @override
  String get clearFilters => 'Clear filters';

  @override
  String get clearSearch => 'Clear search';

  @override
  String get invalidMovieServerUrl => 'Invalid Movie Server URL.';

  @override
  String get movieServerUrlUpdated => 'Movie Server URL updated.';

  @override
  String get updateMovieServerFailed => 'Could not update movie server.';

  @override
  String get movieServerUrl => 'Movie Server URL';

  @override
  String get addMovieServerUrl => 'Add Movie Server URL';

  @override
  String get editMovieServerUrl => 'Edit Movie Server URL';

  @override
  String get noServersFound => 'No servers found';

  @override
  String get serverUrlHint => 'example.com';

  @override
  String get serverUrlHelperText =>
      'Label and categories will be synced automatically.';

  @override
  String get saveAndSync => 'Save & sync';

  @override
  String get noWatchedMovies => 'No watched movies yet.';

  @override
  String get noFavoriteMovies => 'No favorite movies yet.';

  @override
  String get watchedMovies => 'Watched movies';

  @override
  String get favoriteMovies => 'Favorite movies';

  @override
  String get minimize => 'Minimize';

  @override
  String get scrollToTop => 'Scroll to top';

  @override
  String get noCategoriesConfigured => 'No categories configured.';

  @override
  String get enterMovieServerUrl =>
      'Enter Movie Server URL to load categories.';

  @override
  String get syncing => 'Syncing…';

  @override
  String get vietsub => 'Vietsub';

  @override
  String get updateFavoriteFailed => 'Could not update favorite.';

  @override
  String get videoStreamError => 'Video stream connection error.';

  @override
  String serverNotResponding(int index) {
    return 'Server $index not responding.';
  }

  @override
  String get removeFromFavorites => 'Remove from favorites';

  @override
  String get addToFavorites => 'Add to favorites';

  @override
  String serverName(String name) {
    return 'Server $name';
  }

  @override
  String get relatedMovies => 'Related movies';

  @override
  String get categoryNew => 'New Updates';

  @override
  String get categorySingle => 'Feature Films';

  @override
  String get categorySeries => 'TV Series';

  @override
  String get categoryAnime => 'Animation';

  @override
  String get categoryTVShow => 'TV Shows';

  @override
  String get loadStream => 'Load stream';

  @override
  String get resolutionQuality => 'Resolution quality';

  @override
  String get volume => 'Volume';

  @override
  String get playbackSpeed => 'Playback speed';

  @override
  String get unlockRotation => 'Unlock rotation';

  @override
  String get lockRotation => 'Lock rotation';

  @override
  String get zoomToFill => 'Fill screen';

  @override
  String get zoomToFit => 'Fit screen';

  @override
  String get episodeLabel => 'Episodes';

  @override
  String get episodeFull => 'Full';

  @override
  String get episodeDefaultName => 'Episode';

  @override
  String get unmute => 'Unmute';

  @override
  String get mute => 'Mute';

  @override
  String get previousEpisode => 'Previous episode';

  @override
  String get nextEpisode => 'Next episode';

  @override
  String get removeFromHistory => 'Remove from history';

  @override
  String confirmRemoveFromHistory(String title) {
    return 'Remove \'$title\' from your watched history?';
  }

  @override
  String confirmRemoveSelectedFromHistory(int count) {
    return 'Remove $count selected movies from your watched history?';
  }

  @override
  String selectedCountTitle(int count) {
    return '$count selected';
  }

  @override
  String get selectMovies => 'Select movies';

  @override
  String get playFromStart => 'Play from start';

  @override
  String get directorLabel => 'Director';

  @override
  String get actorsLabel => 'Cast';

  @override
  String get countryLabel => 'Country';

  @override
  String get genreLabel => 'Genre';

  @override
  String get accountTitle => 'Account';

  @override
  String get accountSectionSecurity => 'Security';

  @override
  String get accountSectionDanger => 'Danger zone';

  @override
  String get accountEmailVerified => 'Email verified';

  @override
  String get accountEmailUnverified => 'Email not verified';

  @override
  String get accountMemberSince => 'Member since';

  @override
  String get accountLastSignIn => 'Last sign-in';

  @override
  String get resendConfirmationEmail => 'Resend confirmation email';

  @override
  String get confirmationEmailSent =>
      'Confirmation email sent — check your inbox.';

  @override
  String get changePassword => 'Change password';

  @override
  String get changePasswordSubtitle =>
      'Use a password you don\'t use anywhere else.';

  @override
  String get currentPassword => 'Current password';

  @override
  String get newPassword => 'New password';

  @override
  String get confirmPassword => 'Confirm password';

  @override
  String get passwordTooShort => 'Password must be at least 6 characters.';

  @override
  String get passwordMismatch => 'The two passwords don\'t match.';

  @override
  String get passwordUpdated => 'Your password has been updated.';

  @override
  String get passwordSameAsOld =>
      'The new password has to differ from the current one.';

  @override
  String get updatePassword => 'Update password';

  @override
  String get setNewPassword => 'Set a new password';

  @override
  String get setNewPasswordMessage =>
      'Choose the new password for your Do X account.';

  @override
  String get deleteAccount => 'Delete account';

  @override
  String get deleteAccountSubtitle =>
      'Permanently remove your account and all of its data.';

  @override
  String get deleteAccountWarning =>
      'Your account and every batch, sale, expense and watch record tied to it will be deleted for good. This cannot be undone.';

  @override
  String get deleteAccountPasswordPrompt => 'Enter your password to confirm.';

  @override
  String get accountDeleted => 'Your account has been deleted.';

  @override
  String get signUp => 'Sign up';

  @override
  String get noAccountSignUp => 'No account yet? Sign up';

  @override
  String get haveAccountSignIn => 'Already have an account? Sign in';

  @override
  String get forgotPassword => 'Forgot password?';

  @override
  String forgotPasswordSent(String email) {
    return 'We sent a reset link to $email.';
  }

  @override
  String signUpCheckEmail(String email) {
    return 'Almost there — open the link we sent to $email to activate your account.';
  }

  @override
  String get emailRequired => 'Please enter your email.';

  @override
  String get emailInvalid => 'That email address doesn\'t look right.';

  @override
  String get authInvalidCredentials => 'Wrong email or password.';

  @override
  String get authEmailNotConfirmed =>
      'This email isn\'t confirmed yet. Open the activation link we sent you.';

  @override
  String get authUserAlreadyExists =>
      'That email is already registered — sign in instead.';

  @override
  String get authWeakPassword =>
      'That password is too weak. Use at least 6 characters.';

  @override
  String get authRateLimited =>
      'Too many attempts. Try again in a few minutes.';

  @override
  String get authUnknownError => 'Something went wrong. Please try again.';

  @override
  String get emailLabel => 'Email';

  @override
  String get passwordLabel => 'Password';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get verifyCodeTitle => 'Enter your code';

  @override
  String verifyCodeMessage(String email) {
    return 'Type the code we emailed to $email. It expires in an hour.';
  }

  @override
  String get verifyCodeLabel => 'Verification code';

  @override
  String get verifyCodeRequired => 'Please enter the code from the email.';

  @override
  String get verifyCodeAction => 'Confirm';

  @override
  String get enterCodeInstead => 'Enter the code from the email';

  @override
  String get resendCode => 'Send a new code';

  @override
  String get codeSent => 'A new code is on its way.';

  @override
  String get authOtpExpired =>
      'That code has expired or was already used. Ask for a new one.';

  @override
  String get changeAvatar => 'Change picture';

  @override
  String get chooseFromGallery => 'Choose from gallery';

  @override
  String get takePhoto => 'Take a photo';

  @override
  String get removeAvatar => 'Remove picture';

  @override
  String get avatarUpdated => 'Your picture has been updated.';

  @override
  String get avatarRemoved => 'Your picture has been removed.';

  @override
  String get avatarUploadFailed =>
      'Couldn\'t upload that picture. Please try again.';

  @override
  String resumePlayback(String time) {
    return 'Resume from $time';
  }

  @override
  String get imageEditor => 'Image editor';

  @override
  String get imageEditorEmptyMessage =>
      'Crop it, straighten it, grade it, filter it, draw on it.';

  @override
  String get imageOpenFailed => 'Couldn\'t open that picture. Try another one.';

  @override
  String get imageEditFailed => 'Couldn\'t apply that edit. Please try again.';

  @override
  String get imageSaved => 'Your picture has been saved.';

  @override
  String get imageSaveFailed =>
      'Couldn\'t save that picture. Please try again.';

  @override
  String get undo => 'Undo';

  @override
  String get more => 'More';

  @override
  String get rotate => 'Rotate';

  @override
  String get adjust => 'Colour';

  @override
  String get filters => 'Filters';

  @override
  String get brightness => 'Brightness';

  @override
  String get contrast => 'Contrast';

  @override
  String get saturation => 'Saturation';

  @override
  String get resetSliders => 'Reset sliders';

  @override
  String get resetEdits => 'Reset edits';

  @override
  String get resetEditsMessage =>
      'This puts the picture back the way it was when you picked it.';

  @override
  String get cropFree => 'Free';

  @override
  String get rotateLeft => 'Rotate left';

  @override
  String get rotateRight => 'Rotate right';

  @override
  String get flipHorizontal => 'Flip horizontally';

  @override
  String get flipVertical => 'Flip vertically';

  @override
  String get filterNone => 'Original';

  @override
  String get filterMono => 'Mono';

  @override
  String get filterSepia => 'Sepia';

  @override
  String get filterCool => 'Cool';

  @override
  String get filterWarm => 'Warm';

  @override
  String get filterVintage => 'Vintage';

  @override
  String get imageEditorTab => 'Photo';

  @override
  String get draw => 'Draw';

  @override
  String get brushSize => 'Brush size';

  @override
  String get apply => 'Apply';

  @override
  String get imageEditorEmptyTitle => 'Start with a photo';

  @override
  String get discardDrawing => 'Discard the drawing?';

  @override
  String get discardDrawingMessage =>
      'The strokes you haven\'t applied yet will be lost.';

  @override
  String get discard => 'Discard';

  @override
  String get customColor => 'Custom colour';

  @override
  String get selectColor => 'Pick a colour';

  @override
  String get selectColorShade => 'Pick a shade';

  @override
  String get selectedColorShades => 'The colour and its shades';

  @override
  String get pickColorFromPhoto => 'Pick a colour from the photo';

  @override
  String get pickColorFromPhotoHint =>
      'Touch the photo and drag to find the colour, then lift.';

  @override
  String get asset => 'Assets';

  @override
  String get assetTitle => 'Asset Management';

  @override
  String get assetSavings => 'Savings';

  @override
  String get assetInvestments => 'Crypto';

  @override
  String get assetGold => 'Gold';

  @override
  String get assetSummary => 'Asset Summary';

  @override
  String get assetTotal => 'Total Assets';

  @override
  String get assetInterest => 'Interest';

  @override
  String get assetProfitLoss => 'Profit/Loss';

  @override
  String get assetAdd => 'Add Asset';

  @override
  String get assetDeleteConfirm => 'Delete this asset record?';

  @override
  String get assetBankName => 'Bank name';

  @override
  String get assetAmount => 'Amount';

  @override
  String get assetInterestRate => 'Interest rate';

  @override
  String get assetStartDate => 'Start date';

  @override
  String get assetBuyDate => 'Buy date';

  @override
  String get assetSymbol => 'Coin';

  @override
  String get assetCoinPick => 'Pick a coin';

  @override
  String get assetCoinSearchHint => 'Search by ticker or name';

  @override
  String get assetCoinLoadFailed => 'Could not load the coin list';

  @override
  String get assetQuantity => 'Quantity';

  @override
  String get assetQuantityTael => 'Quantity (tael)';

  @override
  String get assetUnitTael => 'tael';

  @override
  String get assetBuyPriceUsd => 'Buy price (USDT)';

  @override
  String get assetBuyFxRate => 'Rate when bought';

  @override
  String get assetBuyFxRateHint => 'VND per USDT';

  @override
  String get assetUsdtFixedPrice =>
      'USDT is always worth 1 USDT; the gain comes from the rate.';

  @override
  String assetValueInVnd(String amount) {
    return '≈ $amount';
  }

  @override
  String assetEstimatedReturn(
    String yearAmount,
    String yearPercent,
    String monthAmount,
    String monthPercent,
  ) {
    return '≈ $yearAmount/yr ($yearPercent) · $monthAmount/mo ($monthPercent)';
  }

  @override
  String get searchNoResult => 'No matches';

  @override
  String get assetGoldEmpty => 'No gold recorded yet.';

  @override
  String get assetSavingEmpty => 'No deposits recorded yet.';

  @override
  String get assetBankPick => 'Pick a bank';

  @override
  String get assetBankSearchHint => 'Search by name or code';

  @override
  String get assetBankLoadFailed => 'Could not load the bank list';

  @override
  String assetRatePerYear(String rate) {
    return '$rate%/yr';
  }

  @override
  String assetPerMonth(String amount) {
    return '≈ $amount/mo';
  }

  @override
  String assetMaturedOn(String date) {
    return 'Matured $date';
  }

  @override
  String get assetInvestmentEmpty => 'No coins recorded yet.';

  @override
  String get assetLoadFailed => 'Could not load your assets';

  @override
  String get assetSaveFailed => 'Could not save the change';

  @override
  String get assetBuyPrice => 'Buy price';

  @override
  String get assetGoldType => 'Gold type';

  @override
  String get assetErrorRequired => 'This field is required';

  @override
  String get assetErrorInvalidAmount => 'Please enter a valid amount';

  @override
  String get assetErrorInvalidRate => 'Please enter a valid interest rate';

  @override
  String get assetErrorInvalidQuantity => 'Please enter a valid quantity';

  @override
  String get assetErrorInvalidPrice => 'Please enter a valid price';

  @override
  String get assetAverageAnnualReturn => 'Average return per year';

  @override
  String get assetAverageAnnualReturnHint =>
      'Weighted by what each holding cost, across all three classes';

  @override
  String assetPerYear(String amount) {
    return '≈ $amount/yr';
  }

  @override
  String get assetCostBasis => 'Cost basis';

  @override
  String get assetCurrentValue => 'Current value';

  @override
  String get assetAllocation => 'Allocation';

  @override
  String assetShareOfPortfolio(String percent) {
    return '$percent% of portfolio';
  }

  @override
  String assetHoldingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count holdings',
      one: '1 holding',
    );
    return '$_temp0';
  }

  @override
  String get assetAvgMonthlyInterest => 'Avg interest/mo';

  @override
  String get assetYearlyInterest => 'Savings interest/yr';

  @override
  String get assetMaturedSavings => 'Matured deposits';

  @override
  String get assetNextMaturity => 'Next maturity';

  @override
  String assetDaysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days left',
      one: '1 day left',
    );
    return '$_temp0';
  }

  @override
  String get assetPerformance => 'Per-holding performance';

  @override
  String get assetBestPerformer => 'Best';

  @override
  String get assetWorstPerformer => 'Weakest';

  @override
  String get assetNotAvailable => 'Not yet';

  @override
  String get assetNote => 'Note';

  @override
  String get assetSellPrice => 'Sell price';

  @override
  String get assetSellPriceUsd => 'Sell price (USDT)';

  @override
  String get assetUsdRate => 'USDT/VND rate';

  @override
  String get assetSellPriceMarket => 'Market price';

  @override
  String get assetSellPriceEntered => 'Entered';

  @override
  String get assetSellPriceNoQuote =>
      'No market price yet, using the buy price';

  @override
  String get assetSellPriceEdit => 'Edit the sell price';

  @override
  String get assetSellPriceReset => 'Use the market price again';

  @override
  String assetSellPriceOf(String name) {
    return 'Sell price · $name';
  }

  @override
  String get assetYearAll => 'All';

  @override
  String assetYearEmpty(String year) {
    return 'Nothing recorded in $year.';
  }

  @override
  String get tabRepeater => 'Repeater';

  @override
  String get repeaterConnect => 'Log in to router';

  @override
  String get repeaterReload => 'Reload';

  @override
  String get repeaterNeedsLogin =>
      'Log in to the router to see which Wi-Fi it is repeating from.';

  @override
  String get repeaterCurrentUpstream => 'Repeating from';

  @override
  String get repeaterNotRepeating => 'This router is not in repeater mode.';

  @override
  String get repeaterOwnSsid => 'Broadcasting as';

  @override
  String repeaterSignalPercent(int percent) {
    return 'Signal $percent%';
  }

  @override
  String get repeaterScan => 'Scan nearby Wi-Fi';

  @override
  String get repeaterScanning => 'Scanning…';

  @override
  String get repeaterNearbyTitle => 'Nearby Wi-Fi';

  @override
  String get repeaterNearbyEmpty => 'The router found no Wi-Fi nearby.';

  @override
  String repeaterChannel(int channel) {
    return 'Ch. $channel';
  }

  @override
  String get repeaterOpenNetwork => 'No password';

  @override
  String get repeaterPickTitle => 'Repeat from this Wi-Fi?';

  @override
  String get repeaterWifiPassword => 'Wi-Fi password';

  @override
  String get repeaterApplyConfirm => 'Switch';

  @override
  String get repeaterApplyWarning =>
      'The router restarts its network to apply this, so the connection drops for about 30 seconds and its IP address usually changes. A wrong password leaves the router without an uplink.';

  @override
  String get repeaterPasswordRequired => 'Enter the password of this Wi-Fi';

  @override
  String repeaterApplied(String ssid) {
    return 'Now repeating from “$ssid”.';
  }

  @override
  String repeaterAppliedIp(String ip) {
    return 'New router address: $ip';
  }

  @override
  String get repeaterApplyDropped =>
      'Command sent, then the connection dropped — the router is applying it. Wait about 30 seconds and reconnect.';

  @override
  String get routerErrorUnreachable =>
      'Cannot reach the router. Check the IP address and that you are on its network.';

  @override
  String get routerErrorAuth => 'Wrong router admin password.';

  @override
  String get routerErrorMalformed =>
      'The router answered with unexpected data.';

  @override
  String get routerErrorRejected => 'The router rejected the request.';

  @override
  String get repeaterLive => 'Live';

  @override
  String get repeaterSignalStale => 'Cannot read the signal — retrying…';

  @override
  String get repeaterAutoScan => 'Rescan every 20s';

  @override
  String get tvChannels => 'TV Channels';

  @override
  String get tvTab => 'TV';

  @override
  String get tvSearchHint => 'Search channel';

  @override
  String get tvNoChannels => 'No channels available right now.';

  @override
  String get tvNoResults => 'No channel matches this search.';

  @override
  String get tvLoadFailed =>
      'Could not load the channel list. Check your connection and try again.';

  @override
  String get tvSearchAllGroups => 'Search every category';

  @override
  String get tvPlaybackFailed =>
      'This channel could not be played. It may be off air or restricted to another region.';

  @override
  String get tvGeoBlocked => 'Only available inside its own country';

  @override
  String get tvCountry => 'Country';

  @override
  String tvChannelCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count channels',
      one: '1 channel',
    );
    return '$_temp0';
  }

  @override
  String get tvCountryHint => 'Search country';

  @override
  String get tvNotAllDay => 'Does not broadcast 24/7';

  @override
  String get tvGroupOther => 'Other';

  @override
  String get tvCategoryAnimation => 'Animation';

  @override
  String get tvCategoryAuto => 'Auto';

  @override
  String get tvCategoryBusiness => 'Business';

  @override
  String get tvCategoryClassic => 'Classic';

  @override
  String get tvCategoryComedy => 'Comedy';

  @override
  String get tvCategoryCooking => 'Cooking';

  @override
  String get tvCategoryCulture => 'Culture';

  @override
  String get tvCategoryDocumentary => 'Documentary';

  @override
  String get tvCategoryEducation => 'Education';

  @override
  String get tvCategoryEntertainment => 'Entertainment';

  @override
  String get tvCategoryFamily => 'Family';

  @override
  String get tvCategoryGeneral => 'General';

  @override
  String get tvCategoryKids => 'Kids';

  @override
  String get tvCategoryLegislative => 'Legislative';

  @override
  String get tvCategoryLifestyle => 'Lifestyle';

  @override
  String get tvCategoryMovies => 'Movies';

  @override
  String get tvCategoryMusic => 'Music';

  @override
  String get tvCategoryNews => 'News';

  @override
  String get tvCategoryOutdoor => 'Outdoor';

  @override
  String get tvCategoryRelax => 'Relax';

  @override
  String get tvCategoryReligious => 'Religious';

  @override
  String get tvCategoryScience => 'Science';

  @override
  String get tvCategorySeries => 'Series';

  @override
  String get tvCategoryShop => 'Shopping';

  @override
  String get tvCategorySports => 'Sports';

  @override
  String get tvCategoryTravel => 'Travel';

  @override
  String get tvCategoryWeather => 'Weather';

  @override
  String get musicTabDiscover => 'Discover';

  @override
  String get musicTabSearch => 'Search';

  @override
  String get musicTabLikes => 'Favourites';

  @override
  String get tvWebFieldTitle => 'Enter text';

  @override
  String get musicLoginTitle => 'Music sign-in';

  @override
  String get musicSearchHint => 'Search for music…';

  @override
  String get musicLoginSubtitle =>
      'Sign in with your Music account to like tracks and to see your likes.';

  @override
  String get musicLoginRejected =>
      'Music did not accept this sign-in. Please try again.';

  @override
  String get musicLoginWebUnsupported =>
      'Signing in to Music is only available in the app.';

  @override
  String get musicSwitchAccount => 'Use another account';

  @override
  String get musicLoginNetwork =>
      'Could not reach Music. Check your connection.';

  @override
  String get musicLoginFailed => 'Sign-in failed. Please try again.';

  @override
  String musicSignedInAs(String name) {
    return 'Signed in as $name';
  }

  @override
  String get musicSignInRequired => 'Sign in to Music to like this track.';

  @override
  String get musicLikeFailed => 'Could not save the like.';

  @override
  String get musicSignedOut => 'Not signed in to Music.';

  @override
  String get musicPairTvTitle => 'Sign in on TV';

  @override
  String get musicPairTvScanHint =>
      'Point the camera at the QR code on the TV\'s Music sign-in screen. The phone and the TV must be on the same Wi-Fi.';

  @override
  String get musicPairTvSending => 'Signing the TV in…';

  @override
  String musicPairTvDone(String name) {
    return 'The TV is now signed in as $name.';
  }

  @override
  String get musicPairTvUnreachable =>
      'Could not reach the TV. Check that the phone is on the same Wi-Fi and the TV still shows the code. On iPhone, allow Local Network access for Do X in Settings.';

  @override
  String get musicPairTvRejected =>
      'Music did not accept this account on the TV. Sign in again on the phone, then retry.';

  @override
  String get musicPairTvFailed => 'Could not sign the TV in. Please try again.';

  @override
  String get musicPairTvNotACode => 'This is not a Do X TV sign-in code.';

  @override
  String get musicPairTvCameraError =>
      'The camera could not be opened. Check the camera permission for Do X.';

  @override
  String get musicPairTvScanAgain => 'Scan again';

  @override
  String get musicTvQrTitle => 'Scan with your phone to sign in';

  @override
  String get musicTvQrStep1 => 'On your phone, open Do X → Music and sign in.';

  @override
  String get musicTvQrStep2 => 'Tap the account icon, then “Sign in on TV”.';

  @override
  String get musicTvQrStep3 =>
      'Scan this code. The phone must be on the same Wi-Fi as the TV.';

  @override
  String musicTvQrAddress(String address) {
    return 'TV address: $address';
  }

  @override
  String get musicTvQrNoNetwork =>
      'The TV is not connected to a home network. Connect it to Wi-Fi or Ethernet, then try again.';

  @override
  String get musicTvQrNewCode => 'New code';

  @override
  String get musicTvQrSigningIn => 'Signing in…';

  @override
  String get musicTvQrBrowserMessage =>
      'Open Do X on this phone: Music → sign in → account icon → Sign in on TV, then scan the code again.';

  @override
  String get musicPlaybackChannel => 'Music playback';

  @override
  String get musicChallengeTitle => 'Quick check';

  @override
  String get musicChallengeHint =>
      'Music wants to make sure you are not a bot. Complete the check and your like will be saved.';

  @override
  String get musicChallengeTvHint =>
      'Move the pointer with the arrow keys. Press OK to grab the slider, drag it with the arrows, then press OK again to let go.';

  @override
  String get musicVideoShow => 'Show video';

  @override
  String get musicVideoHide => 'Hide video';

  @override
  String get musicVideoOfficialAudio => 'Original sound from the video';

  @override
  String get musicVideoFullscreen => 'Full screen';

  @override
  String get musicVideoBackToList => 'Track list';

  @override
  String get musicVideoExitFullscreen => 'Exit full screen';

  @override
  String get musicSearchEmpty => 'Type a keyword to search for music...';

  @override
  String get musicLikesEmpty => 'Your liked tracks list is empty';

  @override
  String get musicDashboardIdle => 'Pick a track to enjoy high-quality music';

  @override
  String get musicShelfTrending => 'Trending';
}

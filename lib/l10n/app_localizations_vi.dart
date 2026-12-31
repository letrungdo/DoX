// ignore_for_file: deprecated_member_use
// Use app_localization_delegates.dart for MaterialApp localization delegates.

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Vietnamese (`vi`).
class AppLocalizationsVi extends AppLocalizations {
  AppLocalizationsVi([String locale = 'vi']) : super(locale);

  @override
  String get ok => 'OK';

  @override
  String get cancel => 'Hủy';

  @override
  String get logout => 'Đăng xuất';

  @override
  String get login => 'Đăng nhập';

  @override
  String get close => 'Đóng';

  @override
  String get priceOpen => 'Mở cửa';

  @override
  String get priceHigh => 'Cao nhất';

  @override
  String get priceLow => 'Thấp nhất';

  @override
  String get priceClose => 'Đóng cửa';

  @override
  String get high52Week => 'Đỉnh 52T';

  @override
  String get low52Week => 'Đáy 52T';

  @override
  String get priceRef => 'Tham chiếu';

  @override
  String get changeYear => 'Thay đổi 1 năm';

  @override
  String get marketCap => 'Vốn hoá';

  @override
  String get volume24h => 'KL 24h';

  @override
  String get tradeVolume => 'KL khớp';

  @override
  String get tradeValue => 'GT khớp';

  @override
  String get retry => 'Thử lại';

  @override
  String get error => 'Lỗi';

  @override
  String get crop => 'Cắt';

  @override
  String get addMessage => 'Thêm tin nhắn';

  @override
  String get writeReview => 'Viết nhận xét…';

  @override
  String get pleaseLoginAgain => 'Vui lòng đăng nhập lại!';

  @override
  String get sessionExpired => 'Hết phiên làm việc';

  @override
  String get anErrorOccurred => 'Đã có lỗi xảy ra.';

  @override
  String get meSystemMaintenance => 'Hệ thống đang bảo trì!';

  @override
  String get meRequestTimeout => 'Yêu cầu hết thời gian!';

  @override
  String get meNetworkError => 'Mất kết nối internet';

  @override
  String get videoTooLargeTitle => 'Video quá lớn';

  @override
  String videoTooLargeMessage(String size) {
    return 'Video sau khi nén vẫn còn ${size}MB, vượt giới hạn 6MB của My Life.\n\nGiảm chất lượng xuống 480p, hoặc quay lại cắt ngắn video?';
  }

  @override
  String get shortenVideo => 'Cắt ngắn';

  @override
  String get reduceTo480p => 'Giảm xuống 480p';

  @override
  String get videoStillTooLargeAt480p =>
      'Vẫn trên 6MB ở 480p — vui lòng cắt ngắn video :(';

  @override
  String get settings => 'Cài đặt';

  @override
  String get language => 'Ngôn ngữ';

  @override
  String get vietnamese => 'Tiếng Việt';

  @override
  String get english => 'Tiếng Anh';

  @override
  String get menu => 'Menu';

  @override
  String get electricity => 'Điện';

  @override
  String get electricityTitle => 'Quản lý điện';

  @override
  String get pageLayout => 'Tab & menu';

  @override
  String get menuTabAlwaysPinned => 'Tab Menu luôn được hiển thị.';

  @override
  String get pageLayoutTvHint =>
      'Bấm OK vào một trang để chọn, dùng lên/xuống để di chuyển, rồi bấm OK lần nữa để thả.';

  @override
  String get bottomTabs => 'Tab dưới màn hình';

  @override
  String get moveToMenu => 'Chuyển vào menu';

  @override
  String get moveToBottomTabs => 'Chuyển ra tab dưới';

  @override
  String get noPagesHere => 'Chưa có mục nào.';

  @override
  String maxTabsReached(int count) {
    return 'Thanh tab dưới chỉ chứa tối đa $count trang.';
  }

  @override
  String get electricReminder => 'Thông báo tiền điện hàng tháng';

  @override
  String get electricNotificationTitle => 'Đến kỳ chốt tiền điện ⚡';

  @override
  String get electricNotificationBody =>
      'Xem điện năng tiêu thụ và tiền điện tháng vừa rồi trong app nhé!';

  @override
  String get electricLoginTitle => 'Đăng nhập CSKH Điện lực (CPC)';

  @override
  String get username => 'Tên đăng nhập';

  @override
  String get password => 'Mật khẩu';

  @override
  String get customerCode => 'Mã khách hàng';

  @override
  String get meterId => 'Mã công tơ';

  @override
  String get electricUsage => 'Điện năng tiêu thụ';

  @override
  String get today => 'Hôm nay';

  @override
  String get yesterday => 'Hôm qua';

  @override
  String get thisMonth => 'Tháng này';

  @override
  String get lastMonth => 'Tháng trước';

  @override
  String get latestMeterReading => 'Chỉ số mới nhất';

  @override
  String get spiderReadings => 'Đo xa RF-SPIDER';

  @override
  String get dailyUsage => 'Tiêu thụ theo ngày';

  @override
  String get seriesThisYear => 'Năm nay';

  @override
  String get seriesLastYear => 'Cùng kỳ năm trước';

  @override
  String get addAccount => 'Thêm tài khoản';

  @override
  String get savedAccounts => 'Tài khoản đã lưu';

  @override
  String forgetAccountConfirm(String name) {
    return 'Xóa tài khoản $name đã lưu? Lần sau sẽ phải nhập lại mật khẩu.';
  }

  @override
  String removeAccountConfirm(String name) {
    return 'Đăng xuất tài khoản $name khỏi ứng dụng?';
  }

  @override
  String get billingHistory => 'Lịch sử tiền điện';

  @override
  String monthLabel(String month, String year) {
    return 'Tháng $month/$year';
  }

  @override
  String monthOnlyLabel(String month) {
    return 'Tháng $month';
  }

  @override
  String sameMonthLastYear(String value) {
    return 'Cùng kỳ năm trước: $value';
  }

  @override
  String get mergedTab => 'Tổng';

  @override
  String get mergedTabSubtitle => 'Đồng hồ cùng tên';

  @override
  String get mergedSavingsTitle => 'Tiết kiệm nhờ tách đồng hồ';

  @override
  String get mergedSavingsTotal => 'Tổng tiết kiệm';

  @override
  String get mergedSingleMeterCost => 'Nếu chỉ 1 đồng hồ sinh hoạt';

  @override
  String get mergedActualCost => 'Thực tế đã trả';

  @override
  String get mergedAveragePerMonth => 'Trung bình mỗi tháng';

  @override
  String mergedMonthsCounted(String count) {
    return '$count tháng có cả 2 đồng hồ';
  }

  @override
  String mergedMeters(String count) {
    return 'Gộp $count đồng hồ cùng tên khách hàng';
  }

  @override
  String get mergedMonthlyTitle => 'Tiền điện gộp theo tháng';

  @override
  String get mergedSavingsLabel => 'Tiết kiệm';

  @override
  String mergedSplitLabel(String residential, String other) {
    return 'Sinh hoạt $residential · Ngoài sinh hoạt $other';
  }

  @override
  String get mergedNeedsBothMeters =>
      'Cần đăng nhập cả tài khoản điện sinh hoạt và ngoài sinh hoạt để so sánh được.';

  @override
  String get mergedNoOverlap =>
      'Chưa có tháng nào có hóa đơn của cả 2 đồng hồ.';

  @override
  String get mergedNoGroups =>
      'Không có khách hàng nào đứng tên từ 2 đồng hồ trở lên. Tab này chỉ gộp các đồng hồ cùng tên khách hàng.';

  @override
  String get mergedEstimateNote =>
      'Ước tính theo giá bán lẻ điện sinh hoạt bậc thang (1 định mức), hiệu chỉnh theo hóa đơn sinh hoạt thực tế của chính tháng đó.';

  @override
  String get news => 'Tin tức';

  @override
  String get chicken => 'Gà';

  @override
  String get myLife => 'My Life';

  @override
  String get lunar => 'Âm lịch';

  @override
  String get lunarTab => 'Lịch';

  @override
  String get lunarCalendar => 'Lịch âm';

  @override
  String get lunarToday => 'Hôm nay';

  @override
  String get lunarSolarDate => 'Dương lịch';

  @override
  String get lunarLeapMonth => 'nhuận';

  @override
  String get lunarDayOfWeek => 'Thứ';

  @override
  String get lunarCanChiMonth => 'Tháng';

  @override
  String get lunarGoodDay => 'Ngày hoàng đạo';

  @override
  String get lunarBadDay => 'Ngày hắc đạo';

  @override
  String get lunarSolarTerm => 'Tiết khí';

  @override
  String get lunarNextSolarTerm => 'Tiết kế tiếp';

  @override
  String get lunarTide => 'Con nước';

  @override
  String get lunarGoodHours => 'Giờ tốt';

  @override
  String lunarWeekNumber(int week) {
    return 'Tuần $week';
  }

  @override
  String lunarYearOf(String name) {
    return 'Năm $name';
  }

  @override
  String lunarFullDate(int day, int month, String leap) {
    return '$day tháng $month$leap';
  }

  @override
  String lunarMonthOf(int month, String leap) {
    return 'Tháng $month$leap';
  }

  @override
  String get lunarOfficer => 'Trực';

  @override
  String get lunarShouldDo => 'Nên làm';

  @override
  String get lunarShouldAvoid => 'Nên tránh';

  @override
  String get lunarConflictAge => 'Tuổi xung';

  @override
  String get lunarHarmoniousAges => 'Tuổi hợp';

  @override
  String get lunarTamNuong => 'Tam nương';

  @override
  String get lunarNguyetKy => 'Nguyệt kỵ';

  @override
  String get lunarFolkNote =>
      'Theo 12 trực trong lịch cổ, chưa xét sao và tuổi. Chỉ để tham khảo.';

  @override
  String lunarUnluckyDayNote(String name) {
    return 'Ngày $name: dân gian kiêng khởi sự việc lớn, dù trực tốt.';
  }

  @override
  String get lunarDayOff => 'Nghỉ lễ';

  @override
  String get lunarUpcoming => 'Ngày lễ sắp tới';

  @override
  String lunarInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Còn $days ngày',
      one: 'Ngày mai',
      zero: 'Hôm nay',
    );
    return '$_temp0';
  }

  @override
  String lunarTideName(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'spring': 'Nước rong (triều cường)',
      'neap': 'Nước kém',
      'medium': 'Nước trung bình',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String lunarZodiacName(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'rat': 'Chuột',
      'buffalo': 'Trâu',
      'tiger': 'Hổ',
      'cat': 'Mèo',
      'dragon': 'Rồng',
      'snake': 'Rắn',
      'horse': 'Ngựa',
      'goat': 'Dê',
      'monkey': 'Khỉ',
      'rooster': 'Gà',
      'dog': 'Chó',
      'pig': 'Lợn',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String lunarOfficerName(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'kien': 'Kiến',
      'tru': 'Trừ',
      'man': 'Mãn',
      'binh': 'Bình',
      'dinh': 'Định',
      'chap': 'Chấp',
      'pha': 'Phá',
      'nguy': 'Nguy',
      'thanh': 'Thành',
      'thu': 'Thu',
      'khai': 'Khai',
      'be': 'Bế',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String lunarActivityName(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'wedding': 'cưới hỏi',
      'opening': 'khai trương',
      'construction': 'khởi công, động thổ',
      'travel': 'xuất hành',
      'contract': 'ký kết hợp đồng',
      'moving': 'nhập trạch',
      'newJob': 'nhận chức, nhận việc',
      'study': 'nhập học',
      'wealth': 'cầu tài',
      'worship': 'cúng tế, cầu an',
      'medical': 'chữa bệnh',
      'demolition': 'phá dỡ',
      'harvest': 'thu hoạch, thu nợ',
      'storing': 'cất giữ, tích trữ',
      'planting': 'trồng cây',
      'reconcile': 'hòa giải',
      'cleaning': 'dọn dẹp, tẩy uế',
      'filling': 'đắp đê, lấp hố',
      'burial': 'an táng',
      'lawsuit': 'kiện tụng, tranh chấp',
      'risky': 'việc mạo hiểm',
      'repair': 'tu sửa nhà cửa, đường sá',
      'hunting': 'săn bắt, đánh cá',
      'bed': 'kê giường',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String lunarHolidayName(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'newYear': 'Tết Dương lịch',
      'studentsDay': 'Ngày Học sinh, Sinh viên',
      'partyFounding': 'Ngày thành lập Đảng',
      'valentine': 'Lễ Tình nhân',
      'doctorsDay': 'Ngày Thầy thuốc Việt Nam',
      'womensDay': 'Quốc tế Phụ nữ',
      'happinessDay': 'Quốc tế Hạnh phúc',
      'youthUnion': 'Ngày thành lập Đoàn',
      'bookDay': 'Ngày Sách Việt Nam',
      'reunification': 'Ngày Giải phóng miền Nam',
      'labourDay': 'Quốc tế Lao động',
      'dienBienPhu': 'Chiến thắng Điện Biên Phủ',
      'pioneers': 'Ngày thành lập Đội',
      'hoChiMinhBirthday': 'Ngày sinh Chủ tịch Hồ Chí Minh',
      'childrensDay': 'Quốc tế Thiếu nhi',
      'pressDay': 'Ngày Báo chí Cách mạng',
      'familyDay': 'Ngày Gia đình Việt Nam',
      'warInvalids': 'Ngày Thương binh, Liệt sĩ',
      'tradeUnion': 'Ngày thành lập Công đoàn',
      'augustRevolution': 'Cách mạng tháng Tám',
      'nationalDay': 'Quốc khánh',
      'capitalLiberation': 'Ngày Giải phóng Thủ đô',
      'entrepreneursDay': 'Ngày Doanh nhân Việt Nam',
      'vietnameseWomensDay': 'Ngày Phụ nữ Việt Nam',
      'halloween': 'Halloween',
      'lawDay': 'Ngày Pháp luật Việt Nam',
      'teachersDay': 'Ngày Nhà giáo Việt Nam',
      'cultureDay': 'Ngày Văn hóa Việt Nam',
      'nationalResistance': 'Toàn quốc kháng chiến',
      'armyDay': 'Ngày thành lập Quân đội',
      'christmasEve': 'Đêm Giáng sinh',
      'christmas': 'Lễ Giáng sinh',
      'tetEve': 'Giao thừa',
      'tet1': 'Tết Nguyên Đán (mùng 1)',
      'tet2': 'Tết Nguyên Đán (mùng 2)',
      'tet3': 'Tết Nguyên Đán (mùng 3)',
      'nguyenTieu': 'Rằm tháng Giêng',
      'hanThuc': 'Tết Hàn thực',
      'hungKings': 'Giỗ Tổ Hùng Vương',
      'buddhaBirthday': 'Lễ Phật đản',
      'doanNgo': 'Tết Đoan ngọ',
      'thatTich': 'Lễ Thất tịch',
      'vuLan': 'Lễ Vu lan',
      'midAutumn': 'Tết Trung thu',
      'kitchenGods': 'Ông Công, Ông Táo',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String lunarYearFrom(String name, String date) {
    return '$name từ $date';
  }

  @override
  String lunarYearLine(String name) {
    return 'Âm lịch năm $name';
  }

  @override
  String lunarDayOf(String name) {
    return 'Ngày $name';
  }

  @override
  String get lunarFirstHour => 'Giờ';

  @override
  String get tideStation => 'Trạm thủy triều';

  @override
  String get tideChangeStation => 'Chạm để đổi trạm';

  @override
  String tideNearestStation(int km) {
    return 'Gần bạn nhất, cách $km km';
  }

  @override
  String get tideUseMyLocation => 'Dùng vị trí của tôi';

  @override
  String get tideLocationUnavailable =>
      'Không lấy được vị trí. Hãy bật định vị và cấp quyền, hoặc chọn trạm.';

  @override
  String get tideTooFar => 'Bạn đang ở quá xa bờ biển Việt Nam. Hãy chọn trạm.';

  @override
  String get tideHigh => 'Nước lớn';

  @override
  String get tideLow => 'Nước ròng';

  @override
  String tideRising(String height, String time) {
    return 'Đang lên, hiện $height · đỉnh lúc $time';
  }

  @override
  String tideFalling(String height, String time) {
    return 'Đang xuống, hiện $height · cạn nhất lúc $time';
  }

  @override
  String get tideRange => 'Biên độ triều';

  @override
  String get tideNextPeak => 'Triều mạnh tới';

  @override
  String get tideNote =>
      'Tính theo thiên văn, giờ Việt Nam, chưa gồm gió và nước dâng do bão. Trong sông, nước lên xuống trễ hơn. Chỉ để tham khảo, không dùng để đi biển. Dữ liệu: TICON-4, Open-Meteo, Copernicus Marine (CC BY 4.0).';

  @override
  String get rebootRouter => 'Khởi động lại router';

  @override
  String get about => 'Giới thiệu';

  @override
  String get loginDoX => 'Đăng nhập Do X';

  @override
  String get logoutDoX => 'Đăng xuất Do X';

  @override
  String get vaccinationNotifications => 'Thông báo lịch tiêm phòng';

  @override
  String get editSaleRound => 'Sửa đợt bán';

  @override
  String get lunarDatePickerTitle => 'Chọn ngày (Âm lịch)';

  @override
  String get lunarShort => 'ÂL';

  @override
  String get solarShort => 'DL';

  @override
  String get chickenLunarCalendarDesc => 'Hiển thị ngày ở mục Gà theo lịch âm';

  @override
  String get notificationPermissionDenied =>
      'Không thể cập nhật lịch thông báo. Vui lòng kiểm tra quyền thông báo trong cài đặt thiết bị.';

  @override
  String vaccinationNotificationTitle(String vaccination) {
    return 'Lịch tiêm: $vaccination';
  }

  @override
  String vaccinationNotificationBody(String batch) {
    return 'Lứa $batch đến lịch tiêm phòng hôm nay.';
  }

  @override
  String get confirmLogout => 'Đăng xuất';

  @override
  String get confirmLogoutMessage => 'Bạn có chắc muốn đăng xuất không?';

  @override
  String get themeMode => 'Giao diện';

  @override
  String get light => 'Sáng';

  @override
  String get dark => 'Tối';

  @override
  String get system => 'Hệ thống';

  @override
  String get wifiManagement => 'Quản lý Wifi';

  @override
  String get wifiShort => 'Wifi';

  @override
  String get fengShuiCompass => 'La bàn phong thủy';

  @override
  String get compass => 'La bàn';

  @override
  String get fengShuiHouseFacing => 'Hướng nhà';

  @override
  String get fengShuiSitting => 'Tọa (lưng nhà)';

  @override
  String get fengShuiTrigram => 'Quái';

  @override
  String get fengShuiElement => 'Ngũ hành';

  @override
  String get fengShuiMountain => 'Sơn hướng';

  @override
  String get fengShuiCalibrateHint =>
      'Lắc điện thoại theo hình số 8 để hiệu chỉnh, tránh xa kim loại và nam châm.';

  @override
  String get fengShuiNoSensor => 'Thiết bị không có cảm biến la bàn.';

  @override
  String get fengShuiHoldFlat =>
      'Đặt điện thoại nằm ngang, cạnh trên hướng về mặt tiền nhà.';

  @override
  String get lanSpeed => 'Tốc độ LAN';

  @override
  String get internetSpeed => 'Tốc độ Internet';

  @override
  String get routerIpAddress => 'Địa chỉ IP Router';

  @override
  String get adminPassword => 'Mật khẩu Admin';

  @override
  String get rebootRouterXiaomi => 'Khởi động lại Router Xiaomi';

  @override
  String get startSpeedTest => 'Đo tốc độ';

  @override
  String get testing => 'Đang đo…';

  @override
  String speedMbps(String speed) {
    return '$speed Mbps';
  }

  @override
  String get marketPicker => 'Chọn thị trường';

  @override
  String marketSelected(int count) {
    return 'Đã chọn $count';
  }

  @override
  String get marketEmpty => 'Chưa chọn thị trường nào.';

  @override
  String get selectAll => 'Chọn tất cả';

  @override
  String get unselectAll => 'Bỏ chọn tất cả';

  @override
  String get marketGroupCommodity => 'Hàng hoá';

  @override
  String get marketGroupCrypto => 'Tiền mã hoá';

  @override
  String get marketGroupVnIndex => 'Chỉ số Việt Nam';

  @override
  String get marketGroupWorldIndex => 'Chỉ số thế giới';

  @override
  String get marketGroupUsStock => 'Cổ phiếu Mỹ';

  @override
  String get goldPrice => 'Giá vàng';

  @override
  String get exchangeRate => 'Tỷ giá';

  @override
  String get market => 'Thị trường';

  @override
  String get stormAlert => 'Cảnh báo bão';

  @override
  String get stormAdvice => 'Khuyến nghị';

  @override
  String get stormSeverityWatch => 'Theo dõi';

  @override
  String get stormSeverityWarning => 'Cảnh báo';

  @override
  String get stormSeverityEmergency => 'Khẩn cấp';

  @override
  String get goldNews => 'Tin ảnh hưởng giá vàng';

  @override
  String get goldNewsEmpty => 'Chưa có bản tin cho hôm nay.';

  @override
  String get goldNewsSources => 'Nguồn tham khảo';

  @override
  String newsDetails(int count) {
    return 'Chi tiết ($count)';
  }

  @override
  String get newsCollapse => 'Thu gọn';

  @override
  String newsUpdatedAt(String time) {
    return 'Tổng hợp $time';
  }

  @override
  String get trendUp => 'Xu hướng tăng';

  @override
  String get trendDown => 'Xu hướng giảm';

  @override
  String get trendNeutral => 'Đi ngang';

  @override
  String get index => 'Chỉ số';

  @override
  String get buy => 'Mua vào';

  @override
  String get sell => 'Bán ra';

  @override
  String get chickenManagement => 'Quản lý gà';

  @override
  String get chickenSharing => 'Chia sẻ dữ liệu gà';

  @override
  String get chickenSharingDescription =>
      'Người được thêm có thể xem toàn bộ dữ liệu gà nhưng không thể thêm, sửa hoặc xóa.';

  @override
  String get shareWithEmail => 'Chia sẻ với email';

  @override
  String get shareAction => 'Chia sẻ';

  @override
  String get sharedWith => 'Người đang có quyền xem';

  @override
  String get notSharedYet => 'Chưa chia sẻ với ai.';

  @override
  String get shareAccessAdded => 'Đã cấp quyền chỉ xem.';

  @override
  String get shareAccessAddedEmailSent =>
      'Đã cấp quyền chỉ xem và gửi email thông báo.';

  @override
  String get shareAccessAddedEmailFailed =>
      'Đã cấp quyền chỉ xem nhưng chưa gửi được email thông báo.';

  @override
  String get shareEmailNotRegistered =>
      'Email này chưa có tài khoản Do X — hãy nhờ họ đăng ký trước.';

  @override
  String get shareEmailIsYourself =>
      'Đây là email của chính bạn — dữ liệu vốn đã là của bạn.';

  @override
  String shareAccessFailed(String error) {
    return 'Không thể chia sẻ: $error';
  }

  @override
  String get revokeAccess => 'Thu hồi quyền';

  @override
  String get revokeAccessFailed =>
      'Không thu hồi được quyền. Vui lòng thử lại.';

  @override
  String get marketNoChartData =>
      'Không có dữ liệu biểu đồ cho khung thời gian này.';

  @override
  String get electricLoginRejected => 'Sai tên đăng nhập hoặc mật khẩu.';

  @override
  String get viewChickenDataFrom => 'Xem dữ liệu gà của';

  @override
  String get myChickenData => 'Dữ liệu của tôi';

  @override
  String sharedReadOnly(String email) {
    return 'Đang xem của $email · Chỉ xem';
  }

  @override
  String get readOnly => 'Chỉ xem';

  @override
  String get sellRoosterMeat => 'Bán gà đá / gà thịt';

  @override
  String get profitStatistics => 'Thống kê lợi nhuận';

  @override
  String get commonExpenses => 'Chi phí chung';

  @override
  String get exportData => 'Xuất dữ liệu (JSON)';

  @override
  String get exportDataSubtitle => 'File này có thể nhập lại sau.';

  @override
  String get exportDataSuccess => 'Đã xuất dữ liệu gà.';

  @override
  String exportFileFailed(String error) {
    return 'Không xuất được dữ liệu: $error';
  }

  @override
  String get importData => 'Nhập dữ liệu (JSON)';

  @override
  String get noBatchesYet => 'Chưa có lứa gà nào. Nhấn + để thêm.';

  @override
  String get yearPrefix => 'Năm';

  @override
  String get yearLabel => 'Năm';

  @override
  String get selectYear => 'Chọn năm';

  @override
  String get all => 'Tất cả';

  @override
  String saleCount(int count) {
    return '$count lượt bán';
  }

  @override
  String noBatchesInYear(int year) {
    return 'Không có lứa gà trong năm $year.';
  }

  @override
  String get noCommonExpenses => 'Chưa có chi phí chung nào.';

  @override
  String noCommonExpensesInYear(int year) {
    return 'Không có chi phí chung trong năm $year.';
  }

  @override
  String get addFirstExpense => 'Thêm chi phí đầu tiên';

  @override
  String get addCommonExpense => 'Thêm chi phí chung';

  @override
  String get editCommonExpense => 'Chỉnh sửa chi phí chung';

  @override
  String get update => 'Cập nhật';

  @override
  String get save => 'Lưu';

  @override
  String get expenseType => 'Loại chi phí';

  @override
  String get amountLabel => 'Số tiền';

  @override
  String get noteLabel => 'Ghi chú';

  @override
  String get expenseDate => 'Ngày chi';

  @override
  String saveCommonExpenseFailed(String error) {
    return 'Lưu chi phí thất bại: $error';
  }

  @override
  String get delete => 'Xóa';

  @override
  String get deleteCommonExpense => 'Xóa khoản chi';

  @override
  String confirmDeleteCommonExpense(String date, String amount) {
    return 'Xóa khoản chi ngày $date ($amount)?';
  }

  @override
  String deleteCommonExpenseFailed(String error) {
    return 'Xóa chi phí thất bại: $error';
  }

  @override
  String get expenseFeed => 'Cám / thức ăn';

  @override
  String get expenseMedicine => 'Thuốc / vắc xin';

  @override
  String get expenseElectricity => 'Điện sưởi';

  @override
  String get expenseWater => 'Nước';

  @override
  String get expenseOther => 'Khác';

  @override
  String newUpdateAvailable(String version) {
    return 'Có bản cập nhật mới v$version';
  }

  @override
  String get later => 'Để sau';

  @override
  String get appUpdate => 'Cập nhật ứng dụng';

  @override
  String get downloadingUpdate => 'Đang tải bản cập nhật…';

  @override
  String get downloadComplete => 'Tải hoàn tất, đang mở trình cài đặt…';

  @override
  String get preparing => 'Đang chuẩn bị…';

  @override
  String get resumeDownload => 'Tiếp tục tải';

  @override
  String get downloadErrorGeneric =>
      'Không thể tải bản cập nhật. Vui lòng kiểm tra kết nối mạng.';

  @override
  String get downloadErrorTimeout => 'Kết nối quá hạn. Vui lòng thử lại.';

  @override
  String get downloadErrorNotFound =>
      'Không tìm thấy file cập nhật trên máy chủ.';

  @override
  String downloadingUpdateVersion(String version) {
    return 'Đang tải bản cập nhật v$version';
  }

  @override
  String updateReadyToInstall(String version) {
    return 'Đã tải xong bản v$version';
  }

  @override
  String get install => 'Cài đặt';

  @override
  String get add => 'Thêm';

  @override
  String get confirm => 'Xác nhận';

  @override
  String get pleaseWait => 'Vui lòng chờ…';

  @override
  String get deleteAllChickenData => 'Xóa toàn bộ dữ liệu gà';

  @override
  String statusWaitingHatch(String date) {
    return 'Chờ nở - $date';
  }

  @override
  String get statusSoldOut => 'Đã bán hết';

  @override
  String statusDaysOld(int days) {
    return '$days ngày tuổi';
  }

  @override
  String statusMonthsOld(int months) {
    return '$months tháng tuổi';
  }

  @override
  String statusMonthsDaysOld(int months, int days) {
    return '$months tháng $days ngày tuổi';
  }

  @override
  String chickenQuantity(int count) {
    return '$count con';
  }

  @override
  String soldOfTotal(int sold, int total) {
    return 'Đã bán $sold/$total con';
  }

  @override
  String hatchedOnDate(String date) {
    return 'Nở $date';
  }

  @override
  String soldOnDate(String date) {
    return 'Bán $date';
  }

  @override
  String get badgeRevenue => 'Thu';

  @override
  String get badgeExpense => 'Chi';

  @override
  String get badgeProfit => 'Lãi';

  @override
  String importedRecords(int count, String file) {
    return 'Đã nhập $count bản ghi từ $file.';
  }

  @override
  String importFileFailed(String error) {
    return 'Nhập file thất bại: $error';
  }

  @override
  String get importingData => 'Đang import dữ liệu';

  @override
  String get confirmDeleteAllChickenData => 'Xóa toàn bộ dữ liệu gà?';

  @override
  String get deleteData => 'Xóa dữ liệu';

  @override
  String get deleteAllChickenDataWarning =>
      'Tất cả lứa gà, doanh thu và chi phí của tài khoản hiện tại sẽ bị xóa vĩnh viễn. Thao tác này không thể hoàn tác.';

  @override
  String get confirmPasswordToDelete =>
      'Nhập mật khẩu của bạn để xác nhận xóa.';

  @override
  String get passwordRequired => 'Vui lòng nhập mật khẩu.';

  @override
  String get passwordIncorrect => 'Mật khẩu không đúng.';

  @override
  String get deletingData => 'Đang xóa dữ liệu';

  @override
  String get noDataToDelete => 'Không có dữ liệu để xóa.';

  @override
  String deletedAllData(int count) {
    return 'Đã xóa toàn bộ dữ liệu ($count bản ghi chính).';
  }

  @override
  String deleteDataFailed(String error) {
    return 'Xóa dữ liệu thất bại: $error';
  }

  @override
  String get addNewBatch => 'Thêm lứa gà mới';

  @override
  String get batchName => 'Tên lứa gà';

  @override
  String get batchNameHint => 'VD: Bầy 31';

  @override
  String batchNamePrefill(int number) {
    return 'Bầy $number';
  }

  @override
  String get eggQuantity => 'Số lượng trứng/con';

  @override
  String get incubationDate => 'Ngày ấp trứng';

  @override
  String get hatchDate => 'Ngày nở';

  @override
  String get expectedHatchDateLabel => 'Ngày nở dự kiến';

  @override
  String get batchDetailTitle => 'Chi tiết lứa gà';

  @override
  String get batchNotFound => 'Không tìm thấy thông tin lứa gà.';

  @override
  String get deleteThisBatch => 'Xóa lứa gà này';

  @override
  String get initialQuantity => 'Số lượng';

  @override
  String get deadQuantityLabel => 'Số con chết';

  @override
  String deadQuantityValue(int count) {
    return '$count chết';
  }

  @override
  String get keptQuantityLabel => 'Để lại nuôi';

  @override
  String keptQuantityValue(int count) {
    return '$count nuôi';
  }

  @override
  String get totalSoldLabel => 'Tổng con đã bán';

  @override
  String soldQuantityValue(int count) {
    return '$count đã bán';
  }

  @override
  String get soldRemainingLabel => 'Đã bán / còn lại';

  @override
  String get remainingLabel => 'Còn lại';

  @override
  String soldRemainingValue(int sold, int remaining) {
    return '$sold / $remaining con';
  }

  @override
  String get incubationDay => 'Ngày ấp';

  @override
  String get expectedHatch => 'Dự kiến nở';

  @override
  String get actualHatchDateLabel => 'Ngày nở thực tế';

  @override
  String get ageLabel => 'Tuổi';

  @override
  String daysCount(int days) {
    return '$days ngày';
  }

  @override
  String get statusLabel => 'Trạng thái';

  @override
  String notHatchedYet(int days) {
    return 'Chưa nở (còn $days ngày)';
  }

  @override
  String get vaccinationSchedule => 'Lịch tiêm phòng';

  @override
  String dateValue(String date) {
    return 'Ngày: $date';
  }

  @override
  String expensesSectionTitle(String amount) {
    return 'Chi phí (Tổng: $amount)';
  }

  @override
  String get expensesTitle => 'Chi phí';

  @override
  String get noExpensesYet => 'Chưa có chi phí nào.';

  @override
  String get saleAndProfit => 'Bán gà & Lợi nhuận';

  @override
  String get notSoldHint => 'Gà chưa bán. Có thể bán một lứa thành nhiều đợt.';

  @override
  String get suggestedPrice => 'Giá gợi ý';

  @override
  String pricePerChicken(String amount) {
    return '$amount/con';
  }

  @override
  String get chickenSale => 'Bán gà';

  @override
  String get soldLabel => 'Đã bán';

  @override
  String soldAndRemaining(int sold, int remaining) {
    return '$sold con, còn $remaining con';
  }

  @override
  String get totalRevenueLabel => 'Tổng doanh thu';

  @override
  String get totalExpensesLabel => 'Tổng chi phí';

  @override
  String get profitUpper => 'LỢI NHUẬN';

  @override
  String get recordNewSale => 'Ghi nhận đợt bán mới';

  @override
  String get deleteSaleRound => 'Xóa đợt bán';

  @override
  String confirmDeleteSaleRound(String date, String amount) {
    return 'Xóa đợt bán ngày $date ($amount)?';
  }

  @override
  String get addExpense => 'Thêm chi phí';

  @override
  String get editExpense => 'Sửa chi phí';

  @override
  String get deleteExpense => 'Xóa chi phí';

  @override
  String confirmDeleteExpense(String label, String amount) {
    return 'Xóa chi phí $label ($amount)?';
  }

  @override
  String get recordSale => 'Ghi nhận đợt bán';

  @override
  String get quantityLabel => 'Số lượng';

  @override
  String get pricePerUnit => 'Giá 1 con';

  @override
  String get totalAutoCalculated => 'Tổng tiền thu được (tự tính)';

  @override
  String priceSuggestion(String price) {
    return 'Gợi ý $price/con';
  }

  @override
  String priceSuggestionBasis(int count, int age) {
    return 'Từ $count đợt bán quanh $age ngày tuổi';
  }

  @override
  String priceSuggestionBasisAll(int count, String min, String max) {
    return 'Từ $count đợt bán trước đó ($min - $max)';
  }

  @override
  String get saleNoteHint => 'Ghi chú (bán cho ai…)';

  @override
  String get saleDate => 'Ngày bán';

  @override
  String get deleteBatch => 'Xóa lứa gà';

  @override
  String confirmDeleteBatch(String name) {
    return 'Bạn có chắc chắn muốn xóa lứa \'$name\'? Hành động này không thể hoàn tác.';
  }

  @override
  String get editBatchInfo => 'Sửa thông tin lứa gà';

  @override
  String get fightingChicken => 'Gà đá';

  @override
  String get meatChicken => 'Gà thịt';

  @override
  String get noCockSalesData => 'Chưa có dữ liệu bán gà';

  @override
  String get noMatchingSales => 'Không có lượt bán phù hợp.';

  @override
  String noSalesInYear(int year) {
    return 'Không có lượt bán trong năm $year.';
  }

  @override
  String get enterFirstSale => 'Nhập bán con đầu tiên';

  @override
  String get editSale => 'Chỉnh sửa lượt bán';

  @override
  String get enterCockSale => 'Nhập bán gà';

  @override
  String get soldMeatChickenNote => 'Bán gà thịt';

  @override
  String get soldFightingChickenNote => 'Bán gà đá';

  @override
  String saveFailed(String error) {
    return 'Lưu thất bại: $error';
  }

  @override
  String get fightingChickenFull => 'Gà đá / gà nòi';

  @override
  String get salePrice => 'Giá bán';

  @override
  String get cockSaleNoteHint => 'Ghi chú (con gà số mấy, trạng gà…)';

  @override
  String get deleteSaleRecord => 'Xóa lượt bán';

  @override
  String confirmDeleteSaleRecord(String date, String amount) {
    return 'Xóa lượt bán ngày $date ($amount)?';
  }

  @override
  String deleteFailed(String error) {
    return 'Xóa thất bại: $error';
  }

  @override
  String get byMonth => 'Theo tháng';

  @override
  String get byYear => 'Theo năm';

  @override
  String noDataInYear(int year) {
    return 'Không có dữ liệu trong năm $year.';
  }

  @override
  String get monthPrefix => 'Tháng';

  @override
  String get noStatsData => 'Chưa có dữ liệu thống kê.';

  @override
  String get batchRevenue => 'Doanh thu gà con';

  @override
  String get cockRevenue => 'Doanh thu gà đá';

  @override
  String get meatRevenue => 'Doanh thu gà thịt';

  @override
  String get profitLabel => 'Lợi nhuận';

  @override
  String get profitMargin => 'Tỷ suất lợi nhuận';

  @override
  String get revenueVsExpense => 'Doanh thu & chi phí';

  @override
  String get revenueBreakdown => 'Cấu phần doanh thu';

  @override
  String get monthlyDetails => 'Chi tiết theo tháng';

  @override
  String get yearlyDetails => 'Chi tiết theo năm';

  @override
  String get averagePerMonth => 'TB / tháng';

  @override
  String get averagePerYear => 'TB / năm';

  @override
  String get bestMonth => 'Tháng cao nhất';

  @override
  String get bestYear => 'Năm cao nhất';

  @override
  String get allYearsLabel => 'Tất cả các năm';

  @override
  String monthShort(int month) {
    return 'T$month';
  }

  @override
  String activeMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tháng có dữ liệu',
    );
    return '$_temp0';
  }

  @override
  String activeYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count năm có dữ liệu',
    );
    return '$_temp0';
  }

  @override
  String get errorEnterAmount => 'Vui lòng nhập số tiền';

  @override
  String get errorEnterQuantity => 'Vui lòng nhập số lượng';

  @override
  String errorQuantityExceedsRemaining(int remaining) {
    return 'Chỉ còn $remaining con để bán';
  }

  @override
  String get errorEnterBatchName => 'Vui lòng nhập tên lứa gà';

  @override
  String get errorEnterIncubationOrHatchDate =>
      'Vui lòng chọn ngày ấp hoặc ngày nở';

  @override
  String get revenue => 'Doanh thu';

  @override
  String get totalLabel => 'Tổng';

  @override
  String get sellGrownChicken => 'Bán gà lớn';

  @override
  String get tabReboot => 'Khởi động lại';

  @override
  String get tabDevices => 'Thiết bị';

  @override
  String get tabSpeed => 'Tốc độ';

  @override
  String get processing => 'Đang xử lý…';

  @override
  String get rebootSuccessStartSpeedTest =>
      'Khởi động lại thành công, bắt đầu kiểm tra tốc độ';

  @override
  String get connectionSpeedTest => 'Kiểm tra tốc độ kết nối';

  @override
  String get selectInternetServer => 'Chọn máy chủ đo internet';

  @override
  String get serverLabel => 'Máy chủ';

  @override
  String ttfbMs(int ms) {
    return 'TTFB: ${ms}ms';
  }

  @override
  String get stopLabel => 'STOP';

  @override
  String get stopSpeedTest => 'Dừng đo';

  @override
  String get deviceConfig => 'Cấu hình thiết bị';

  @override
  String get adminPasswordHelper =>
      'Mật khẩu đăng nhập trang quản trị router (MiWiFi)';

  @override
  String get progressTitle => 'Tiến trình thực hiện:';

  @override
  String routerNoResponse(int seconds) {
    return 'Vẫn chưa thấy router phản hồi (${seconds}s)…';
  }

  @override
  String get reconnectingEstimate => 'Đang kết nối lại… (Ước tính ~90 giây)';

  @override
  String get skipWaiting => 'Bỏ qua chờ';

  @override
  String get skipWaitingNote =>
      'Lưu ý: Nếu router đã đổi IP hoặc đèn đã báo xanh, bạn có thể bỏ qua bước này.';

  @override
  String get errorLabel => 'Lỗi!';

  @override
  String get successLabel => 'Thành công!';

  @override
  String get consoleLog => 'Nhật ký chi tiết (Console Log)';

  @override
  String get speedAnalysisLanWeak =>
      'Kết nối LAN rất yếu. Hãy kiểm tra lại dây mạng hoặc khoảng cách tới repeater.';

  @override
  String get speedAnalysisInternetSlow =>
      'Kết nối LAN tốt, nhưng Internet chậm. Vấn đề có thể từ nhà cung cấp mạng hoặc router chính.';

  @override
  String get speedAnalysisPerfect => 'Mạng hoạt động hoàn hảo!';

  @override
  String get speedAnalysisStable => 'Tốc độ mạng ổn định.';

  @override
  String get localNetworkDevices => 'Thiết bị mạng nội bộ';

  @override
  String get activeDevices => 'Thiết bị đang hoạt động';

  @override
  String scanningAddresses(int scanned, int total) {
    return 'Đang quét $scanned/$total địa chỉ';
  }

  @override
  String devicesDetected(int count) {
    return '$count thiết bị được phát hiện';
  }

  @override
  String get rescan => 'Quét lại';

  @override
  String get noDevicesFound =>
      'Chưa tìm thấy thiết bị. Hãy chắc chắn điện thoại đang kết nối Wi-Fi rồi quét lại.';

  @override
  String get deviceScanHint =>
      'Kết quả gồm các thiết bị phản hồi trên những cổng mạng phổ biến. Thiết bị chặn kết nối có thể không xuất hiện.';

  @override
  String get thisDevice => 'Thiết bị này';

  @override
  String thisDeviceNamed(String name) {
    return '$name (Thiết bị này)';
  }

  @override
  String get routerLabel => 'Router';

  @override
  String get networkDevice => 'Thiết bị mạng';

  @override
  String macLabel(String mac) {
    return 'MAC: $mac';
  }

  @override
  String portsLabel(String ports) {
    return 'Cổng: $ports';
  }

  @override
  String dataAsOf(String time) {
    return 'Dữ liệu lúc $time — chưa cập nhật được';
  }

  @override
  String pendingChanges(int count) {
    return '$count thay đổi chờ đồng bộ — đang lưu trên máy';
  }

  @override
  String syncingChanges(int count) {
    return 'Đang đồng bộ $count thay đổi…';
  }

  @override
  String changesDiscarded(int count) {
    return '$count thay đổi không đồng bộ được và đã bị bỏ qua';
  }

  @override
  String get refreshFailedNoData => 'Không tải được dữ liệu';

  @override
  String get lowPriceWarningTitle => 'Kiểm tra lại giá';

  @override
  String lowPriceWarningMessage(String price) {
    return '$price hơi thấp. Bạn có nhập thiếu số 0 không?';
  }

  @override
  String get badgeNew => 'Mới';

  @override
  String get badgeUpdated => 'Đã sửa';

  @override
  String get lowPriceWarningEdit => 'Sửa lại giá';

  @override
  String get lowPriceWarningSaveAnyway => 'Vẫn lưu';

  @override
  String get movie => 'Phim';

  @override
  String get movieTab => 'Tab Phim';

  @override
  String movieCountStatus(int count, String total) {
    return 'Tải: $count/$total';
  }

  @override
  String get searchMoviesPlaceholder => 'Tìm tên phim, diễn viên…';

  @override
  String get noMoviesFound => 'Không tìm thấy phim nào';

  @override
  String get loadMoviesFailed => 'Không thể tải thư viện phim.';

  @override
  String get loadMoreMoviesFailed => 'Không tải thêm được phim.';

  @override
  String get changeMovieServer => 'Đổi server';

  @override
  String get deleteMovieServer => 'Xóa server';

  @override
  String confirmDeleteMovieServer(String name) {
    return 'Xóa \'$name\' khỏi danh sách server?';
  }

  @override
  String get clearFilters => 'Bỏ lọc';

  @override
  String get clearSearch => 'Xóa nội dung tìm';

  @override
  String get invalidMovieServerUrl => 'Movie Server URL không hợp lệ.';

  @override
  String get movieServerUrlUpdated => 'Đã cập nhật Movie Server URL.';

  @override
  String get updateMovieServerFailed => 'Không thể cập nhật movie server.';

  @override
  String get movieServerUrl => 'Movie Server URL';

  @override
  String get addMovieServerUrl => 'Thêm Movie Server URL';

  @override
  String get editMovieServerUrl => 'Sửa Movie Server URL';

  @override
  String get noServersFound => 'Không có server nào';

  @override
  String get serverUrlHint => 'example.com';

  @override
  String get serverUrlHelperText => 'Nhãn và danh mục sẽ được đồng bộ tự động.';

  @override
  String get saveAndSync => 'Lưu & đồng bộ';

  @override
  String get noWatchedMovies => 'Chưa có phim nào đã xem.';

  @override
  String get noFavoriteMovies => 'Chưa có phim yêu thích.';

  @override
  String get watchedMovies => 'Phim đã xem';

  @override
  String get favoriteMovies => 'Phim yêu thích';

  @override
  String get minimize => 'Thu nhỏ';

  @override
  String get scrollToTop => 'Lên đầu trang';

  @override
  String get noCategoriesConfigured => 'Chưa cấu hình chuyên mục.';

  @override
  String get enterMovieServerUrl =>
      'Nhập Movie Server URL để tải danh mục phim.';

  @override
  String get syncing => 'Đang đồng bộ…';

  @override
  String get vietsub => 'Vietsub';

  @override
  String get updateFavoriteFailed => 'Không thể cập nhật yêu thích.';

  @override
  String get videoStreamError => 'Lỗi kết nối luồng phát video.';

  @override
  String serverNotResponding(int index) {
    return 'Server $index không phản hồi.';
  }

  @override
  String get removeFromFavorites => 'Bỏ khỏi yêu thích';

  @override
  String get addToFavorites => 'Thêm vào yêu thích';

  @override
  String serverName(String name) {
    return 'Server $name';
  }

  @override
  String get relatedMovies => 'Phim liên quan';

  @override
  String get categoryNew => 'Mới cập nhật';

  @override
  String get categorySingle => 'Phim lẻ';

  @override
  String get categorySeries => 'Phim bộ';

  @override
  String get categoryAnime => 'Hoạt hình';

  @override
  String get categoryTVShow => 'TV Shows';

  @override
  String get loadStream => 'Tải luồng phát';

  @override
  String get resolutionQuality => 'Chất lượng phân giải';

  @override
  String get volume => 'Âm lượng';

  @override
  String get playbackSpeed => 'Tốc độ';

  @override
  String get unlockRotation => 'Mở khóa xoay màn hình';

  @override
  String get lockRotation => 'Khóa xoay màn hình';

  @override
  String get zoomToFill => 'Phủ kín màn hình';

  @override
  String get zoomToFit => 'Vừa khung hình';

  @override
  String get episodeLabel => 'Tập phim';

  @override
  String get episodeFull => 'Full';

  @override
  String get episodeDefaultName => 'Tập';

  @override
  String get unmute => 'Bật tiếng';

  @override
  String get mute => 'Tắt tiếng';

  @override
  String get previousEpisode => 'Tập trước';

  @override
  String get nextEpisode => 'Tập tiếp theo';

  @override
  String get removeFromHistory => 'Xóa khỏi lịch sử';

  @override
  String confirmRemoveFromHistory(String title) {
    return 'Xóa \'$title\' khỏi lịch sử đã xem?';
  }

  @override
  String confirmRemoveSelectedFromHistory(int count) {
    return 'Xoá $count phim đã chọn khỏi lịch sử đã xem?';
  }

  @override
  String selectedCountTitle(int count) {
    return 'Đã chọn $count';
  }

  @override
  String get selectMovies => 'Chọn phim';

  @override
  String get playFromStart => 'Xem từ đầu';

  @override
  String get directorLabel => 'Đạo diễn';

  @override
  String get actorsLabel => 'Diễn viên';

  @override
  String get countryLabel => 'Quốc gia';

  @override
  String get genreLabel => 'Thể loại';

  @override
  String get accountTitle => 'Tài khoản';

  @override
  String get accountSectionSecurity => 'Bảo mật';

  @override
  String get accountSectionDanger => 'Vùng nguy hiểm';

  @override
  String get accountEmailVerified => 'Đã xác thực email';

  @override
  String get accountEmailUnverified => 'Chưa xác thực email';

  @override
  String get accountMemberSince => 'Tham gia từ';

  @override
  String get accountLastSignIn => 'Đăng nhập gần nhất';

  @override
  String get resendConfirmationEmail => 'Gửi lại email xác thực';

  @override
  String get confirmationEmailSent =>
      'Đã gửi email xác thực — vui lòng kiểm tra hộp thư.';

  @override
  String get changePassword => 'Đổi mật khẩu';

  @override
  String get changePasswordSubtitle =>
      'Nên dùng mật khẩu riêng, không trùng với nơi khác.';

  @override
  String get currentPassword => 'Mật khẩu hiện tại';

  @override
  String get newPassword => 'Mật khẩu mới';

  @override
  String get confirmPassword => 'Nhập lại mật khẩu';

  @override
  String get passwordTooShort => 'Mật khẩu tối thiểu 6 ký tự.';

  @override
  String get passwordMismatch => 'Hai mật khẩu chưa khớp nhau.';

  @override
  String get passwordUpdated => 'Đã cập nhật mật khẩu của bạn.';

  @override
  String get passwordSameAsOld => 'Mật khẩu mới phải khác mật khẩu hiện tại.';

  @override
  String get updatePassword => 'Cập nhật mật khẩu';

  @override
  String get setNewPassword => 'Đặt mật khẩu mới';

  @override
  String get setNewPasswordMessage =>
      'Nhập mật khẩu mới cho tài khoản Do X của bạn.';

  @override
  String get deleteAccount => 'Xoá tài khoản';

  @override
  String get deleteAccountSubtitle =>
      'Xoá vĩnh viễn tài khoản cùng toàn bộ dữ liệu.';

  @override
  String get deleteAccountWarning =>
      'Tài khoản và toàn bộ lứa nuôi, doanh thu, chi phí, lịch sử xem gắn với nó sẽ bị xoá vĩnh viễn. Không thể khôi phục.';

  @override
  String get deleteAccountPasswordPrompt => 'Nhập mật khẩu để xác nhận.';

  @override
  String get accountDeleted => 'Tài khoản của bạn đã được xoá.';

  @override
  String get signUp => 'Đăng ký';

  @override
  String get noAccountSignUp => 'Chưa có tài khoản? Đăng ký';

  @override
  String get haveAccountSignIn => 'Đã có tài khoản? Đăng nhập';

  @override
  String get forgotPassword => 'Quên mật khẩu?';

  @override
  String forgotPasswordSent(String email) {
    return 'Đã gửi liên kết đặt lại mật khẩu tới $email.';
  }

  @override
  String signUpCheckEmail(String email) {
    return 'Gần xong rồi — mở liên kết chúng tôi vừa gửi tới $email để kích hoạt tài khoản.';
  }

  @override
  String get emailRequired => 'Vui lòng nhập email.';

  @override
  String get emailInvalid => 'Địa chỉ email chưa hợp lệ.';

  @override
  String get authInvalidCredentials => 'Email hoặc mật khẩu không đúng.';

  @override
  String get authEmailNotConfirmed =>
      'Email này chưa được xác thực. Hãy mở liên kết kích hoạt trong hộp thư.';

  @override
  String get authUserAlreadyExists =>
      'Email này đã được đăng ký — hãy đăng nhập.';

  @override
  String get authWeakPassword => 'Mật khẩu quá yếu. Dùng tối thiểu 6 ký tự.';

  @override
  String get authRateLimited => 'Bạn thử quá nhiều lần. Vui lòng đợi vài phút.';

  @override
  String get authUnknownError => 'Đã có lỗi xảy ra. Vui lòng thử lại.';

  @override
  String get emailLabel => 'Email';

  @override
  String get passwordLabel => 'Mật khẩu';

  @override
  String get showPassword => 'Hiện mật khẩu';

  @override
  String get hidePassword => 'Ẩn mật khẩu';

  @override
  String get verifyCodeTitle => 'Nhập mã xác nhận';

  @override
  String verifyCodeMessage(String email) {
    return 'Nhập mã chúng tôi vừa gửi tới $email. Mã có hiệu lực trong 1 giờ.';
  }

  @override
  String get verifyCodeLabel => 'Mã xác nhận';

  @override
  String get verifyCodeRequired => 'Vui lòng nhập mã trong email.';

  @override
  String get verifyCodeAction => 'Xác nhận';

  @override
  String get enterCodeInstead => 'Nhập mã trong email';

  @override
  String get resendCode => 'Gửi mã mới';

  @override
  String get codeSent => 'Đã gửi mã mới.';

  @override
  String get authOtpExpired =>
      'Mã đã hết hạn hoặc đã dùng rồi. Hãy yêu cầu mã mới.';

  @override
  String get changeAvatar => 'Đổi ảnh đại diện';

  @override
  String get chooseFromGallery => 'Chọn từ thư viện';

  @override
  String get takePhoto => 'Chụp ảnh';

  @override
  String get removeAvatar => 'Xoá ảnh đại diện';

  @override
  String get avatarUpdated => 'Đã cập nhật ảnh đại diện.';

  @override
  String get avatarRemoved => 'Đã xoá ảnh đại diện.';

  @override
  String get avatarUploadFailed => 'Không tải được ảnh lên. Vui lòng thử lại.';

  @override
  String resumePlayback(String time) {
    return 'Tiếp tục xem từ $time';
  }

  @override
  String get imageEditor => 'Chỉnh sửa ảnh';

  @override
  String get imageEditorEmptyMessage =>
      'Cắt, xoay, chỉnh màu, thêm bộ lọc và vẽ lên ảnh.';

  @override
  String get imageOpenFailed => 'Không mở được ảnh này. Hãy thử ảnh khác.';

  @override
  String get imageEditFailed =>
      'Không áp dụng được chỉnh sửa. Vui lòng thử lại.';

  @override
  String get imageSaved => 'Đã lưu ảnh của bạn.';

  @override
  String get imageSaveFailed => 'Không lưu được ảnh. Vui lòng thử lại.';

  @override
  String get undo => 'Hoàn tác';

  @override
  String get more => 'Thêm';

  @override
  String get rotate => 'Xoay';

  @override
  String get adjust => 'Màu';

  @override
  String get filters => 'Bộ lọc';

  @override
  String get brightness => 'Độ sáng';

  @override
  String get contrast => 'Tương phản';

  @override
  String get saturation => 'Bão hòa';

  @override
  String get resetSliders => 'Đặt lại thanh trượt';

  @override
  String get resetEdits => 'Đặt lại chỉnh sửa';

  @override
  String get resetEditsMessage => 'Ảnh sẽ trở lại đúng như lúc bạn vừa chọn.';

  @override
  String get cropFree => 'Tự do';

  @override
  String get rotateLeft => 'Xoay trái';

  @override
  String get rotateRight => 'Xoay phải';

  @override
  String get flipHorizontal => 'Lật ngang';

  @override
  String get flipVertical => 'Lật dọc';

  @override
  String get filterNone => 'Gốc';

  @override
  String get filterMono => 'Trắng đen';

  @override
  String get filterSepia => 'Nâu cổ';

  @override
  String get filterCool => 'Lạnh';

  @override
  String get filterWarm => 'Ấm';

  @override
  String get filterVintage => 'Hoài cổ';

  @override
  String get imageEditorTab => 'Ảnh';

  @override
  String get draw => 'Vẽ';

  @override
  String get brushSize => 'Cỡ nét';

  @override
  String get apply => 'Áp dụng';

  @override
  String get imageEditorEmptyTitle => 'Bắt đầu với một tấm ảnh';

  @override
  String get discardDrawing => 'Bỏ nét vẽ?';

  @override
  String get discardDrawingMessage => 'Những nét chưa áp dụng sẽ bị mất.';

  @override
  String get discard => 'Bỏ';

  @override
  String get customColor => 'Màu tuỳ chỉnh';

  @override
  String get selectColor => 'Chọn màu';

  @override
  String get selectColorShade => 'Chọn sắc độ';

  @override
  String get selectedColorShades => 'Màu đã chọn và các sắc độ';

  @override
  String get pickColorFromPhoto => 'Lấy màu từ ảnh';

  @override
  String get pickColorFromPhotoHint =>
      'Chạm và rê trên ảnh để chọn màu, rồi nhấc tay ra.';

  @override
  String get asset => 'Tài sản';

  @override
  String get assetTitle => 'Quản lý tài sản';

  @override
  String get assetSavings => 'Tiết kiệm';

  @override
  String get assetInvestments => 'Crypto';

  @override
  String get assetGold => 'Vàng';

  @override
  String get assetSummary => 'Tổng quan tài sản';

  @override
  String get assetTotal => 'Tổng tài sản';

  @override
  String get assetInterest => 'Tiền lãi';

  @override
  String get assetProfitLoss => 'Lợi nhuận/Lỗ';

  @override
  String get assetAdd => 'Thêm tài sản';

  @override
  String get assetDeleteConfirm => 'Xóa ghi chép tài sản này?';

  @override
  String get assetBankName => 'Tên ngân hàng';

  @override
  String get assetAmount => 'Số tiền';

  @override
  String get assetInterestRate => 'Lãi suất';

  @override
  String get assetStartDate => 'Ngày bắt đầu';

  @override
  String get assetBuyDate => 'Ngày mua';

  @override
  String get assetSymbol => 'Coin';

  @override
  String get assetCoinPick => 'Chọn coin';

  @override
  String get assetCoinSearchHint => 'Tìm theo mã hoặc tên coin';

  @override
  String get assetCoinLoadFailed => 'Không tải được danh sách coin';

  @override
  String get assetQuantity => 'Số lượng';

  @override
  String get assetQuantityTael => 'Số lượng (cây)';

  @override
  String get assetUnitTael => 'cây';

  @override
  String get assetBuyPriceUsd => 'Giá mua (USDT)';

  @override
  String get assetBuyFxRate => 'Tỷ giá lúc mua';

  @override
  String get assetBuyFxRateHint => 'VND cho 1 USDT';

  @override
  String get assetUsdtFixedPrice =>
      'USDT luôn có giá 1 USDT, lãi/lỗ đến từ chênh lệch tỷ giá.';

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
    return '≈ $yearAmount/năm ($yearPercent) · $monthAmount/tháng ($monthPercent)';
  }

  @override
  String get searchNoResult => 'Không tìm thấy kết quả nào';

  @override
  String get assetGoldEmpty => 'Chưa có ghi chép mua vàng nào.';

  @override
  String get assetSavingEmpty => 'Chưa có sổ tiết kiệm nào.';

  @override
  String get assetBankPick => 'Chọn ngân hàng';

  @override
  String get assetBankSearchHint => 'Tìm theo tên hoặc mã ngân hàng';

  @override
  String get assetBankLoadFailed => 'Không tải được danh sách ngân hàng';

  @override
  String assetRatePerYear(String rate) {
    return '$rate%/năm';
  }

  @override
  String assetPerMonth(String amount) {
    return '≈ $amount/tháng';
  }

  @override
  String assetMaturedOn(String date) {
    return 'Đã đáo hạn $date';
  }

  @override
  String get assetInvestmentEmpty => 'Chưa có coin nào.';

  @override
  String get assetLoadFailed => 'Không tải được dữ liệu tài sản';

  @override
  String get assetSaveFailed => 'Không lưu được thay đổi';

  @override
  String get assetBuyPrice => 'Giá mua';

  @override
  String get assetGoldType => 'Loại vàng';

  @override
  String get assetErrorRequired => 'Vui lòng nhập thông tin này';

  @override
  String get assetErrorInvalidAmount => 'Vui lòng nhập số tiền hợp lệ';

  @override
  String get assetErrorInvalidRate => 'Vui lòng nhập lãi suất hợp lệ';

  @override
  String get assetErrorInvalidQuantity => 'Vui lòng nhập số lượng hợp lệ';

  @override
  String get assetErrorInvalidPrice => 'Vui lòng nhập giá hợp lệ';

  @override
  String get assetAverageAnnualReturn => 'Lợi nhuận trung bình/năm';

  @override
  String get assetAverageAnnualReturnHint =>
      'Tính theo vốn của từng khoản, gộp cả ba loại tài sản';

  @override
  String assetPerYear(String amount) {
    return '≈ $amount/năm';
  }

  @override
  String get assetCostBasis => 'Vốn gốc';

  @override
  String get assetCurrentValue => 'Giá trị hiện tại';

  @override
  String get assetAllocation => 'Phân bổ danh mục';

  @override
  String assetShareOfPortfolio(String percent) {
    return '$percent% danh mục';
  }

  @override
  String assetHoldingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count khoản',
    );
    return '$_temp0';
  }

  @override
  String get assetAvgMonthlyInterest => 'Lãi TB/tháng';

  @override
  String get assetYearlyInterest => 'Lãi tiết kiệm/năm';

  @override
  String get assetMaturedSavings => 'Sổ đã đáo hạn';

  @override
  String get assetNextMaturity => 'Đáo hạn gần nhất';

  @override
  String assetDaysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'còn $count ngày',
    );
    return '$_temp0';
  }

  @override
  String get assetPerformance => 'Hiệu suất từng khoản';

  @override
  String get assetBestPerformer => 'Lãi nhất';

  @override
  String get assetWorstPerformer => 'Lỗ nhất';

  @override
  String get assetNotAvailable => 'Chưa có';

  @override
  String get assetNote => 'Ghi chú';

  @override
  String get assetSellPrice => 'Giá bán';

  @override
  String get assetSellPriceUsd => 'Giá bán (USDT)';

  @override
  String get assetUsdRate => 'Tỷ giá USDT/VND';

  @override
  String get assetSellPriceMarket => 'Giá thị trường';

  @override
  String get assetSellPriceEntered => 'Tự nhập';

  @override
  String get assetSellPriceNoQuote =>
      'Chưa có giá thị trường, đang dùng giá mua';

  @override
  String get assetSellPriceEdit => 'Sửa giá bán';

  @override
  String get assetSellPriceReset => 'Dùng lại giá thị trường';

  @override
  String assetSellPriceOf(String name) {
    return 'Giá bán · $name';
  }

  @override
  String get assetYearAll => 'Tất cả';

  @override
  String assetYearEmpty(String year) {
    return 'Không có ghi chép nào trong năm $year.';
  }

  @override
  String get tabRepeater => 'Repeater';

  @override
  String get repeaterConnect => 'Đăng nhập router';

  @override
  String get repeaterReload => 'Tải lại';

  @override
  String get repeaterNeedsLogin =>
      'Đăng nhập router để xem đang repeater từ wifi nào.';

  @override
  String get repeaterCurrentUpstream => 'Đang repeater từ';

  @override
  String get repeaterNotRepeating => 'Router hiện không ở chế độ repeater.';

  @override
  String get repeaterOwnSsid => 'Đang phát wifi';

  @override
  String repeaterSignalPercent(int percent) {
    return 'Tín hiệu $percent%';
  }

  @override
  String get repeaterScan => 'Khảo sát wifi xung quanh';

  @override
  String get repeaterScanning => 'Đang khảo sát…';

  @override
  String get repeaterNearbyTitle => 'Wifi xung quanh';

  @override
  String get repeaterNearbyEmpty =>
      'Router không tìm thấy wifi nào xung quanh.';

  @override
  String repeaterChannel(int channel) {
    return 'Kênh $channel';
  }

  @override
  String get repeaterOpenNetwork => 'Không mật khẩu';

  @override
  String get repeaterPickTitle => 'Repeater từ wifi này?';

  @override
  String get repeaterWifiPassword => 'Mật khẩu wifi';

  @override
  String get repeaterApplyConfirm => 'Chuyển';

  @override
  String get repeaterApplyWarning =>
      'Router sẽ khởi động lại mạng để áp dụng, nên mất kết nối khoảng 30 giây và địa chỉ IP thường đổi. Nhập sai mật khẩu thì router sẽ không có mạng.';

  @override
  String get repeaterPasswordRequired => 'Nhập mật khẩu của wifi này';

  @override
  String repeaterApplied(String ssid) {
    return 'Đã chuyển sang repeater từ “$ssid”.';
  }

  @override
  String repeaterAppliedIp(String ip) {
    return 'Địa chỉ router mới: $ip';
  }

  @override
  String get repeaterApplyDropped =>
      'Đã gửi lệnh rồi mất kết nối — router đang áp dụng. Chờ khoảng 30 giây rồi kết nối lại.';

  @override
  String get routerErrorUnreachable =>
      'Không kết nối được tới router. Kiểm tra địa chỉ IP và bạn có đang trong mạng của router không.';

  @override
  String get routerErrorAuth => 'Sai mật khẩu trang quản trị router.';

  @override
  String get routerErrorMalformed => 'Router trả về dữ liệu không hợp lệ.';

  @override
  String get routerErrorRejected => 'Router từ chối yêu cầu.';

  @override
  String get repeaterLive => 'Trực tiếp';

  @override
  String get repeaterSignalStale => 'Chưa đọc được tín hiệu — đang thử lại…';

  @override
  String get repeaterAutoScan => 'Tự quét lại mỗi 20s';

  @override
  String get tvChannels => 'Kênh TV';

  @override
  String get tvTab => 'TV';

  @override
  String get tvSearchHint => 'Tìm kênh';

  @override
  String get tvNoChannels => 'Hiện chưa có kênh nào.';

  @override
  String get tvNoResults => 'Không có kênh nào khớp với tìm kiếm này.';

  @override
  String get tvLoadFailed =>
      'Không tải được danh sách kênh. Kiểm tra kết nối rồi thử lại.';

  @override
  String get tvSearchAllGroups => 'Tìm ở mọi chuyên mục';

  @override
  String get tvPlaybackFailed =>
      'Không phát được kênh này. Có thể kênh đang ngừng phát hoặc chỉ xem được ở vùng khác.';

  @override
  String get tvGeoBlocked => 'Chỉ xem được trong nước phát sóng';

  @override
  String get tvCountry => 'Quốc gia';

  @override
  String tvChannelCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kênh',
    );
    return '$_temp0';
  }

  @override
  String get tvCountryHint => 'Tìm quốc gia';

  @override
  String get tvNotAllDay => 'Không phát 24/7';

  @override
  String get tvGroupOther => 'Khác';

  @override
  String get tvCategoryAnimation => 'Hoạt hình';

  @override
  String get tvCategoryAuto => 'Xe cộ';

  @override
  String get tvCategoryBusiness => 'Kinh doanh';

  @override
  String get tvCategoryClassic => 'Kinh điển';

  @override
  String get tvCategoryComedy => 'Hài';

  @override
  String get tvCategoryCooking => 'Nấu ăn';

  @override
  String get tvCategoryCulture => 'Văn hóa';

  @override
  String get tvCategoryDocumentary => 'Tài liệu';

  @override
  String get tvCategoryEducation => 'Giáo dục';

  @override
  String get tvCategoryEntertainment => 'Giải trí';

  @override
  String get tvCategoryFamily => 'Gia đình';

  @override
  String get tvCategoryGeneral => 'Tổng hợp';

  @override
  String get tvCategoryKids => 'Thiếu nhi';

  @override
  String get tvCategoryLegislative => 'Quốc hội';

  @override
  String get tvCategoryLifestyle => 'Đời sống';

  @override
  String get tvCategoryMovies => 'Phim';

  @override
  String get tvCategoryMusic => 'Âm nhạc';

  @override
  String get tvCategoryNews => 'Tin tức';

  @override
  String get tvCategoryOutdoor => 'Ngoài trời';

  @override
  String get tvCategoryRelax => 'Thư giãn';

  @override
  String get tvCategoryReligious => 'Tôn giáo';

  @override
  String get tvCategoryScience => 'Khoa học';

  @override
  String get tvCategorySeries => 'Phim bộ';

  @override
  String get tvCategoryShop => 'Mua sắm';

  @override
  String get tvCategorySports => 'Thể thao';

  @override
  String get tvCategoryTravel => 'Du lịch';

  @override
  String get tvCategoryWeather => 'Thời tiết';

  @override
  String get musicTabDiscover => 'Khám phá';

  @override
  String get musicTabSearch => 'Tìm kiếm';

  @override
  String get musicTabLikes => 'Yêu thích';

  @override
  String get tvWebFieldTitle => 'Nhập nội dung';

  @override
  String get musicLoginTitle => 'Đăng nhập Music';

  @override
  String get musicSearchHint => 'Tìm kiếm nhạc…';

  @override
  String get musicLoginSubtitle =>
      'Đăng nhập tài khoản Music để thích bài hát và xem danh sách yêu thích.';

  @override
  String get musicLoginRejected =>
      'Music không chấp nhận lần đăng nhập này. Vui lòng thử lại.';

  @override
  String get musicLoginWebUnsupported =>
      'Đăng nhập Music chỉ dùng được trong ứng dụng.';

  @override
  String get musicSwitchAccount => 'Dùng tài khoản khác';

  @override
  String get musicLoginNetwork =>
      'Không kết nối được Music. Kiểm tra lại mạng.';

  @override
  String get musicLoginFailed => 'Đăng nhập thất bại. Vui lòng thử lại.';

  @override
  String musicSignedInAs(String name) {
    return 'Đang đăng nhập: $name';
  }

  @override
  String get musicSignInRequired => 'Đăng nhập Music để thích bài hát này.';

  @override
  String get musicLikeFailed => 'Không lưu được lượt thích.';

  @override
  String get musicSignedOut => 'Chưa đăng nhập Music.';

  @override
  String get musicPairTvTitle => 'Đăng nhập trên TV';

  @override
  String get musicPairTvScanHint =>
      'Hướng camera vào mã QR trên màn hình đăng nhập Music của TV. Điện thoại và TV phải dùng chung Wi-Fi.';

  @override
  String get musicPairTvSending => 'Đang đăng nhập cho TV…';

  @override
  String musicPairTvDone(String name) {
    return 'TV đã đăng nhập với tài khoản $name.';
  }

  @override
  String get musicPairTvUnreachable =>
      'Không kết nối được tới TV. Kiểm tra điện thoại có dùng chung Wi-Fi và TV vẫn đang hiện mã. Trên iPhone, hãy cho phép Do X truy cập Mạng cục bộ trong Cài đặt.';

  @override
  String get musicPairTvRejected =>
      'Music không chấp nhận tài khoản này trên TV. Hãy đăng nhập lại trên điện thoại rồi thử lại.';

  @override
  String get musicPairTvFailed =>
      'Không đăng nhập được cho TV. Vui lòng thử lại.';

  @override
  String get musicPairTvNotACode => 'Đây không phải mã đăng nhập TV của Do X.';

  @override
  String get musicPairTvCameraError =>
      'Không mở được camera. Hãy kiểm tra quyền camera của Do X.';

  @override
  String get musicPairTvScanAgain => 'Quét lại';

  @override
  String get musicTvQrTitle => 'Quét bằng điện thoại để đăng nhập';

  @override
  String get musicTvQrStep1 => 'Trên điện thoại, mở Do X → Music và đăng nhập.';

  @override
  String get musicTvQrStep2 =>
      'Bấm biểu tượng tài khoản, rồi chọn “Đăng nhập trên TV”.';

  @override
  String get musicTvQrStep3 =>
      'Quét mã này. Điện thoại phải dùng chung Wi-Fi với TV.';

  @override
  String musicTvQrAddress(String address) {
    return 'Địa chỉ TV: $address';
  }

  @override
  String get musicTvQrNoNetwork =>
      'TV chưa kết nối mạng gia đình. Hãy kết nối Wi-Fi hoặc cáp mạng rồi thử lại.';

  @override
  String get musicTvQrNewCode => 'Mã mới';

  @override
  String get musicTvQrSigningIn => 'Đang đăng nhập…';

  @override
  String get musicTvQrBrowserMessage =>
      'Mở Do X trên điện thoại này: Music → đăng nhập → biểu tượng tài khoản → Đăng nhập trên TV, rồi quét lại mã.';

  @override
  String get musicPlaybackChannel => 'Phát nhạc';

  @override
  String get musicChallengeTitle => 'Xác minh nhanh';

  @override
  String get musicChallengeHint =>
      'Music cần xác minh bạn không phải bot. Hoàn tất bước kiểm tra để lưu lượt thích.';

  @override
  String get musicChallengeTvHint =>
      'Dùng phím mũi tên để di chuyển con trỏ. Nhấn OK để giữ thanh trượt, kéo bằng phím mũi tên rồi nhấn OK lần nữa để thả.';

  @override
  String get musicVideoShow => 'Hiện video';

  @override
  String get musicVideoHide => 'Ẩn video';

  @override
  String get musicVideoOfficialAudio => 'Âm thanh gốc từ MV';

  @override
  String get musicVideoFullscreen => 'Xem toàn màn hình';

  @override
  String get musicVideoBackToList => 'Danh sách bài hát';

  @override
  String get musicVideoExitFullscreen => 'Thoát toàn màn hình';

  @override
  String get musicSearchEmpty => 'Nhập từ khóa để tìm kiếm nhạc...';

  @override
  String get musicLikesEmpty => 'Danh sách trống (Bài hát yêu thích)';

  @override
  String get musicDashboardIdle =>
      'Chọn bài hát để thưởng thức âm nhạc chất lượng cao';

  @override
  String get musicShelfTrending => 'Trending';
}

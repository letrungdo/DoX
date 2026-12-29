import 'package:collection/collection.dart';
import 'package:do_x/extensions/context_extensions.dart';
import 'package:do_x/model/electric/electric_account.dart';
import 'package:do_x/model/electric/electric_merged.dart';
import 'package:do_x/model/electric/electric_models.dart';
import 'package:do_x/repository/client/error_handler.dart';
import 'package:do_x/services/electric_service.dart';
import 'package:do_x/services/secure_storage_service.dart';
import 'package:do_x/view_model/core/core_view_model.dart';

enum ElectricStatus {
  loading, //
  loggedOut,
  loggedIn,
}

class ElectricViewModel extends CoreViewModel {
  final _service = ElectricService();

  ElectricStatus _status = ElectricStatus.loading;
  ElectricStatus get status => _status;

  List<ElectricAccount> _accounts = [];
  List<ElectricAccount> get accounts => _accounts;

  int _activeIndex = 0;
  int get activeIndex => _activeIndex;

  List<ElectricAccount> _savedAccounts = [];

  /// Previously logged-in accounts that aren't currently signed in — offered as
  /// one-tap shortcuts on the login form / add-account dialog.
  List<ElectricAccount> get availableSavedAccounts {
    final signedIn = _accounts.map((a) => a.username).toSet();
    return _savedAccounts.where((a) => !signedIn.contains(a.username)).toList();
  }

  ElectricAccount? get activeAccount =>
      _accounts.isEmpty ? null : _accounts[_activeIndex];

  bool _mergedView = false;

  /// True while the "all meters together" tab is selected instead of one of
  /// the accounts.
  bool get isMergedView => _mergedView;

  /// Accounts of the same customer, merged — one group per customer holding
  /// more than one meter. Recomputed on demand: a dozen months per account is
  /// nothing to fold.
  List<ElectricMergedGroup> get mergedGroups =>
      ElectricMergedGroup.of(_accounts);

  /// The merged tab only makes sense once one customer holds two meters. While
  /// the accounts are still loading their names can't be compared yet, so the
  /// tab is offered from two accounts up and the grouping settles once the
  /// customer names arrive.
  bool get canMerge => _accounts.length > 1;

  final _fetchingUsernames = <String>{};

  /// True while data for the active account is being (re)loaded (any trigger,
  /// including background refreshes on tab switch / resume). On the merged tab,
  /// true while any account is loading.
  bool get isFetching => _anyOf(_fetchingUsernames);

  final _loadingUsernames = <String>{};

  /// True only while an explicitly-requested load is running — first load or a
  /// manual reload (refresh button / pull-to-refresh). Background refreshes on
  /// tab switch / resume don't set this, so the top progress bar stays hidden.
  bool get isLoading => _anyOf(_loadingUsernames);

  bool _anyOf(Set<String> usernames) {
    if (_mergedView) {
      return _accounts.any((a) => usernames.contains(a.username));
    }
    final account = activeAccount;
    return account != null && usernames.contains(account.username);
  }

  ElectricCustomer? get customer => activeAccount?.customer;
  ElectricUsageSnapshot? get usage => activeAccount?.usage;

  /// Usage tiles with fallbacks when the alerts API has no data:
  /// today/yesterday from the RF-SPIDER daily deltas, this month from the
  /// latest reading's since-billing counter, last month from billing history.
  num? get usageToday => _usageToday(activeAccount);

  num? get usageYesterday => _usageYesterday(activeAccount);

  num? get usageThisMonth => _usageThisMonth(activeAccount);

  num? get usageLastMonth => _usageLastMonth(activeAccount);

  /// Same four tiles with [accounts]' meters added together. Null only when no
  /// account has the figure at all; accounts that are missing it count as 0
  /// rather than voiding the sum.
  num? mergedUsageToday(List<ElectricAccount> accounts) =>
      _sumUsage(accounts, _usageToday);

  num? mergedUsageYesterday(List<ElectricAccount> accounts) =>
      _sumUsage(accounts, _usageYesterday);

  num? mergedUsageThisMonth(List<ElectricAccount> accounts) =>
      _sumUsage(accounts, _usageThisMonth);

  num? mergedUsageLastMonth(List<ElectricAccount> accounts) =>
      _sumUsage(accounts, _usageLastMonth);

  num? _sumUsage(
    List<ElectricAccount> accounts,
    num? Function(ElectricAccount account) value,
  ) {
    num total = 0;
    var found = false;
    for (final account in accounts) {
      final kwh = value(account);
      if (kwh == null) continue;
      found = true;
      total += kwh;
    }
    return found ? total : null;
  }

  num? _usageToday(ElectricAccount? account) =>
      account?.usage?.today ?? _dailyKwhOn(account, DateTime.now());

  num? _usageYesterday(ElectricAccount? account) =>
      account?.usage?.yesterday ??
      _dailyKwhOn(account, DateTime.now().subtract(const Duration(days: 1)));

  num? _usageThisMonth(ElectricAccount? account) =>
      account?.usage?.thisMonth ??
      account?.spiderReadings.firstOrNull?.usageSinceBilling;

  num? _usageLastMonth(ElectricAccount? account) =>
      account?.usage?.lastMonth ?? account?.monthlyUsages.firstOrNull?.usageKwh;

  num? _dailyKwhOn(ElectricAccount? account, DateTime date) {
    for (final entry in _dailyUsagesOf(account)) {
      if (entry.day.year == date.year &&
          entry.day.month == date.month &&
          entry.day.day == date.day) {
        return entry.kwh;
      }
    }
    return null;
  }

  List<ElectricMonthlyUsage> get monthlyUsages =>
      activeAccount?.monthlyUsages ?? [];

  /// RF-SPIDER readings, newest first.
  List<ElectricMeterReading> get spiderReadings =>
      activeAccount?.spiderReadings ?? [];

  ElectricMeterReading? get latestReading => spiderReadings.firstOrNull;

  /// kWh per day derived from RF-SPIDER meter indexes (last reading of each
  /// day minus the previous day's), oldest first.
  List<({DateTime day, double kwh})> get dailyUsages =>
      _dailyUsagesOf(activeAccount);

  /// Daily usage of [accounts]' meters added together, oldest first. Only days
  /// covered by all of them are kept — a meter with no reading that day would
  /// otherwise pull the merged bar down.
  List<({DateTime day, double kwh})> mergedDailyUsages(
    List<ElectricAccount> accounts,
  ) {
    if (accounts.isEmpty) return [];
    final totals = <DateTime, double>{};
    final counts = <DateTime, int>{};
    for (final account in accounts) {
      for (final entry in _dailyUsagesOf(account)) {
        totals[entry.day] = (totals[entry.day] ?? 0) + entry.kwh;
        counts[entry.day] = (counts[entry.day] ?? 0) + 1;
      }
    }
    final days = totals.keys.where((d) => counts[d] == accounts.length).toList()
      ..sort();
    return days.map((day) => (day: day, kwh: totals[day]!)).toList();
  }

  List<({DateTime day, double kwh})> _dailyUsagesOf(ElectricAccount? account) {
    final readings = account?.spiderReadings ?? const <ElectricMeterReading>[];
    if (readings.isEmpty) return [];

    // Last (highest) meter index of each day.
    final lastIndexOfDay = <DateTime, double>{};
    for (final reading in readings) {
      final readAt = reading.readAt;
      final index = reading.meterIndex?.toDouble();
      if (readAt == null || index == null) continue;
      final day = DateTime(readAt.year, readAt.month, readAt.day);
      final current = lastIndexOfDay[day];
      if (current == null || index > current) lastIndexOfDay[day] = index;
    }

    final days = lastIndexOfDay.keys.toList()..sort();
    final result = <({DateTime day, double kwh})>[];
    for (var i = 1; i < days.length; i++) {
      final kwh = lastIndexOfDay[days[i]]! - lastIndexOfDay[days[i - 1]]!;
      result.add((day: days[i], kwh: kwh < 0 ? 0 : kwh));
    }
    return result;
  }

  @override
  void initData() {
    super.initData();
    _init();
  }

  Future<void> _init() async {
    _accounts = await secureStorage.getCpcAccounts();
    _savedAccounts = await secureStorage.getCpcSavedAccounts();
    // Accounts signed in before this feature existed aren't in the saved list yet.
    await _rememberAccounts(_accounts);
    if (_accounts.isEmpty) {
      _setStatus(ElectricStatus.loggedOut);
      return;
    }
    _activeIndex = 0;
    _setStatus(ElectricStatus.loggedIn);
    await _fetchAccount(_accounts[_activeIndex], showLoading: true);
  }

  /// Logs in and adds a new account tab, then makes it active.
  Future<void> addAccount({
    required String username,
    required String password,
  }) async {
    if (_accounts.any((a) => a.username == username)) {
      switchAccount(_accounts.indexWhere((a) => a.username == username));
      return;
    }
    showLoading();
    final res = await _service.login(
      username: username,
      password: password,
      cancelToken: cancelToken,
    );
    hideLoading();
    if (res.isError || res.data?.accessToken == null) {
      if (!context.mounted) return;
      if (_isLoginRejected(res)) {
        showErrorMessage(context, message: context.l10n.electricLoginRejected);
      } else {
        showAppError(context, res.error);
      }
      return;
    }
    final saved = _savedAccounts.firstWhereOrNull(
      (a) => a.username == username,
    );
    final account = ElectricAccount(
      username: username,
      password: password,
      accessToken: res.data?.accessToken,
      // Show the cached chip labels while the fresh data is still loading.
      customerName: saved?.customerName,
      contractType: saved?.contractType,
    );
    _accounts = [..._accounts, account];
    _activeIndex = _accounts.length - 1;
    await secureStorage.saveCpcAccounts(_accounts);
    await _rememberAccounts([account]);
    _setStatus(ElectricStatus.loggedIn);
    await _fetchAccount(account, showLoading: true);
  }

  /// Whether the service itself turned the credentials down, as opposed to the
  /// request never getting an answer.
  bool _isLoginRejected(Result<Object?> login) => switch (login.error?.type) {
    null || ApiErrorType.unauthorized || ApiErrorType.badRequest => true,
    _ => false,
  };

  /// Signs in again with the credentials stored for a previously used account.
  Future<void> loginSavedAccount(ElectricAccount saved) {
    return addAccount(username: saved.username, password: saved.password);
  }

  /// Drops a stored account so it stops being offered as a shortcut.
  Future<void> forgetSavedAccount(ElectricAccount saved) async {
    _savedAccounts = _savedAccounts
        .where((a) => a.username != saved.username)
        .toList();
    await secureStorage.saveCpcSavedAccounts(_savedAccounts);
    notifyListenersSafe();
  }

  /// Upserts accounts into the saved list, keeping the freshest credentials and
  /// chip labels. Logging out doesn't remove them from here.
  Future<void> _rememberAccounts(List<ElectricAccount> accounts) async {
    if (accounts.isEmpty) return;
    final usernames = accounts.map((a) => a.username).toSet();
    final remaining = _savedAccounts.where(
      (a) => !usernames.contains(a.username),
    );
    _savedAccounts = [
      ...remaining,
      ...accounts.map(
        (a) => ElectricAccount(
          username: a.username,
          password: a.password,
          customerName: a.displayName == a.username
              ? a.customerName
              : a.displayName,
          contractType: a.contractTypeDisplay,
        ),
      ),
    ];
    await secureStorage.saveCpcSavedAccounts(_savedAccounts);
  }

  Future<void> removeActiveAccount() async {
    final account = activeAccount;
    if (account == null) return;
    // Logging out only drops the session; the credentials stay in the saved
    // list so the account can be picked again.
    await _rememberAccounts([account]);
    _accounts = [..._accounts]..removeAt(_activeIndex);
    if (_activeIndex >= _accounts.length) {
      _activeIndex = _accounts.isEmpty ? 0 : _accounts.length - 1;
    }
    await secureStorage.saveCpcAccounts(_accounts);
    if (_accounts.isEmpty) {
      _mergedView = false;
      _setStatus(ElectricStatus.loggedOut);
      return;
    }
    // Nothing left to merge once a single meter remains.
    if (!canMerge) _mergedView = false;
    notifyListenersSafe();
    final active = activeAccount;
    if (active != null && !active.loaded) {
      await _fetchAccount(active, showLoading: true);
    }
  }

  void switchAccount(int index) {
    if (index < 0 || index >= _accounts.length) return;
    if (index == _activeIndex && !_mergedView) return;
    _activeIndex = index;
    _mergedView = false;
    notifyListenersSafe();
    final account = _accounts[index];
    if (!account.loaded) _fetchAccount(account, showLoading: true);
  }

  /// Selects the merged tab and pulls in whatever accounts haven't loaded yet —
  /// the comparison needs every meter's billing history.
  void switchToMergedView() {
    if (_mergedView || !canMerge) return;
    _mergedView = true;
    notifyListenersSafe();
    for (final account in _accounts) {
      if (!account.loaded) _fetchAccount(account, showLoading: true);
    }
  }

  Future<void> onRefresh({bool showLoading = false}) async {
    renewCancelToken("onRefresh");
    if (_mergedView) {
      await Future.wait(
        _accounts.map((a) => _fetchAccount(a, showLoading: showLoading)),
      );
      return;
    }
    final account = activeAccount;
    if (account != null) {
      await _fetchAccount(account, showLoading: showLoading);
    }
  }

  Future<void> _fetchAccount(
    ElectricAccount account, {
    bool showLoading = false,
  }) async {
    _fetchingUsernames.add(account.username);
    if (showLoading) _loadingUsernames.add(account.username);
    notifyListenersSafe();
    try {
      await _doFetchAccount(account);
    } finally {
      _fetchingUsernames.remove(account.username);
      _loadingUsernames.remove(account.username);
      notifyListenersSafe();
    }
  }

  Future<void> _doFetchAccount(ElectricAccount account) async {
    var res = await _service.getCustomerInfos(
      accessToken: account.accessToken,
      cancelToken: cancelToken,
    );

    // The stored token may have been revoked — try once to log in again
    // with the saved credentials before giving up.
    if (res.error?.type == ApiErrorType.unauthorized) {
      final auth = await _service.login(
        username: account.username,
        password: account.password,
        cancelToken: cancelToken,
      );
      if (auth.isError || auth.data?.accessToken == null) {
        if (auth.isCancelByUser) return;
        // A dropped connection says nothing about the password: keep the
        // account, and let the user try again.
        if (!_isLoginRejected(auth)) {
          showAppError(
            // ignore: use_build_context_synchronously
            context,
            auth.error,
            onRetry: () => _fetchAccount(account),
          );
          return;
        }
        if (identical(account, activeAccount)) await removeActiveAccount();
        // The stored password no longer works, so it isn't worth offering as a
        // shortcut — drop it (after the logout re-saved it) and make the user
        // type it again.
        await forgetSavedAccount(account);
        return;
      }
      account.accessToken = auth.data?.accessToken;
      await secureStorage.saveCpcAccounts(_accounts);
      res = await _service.getCustomerInfos(
        accessToken: account.accessToken,
        cancelToken: cancelToken,
      );
    }

    if (res.isError) {
      if (res.isCancelByUser) return;
      // ignore: use_build_context_synchronously
      showAppError(context, res.error, onRetry: () => _fetchAccount(account));
      return;
    }

    final customer = res.data?.customerCodes.firstOrNull;
    account.customer = customer;
    notifyListenersSafe();
    if (customer?.customerCode == null) return;

    final fetched = await Future.wait([
      _getUsageAlert(account, customer!.customerCode!), //
      _getCustomerDetail(account, customer.customerCode!),
      _getSpiderReadings(account, customer.customerCode!, customer.orgCode),
      _getMonthlyUsages(account, customer.customerCode!),
    ]);
    // Left unloaded when a request was cut short, so opening the account again
    // fetches it instead of showing the gaps for good.
    if (fetched.every((settled) => settled)) account.loaded = true;
    notifyListenersSafe();

    // Cache the chip info so the next app start shows real names right away.
    account.customerName = customer.customerName ?? account.customerName;
    account.contractType = account.detail?.contractType ?? account.contractType;
    await secureStorage.saveCpcAccounts(_accounts);
    await _rememberAccounts([account]);
  }

  /// Whether a detail request got its answer, even a refusal. Cancelled or never
  /// having reached the service means it is worth asking again.
  bool _isSettled(Result<Object?> result) => switch (result.error?.type) {
    ApiErrorType.cancel ||
    ApiErrorType.networkError ||
    ApiErrorType.requestTimeout ||
    ApiErrorType.maintenance => false,
    _ => true,
  };

  Future<bool> _getCustomerDetail(
    ElectricAccount account,
    String customerCode,
  ) async {
    final res = await _service.getCustomerDetail(
      customerCode,
      accessToken: account.accessToken,
      cancelToken: cancelToken,
    );
    if (res.isError) return _isSettled(res);
    account.detail = res.data;
    notifyListenersSafe();
    return true;
  }

  Future<bool> _getUsageAlert(
    ElectricAccount account,
    String customerCode,
  ) async {
    final res = await _service.getUsageAlert(
      customerCode,
      accessToken: account.accessToken,
      cancelToken: cancelToken,
    );
    if (res.isError) return _isSettled(res);
    account.usage = res.data?.electricConsumption;
    notifyListenersSafe();
    return true;
  }

  Future<bool> _getSpiderReadings(
    ElectricAccount account,
    String customerCode,
    String? orgCode,
  ) async {
    if (orgCode == null) return true;
    final res = await _service.getSpiderReadings(
      customerCode: customerCode,
      orgCode: orgCode,
      accessToken: account.accessToken,
      cancelToken: cancelToken,
    );
    if (res.isError) return _isSettled(res);
    final readings = res.data ?? [];
    readings.sort(
      (a, b) => (b.readAt ?? DateTime(0)).compareTo(a.readAt ?? DateTime(0)),
    );
    account.spiderReadings = readings;
    notifyListenersSafe();
    return true;
  }

  Future<bool> _getMonthlyUsages(
    ElectricAccount account,
    String customerCode,
  ) async {
    final res = await _service.getMonthlyUsageHistory(
      customerCode,
      accessToken: account.accessToken,
      cancelToken: cancelToken,
    );
    if (res.isError) return _isSettled(res);
    account.monthlyUsages = (res.data ?? []).reversed.toList();
    notifyListenersSafe();
    return true;
  }

  void _setStatus(ElectricStatus value) {
    _status = value;
    notifyListenersSafe();
  }
}

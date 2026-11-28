import 'dart:async';

import 'package:flutter/widgets.dart';

import 'local_store.dart';
import 'market_api.dart';
import 'models.dart';

class AppModel extends ChangeNotifier {
  AppModel(this.store, [MarketApi? marketApi])
    : marketApi = marketApi ?? MarketApi();

  final LocalStore store;
  final MarketApi marketApi;
  static const demoEnabled = bool.fromEnvironment(
    'ENABLE_DEMO_DATA',
    defaultValue: true,
  );

  bool ready = false;
  bool darkMode = false;
  bool onboardingDone = false;
  String? startupError;
  String? marketError;
  bool refreshingMarket = false;
  bool livePricesStale = true;
  List<GoldTransaction> transactions = const [];
  List<GoldProduct> liveProducts = const [];
  WorldGoldQuote? worldGold;
  Set<String> favorites = {};
  List<String> alerts = const [];
  List<GoldProduct> get products => liveProducts.isNotEmpty
      ? liveProducts
      : demoEnabled
      ? GoldProduct.demo
      : GoldProduct.liveOnly;
  GoldProduct? product(String id) {
    for (final item in products) {
      if (item.id == id) return item;
    }
    return null;
  }

  Future<void> initialize() async {
    try {
      await store.open();
      transactions = await store.transactions();
      liveProducts = store.cachedMarketProducts;
      worldGold = store.cachedWorldQuote;
      livePricesStale = store.cachedMarketPricesStale;
      favorites = store.favorites;
      alerts = store.alerts;
      darkMode = store.isDark;
      onboardingDone = store.onboardingDone;
    } catch (error) {
      startupError = 'Không thể mở kho dữ liệu cục bộ: $error';
    }
    ready = true;
    notifyListeners();
    if (marketApi.configured) unawaited(refreshMarket());
  }

  Future<void> refreshMarket() async {
    if (!marketApi.configured || refreshingMarket) return;
    refreshingMarket = true;
    marketError = null;
    notifyListeners();
    try {
      final result = await marketApi.refresh();
      if (result.products.isNotEmpty) liveProducts = result.products;
      if (result.worldQuote != null) worldGold = result.worldQuote;
      livePricesStale = result.domesticPricesStale;
      await store.saveMarketCache(
        liveProducts,
        worldGold,
        domesticPricesStale: livePricesStale,
      );
    } catch (_) {
      marketError =
          'Không thể tải giá trực tiếp. Đang giữ dữ liệu đã lưu trên thiết bị.';
    } finally {
      refreshingMarket = false;
      notifyListeners();
    }
  }

  Future<void> toggleFavorite(String id) async {
    if (favorites.contains(id)) {
      favorites.remove(id);
    } else {
      favorites.add(id);
    }
    await store.saveFavorites(favorites);
    notifyListeners();
  }

  Future<void> putTransaction(GoldTransaction transaction) async {
    await store.saveTransaction(transaction);
    transactions = await store.transactions();
    notifyListeners();
  }

  Future<void> removeTransaction(String id) async {
    await store.deleteTransaction(id);
    transactions = await store.transactions();
    notifyListeners();
  }

  Future<void> replaceLocalBackup(
    List<GoldTransaction> rows,
    Set<String> favoriteIds,
  ) async {
    await store.replaceTransactions(rows);
    await store.saveFavorites(favoriteIds);
    transactions = await store.transactions();
    favorites = favoriteIds;
    notifyListeners();
  }

  Future<void> addAlert(String value) async {
    alerts = [...alerts, value];
    await store.saveAlerts(alerts);
    notifyListeners();
  }

  Future<void> removeAlert(String value) async {
    alerts = alerts.where((item) => item != value).toList();
    await store.saveAlerts(alerts);
    notifyListeners();
  }

  Future<void> setDarkMode(bool value) async {
    darkMode = value;
    await store.saveDark(value);
    notifyListeners();
  }

  Future<void> finishOnboarding() async {
    onboardingDone = true;
    await store.saveOnboardingDone();
    notifyListeners();
  }
}

class AppScope extends InheritedNotifier<AppModel> {
  const AppScope({super.key, required AppModel model, required super.child})
    : super(notifier: model);

  static AppModel of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope was not found above this widget');
    return scope!.notifier!;
  }
}

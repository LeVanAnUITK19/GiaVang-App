import 'dart:convert';

import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

import 'models.dart';

class LocalStore {
  LocalStore._();
  static final LocalStore instance = LocalStore._();
  Database? _database;
  SharedPreferences? _preferences;

  Future<void> open() async {
    _preferences = await SharedPreferences.getInstance();
    final root = await getDatabasesPath();
    _database = await openDatabase(
      p.join(root, 'vang_viet.db'),
      version: 2,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE transactions (
            id TEXT PRIMARY KEY,
            type TEXT NOT NULL CHECK (type IN ('buy', 'sell')),
            productId TEXT NOT NULL,
            weightNanoGrams INTEGER NOT NULL CHECK (weightNanoGrams > 0),
            grossAmountVnd INTEGER NOT NULL CHECK (grossAmountVnd > 0),
            feeVnd INTEGER NOT NULL DEFAULT 0 CHECK (feeVnd >= 0),
            dateMillis INTEGER NOT NULL,
            note TEXT NOT NULL DEFAULT '',
            productName TEXT NOT NULL DEFAULT '',
            brand TEXT NOT NULL DEFAULT ''
          )
        ''');
        await db.execute(
          'CREATE INDEX transactions_date_idx ON transactions(dateMillis, id)',
        );
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute(
            "ALTER TABLE transactions ADD COLUMN productName TEXT NOT NULL DEFAULT ''",
          );
          await db.execute(
            "ALTER TABLE transactions ADD COLUMN brand TEXT NOT NULL DEFAULT ''",
          );
        }
      },
    );
  }

  Database get _db => _database ?? (throw StateError('LocalStore is not open'));
  SharedPreferences get _prefs =>
      _preferences ?? (throw StateError('LocalStore is not open'));

  Future<List<GoldTransaction>> transactions() async {
    final rows = await _db.query('transactions', orderBy: 'dateMillis, id');
    return rows.map(GoldTransaction.fromMap).toList();
  }

  Future<void> saveTransaction(GoldTransaction item) async {
    await _db.transaction((txn) async {
      await txn.insert(
        'transactions',
        item.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      final rows = await txn.query('transactions', orderBy: 'dateMillis, id');
      try {
        PortfolioCalculator.chronological(
          rows.map(GoldTransaction.fromMap).toList(),
        );
      } on FormatException {
        throw const FormatException(
          'Giao dịch này làm lịch sử vàng bị âm. Hãy kiểm tra lại ngày bán và số lượng.',
        );
      }
    });
  }

  Future<void> replaceTransactions(List<GoldTransaction> items) async {
    PortfolioCalculator.chronological(items);
    await _db.transaction((txn) async {
      await txn.delete('transactions');
      for (final item in items) {
        await txn.insert('transactions', item.toMap());
      }
    });
  }

  Future<void> deleteTransaction(String id) async {
    await _db.transaction((txn) async {
      await txn.delete('transactions', where: 'id = ?', whereArgs: [id]);
      final rows = await txn.query('transactions', orderBy: 'dateMillis, id');
      PortfolioCalculator.chronological(
        rows.map(GoldTransaction.fromMap).toList(),
      );
    });
  }

  Set<String> get favorites =>
      (_prefs.getStringList('favorites') ?? const <String>[]).toSet();
  Future<void> saveFavorites(Set<String> ids) =>
      _prefs.setStringList('favorites', ids.toList());
  List<String> get alerts => _prefs.getStringList('alerts') ?? const <String>[];
  Future<void> saveAlerts(List<String> values) =>
      _prefs.setStringList('alerts', values);
  bool get isDark => _prefs.getBool('dark_mode') ?? false;
  Future<void> saveDark(bool value) => _prefs.setBool('dark_mode', value);
  bool get onboardingDone => _prefs.getBool('onboarding_done') ?? false;
  Future<void> saveOnboardingDone() => _prefs.setBool('onboarding_done', true);
  int get savingsGoalVnd => _prefs.getInt('savings_goal_vnd') ?? 0;
  Future<void> saveSavingsGoal(int value) =>
      _prefs.setInt('savings_goal_vnd', value);
  List<GoldProduct> get cachedMarketProducts {
    final raw = _prefs.getString('market_products_cache');
    if (raw == null) return const [];
    try {
      return (jsonDecode(raw) as List)
          .map(
            (item) =>
                GoldProduct.fromJson(Map<String, dynamic>.from(item as Map)),
          )
          .toList();
    } catch (_) {
      return const [];
    }
  }

  WorldGoldQuote? get cachedWorldQuote {
    final raw = _prefs.getString('world_quote_cache');
    if (raw == null) return null;
    try {
      return WorldGoldQuote.fromJson(
        Map<String, dynamic>.from(jsonDecode(raw) as Map),
      );
    } catch (_) {
      return null;
    }
  }

  bool get cachedMarketPricesStale =>
      _prefs.getBool('market_prices_stale') ?? true;

  Future<void> saveMarketCache(
    List<GoldProduct> products,
    WorldGoldQuote? world, {
    required bool domesticPricesStale,
  }) async {
    await _prefs.setString(
      'market_products_cache',
      jsonEncode(products.map((item) => item.toJson()).toList()),
    );
    await _prefs.setBool('market_prices_stale', domesticPricesStale);
    if (world != null) {
      await _prefs.setString('world_quote_cache', jsonEncode(world.toJson()));
    }
  }

  Future<void> close() async {
    await _database?.close();
    _database = null;
  }
}

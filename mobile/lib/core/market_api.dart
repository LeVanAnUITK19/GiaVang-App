import 'package:dio/dio.dart';

import 'models.dart';

class MarketRefreshResult {
  const MarketRefreshResult({
    required this.products,
    required this.worldQuote,
    required this.domesticPricesStale,
  });
  final List<GoldProduct> products;
  final WorldGoldQuote? worldQuote;
  final bool domesticPricesStale;
}

class MarketHistoryPoint {
  const MarketHistoryPoint({required this.observedAt, required this.price});
  final DateTime observedAt;
  final int price;
}

class MarketApi {
  MarketApi()
    : _dio = Dio(
        BaseOptions(
          connectTimeout: const Duration(seconds: 7),
          receiveTimeout: const Duration(seconds: 7),
          sendTimeout: const Duration(seconds: 7),
          headers: const {'Accept': 'application/json'},
        ),
      );
  static const baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: '',
  );
  final Dio _dio;
  bool get configured => baseUrl.trim().isNotEmpty;

  Future<MarketRefreshResult> refresh() async {
    if (!configured) {
      return const MarketRefreshResult(
        products: [],
        worldQuote: null,
        domesticPricesStale: true,
      );
    }
    _dio.options.baseUrl = '${baseUrl.replaceFirst(RegExp(r'/+$'), '')}/';
    final results = await Future.wait<Response<dynamic>>([
      _dio.get<dynamic>('gold/prices'),
      _dio.get<dynamic>('world/gold'),
    ]);
    final domestic = _map(results[0].data);
    final domesticMeta = domestic['meta'] is Map
        ? _map(domestic['meta'])
        : const <String, dynamic>{};
    final domesticPricesStale = domesticMeta['isStale'] as bool? ?? true;
    final rows = domestic['data'] is Map
        ? _map(domestic['data'])['items']
        : null;
    final products = <GoldProduct>[];
    if (rows is List) {
      for (final row in rows) {
        if (row is! Map) continue;
        final item = _map(row);
        final product = item['product'] is Map
            ? _map(item['product'])
            : const <String, dynamic>{};
        final price = item['price'] is Map
            ? _map(item['price'])
            : const <String, dynamic>{};
        final buy = _integer(price['buyPriceVndPerLuong']);
        final sell = _integer(price['sellPriceVndPerLuong']);
        if (buy == null || sell == null || buy <= 0 || sell <= 0) continue;
        final updatedAt = price['providerTimestamp'] ?? price['collectedAt'];
        products.add(
          GoldProduct(
            id: product['productId'] as String? ?? '',
            name: product['name'] as String? ?? 'Sản phẩm vàng',
            brand: product['brand'] as String? ?? 'Khác',
            category: product['category'] as String? ?? 'Vàng khác',
            buyPerLuong: buy,
            sellPerLuong: sell,
            change: _integer(price['changeVnd']) ?? 0,
            icon: 0xe3ee,
            source: price['sourceId'] as String? ?? 'Nguồn dữ liệu đã cấu hình',
            currency: price['currency'] as String? ?? 'VND',
            unit: price['unit'] as String? ?? 'lượng',
            region: product['region'] as String? ?? 'national',
            updatedAt: updatedAt is String
                ? DateTime.tryParse(updatedAt)
                : null,
          ),
        );
      }
    }
    final worldEnvelope = _map(results[1].data);
    final worldData = worldEnvelope['data'] is Map
        ? _map(worldEnvelope['data'])
        : const <String, dynamic>{};
    final meta = worldEnvelope['meta'] is Map
        ? _map(worldEnvelope['meta'])
        : const <String, dynamic>{};
    WorldGoldQuote? world;
    if (worldData['price'] != null) {
      world = WorldGoldQuote(
        price: _integer(worldData['price']),
        currency: worldData['currency'] as String? ?? 'VND',
        unit: worldData['unit'] as String? ?? 'troy_ounce',
        sourceId: worldData['sourceId'] as String? ?? '',
        sourceUrl: worldData['sourceUrl'] as String? ?? '',
        updatedAt: meta['updatedAt'] is String
            ? DateTime.tryParse(meta['updatedAt'] as String)
            : null,
        isStale: meta['isStale'] as bool? ?? true,
      );
    }
    return MarketRefreshResult(
      products: products,
      worldQuote: world,
      domesticPricesStale: domesticPricesStale,
    );
  }

  Future<List<MarketHistoryPoint>> fetchHistory(
    String productId, {
    required int days,
    required bool selling,
  }) async {
    final response = await _dio.get<dynamic>(
      'gold/prices/${Uri.encodeComponent(productId)}/history',
      queryParameters: {'days': days, 'limit': 500},
    );
    final envelope = _map(response.data);
    final rows = envelope['data'];
    if (rows is! List) return const [];
    final points = <MarketHistoryPoint>[];
    for (final row in rows) {
      if (row is! Map) continue;
      final item = _map(row);
      final rawPrice = _integer(
        selling
            ? (item['sellPriceVndPerLuong'] ?? item['price'])
            : (item['buyPriceVndPerLuong'] ?? item['price']),
      );
      final observedAt = item['observedAt'] is String
          ? DateTime.tryParse(item['observedAt'] as String)
          : null;
      if (rawPrice == null || rawPrice <= 0 || observedAt == null) continue;
      points.add(MarketHistoryPoint(observedAt: observedAt, price: rawPrice));
    }
    points.sort((a, b) => a.observedAt.compareTo(b.observedAt));
    return points;
  }

  static Map<String, dynamic> _map(Object? value) =>
      value is Map<String, dynamic>
      ? value
      : value is Map
      ? value.map((key, value) => MapEntry(key.toString(), value))
      : <String, dynamic>{};
  static int? _integer(Object? value) => value is num
      ? value.round()
      : value is String
      ? int.tryParse(value)
      : null;
}

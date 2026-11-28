const int nanoGramsPerLuong = 3750000000;

class GoldProduct {
  const GoldProduct({
    required this.id,
    required this.name,
    required this.brand,
    required this.category,
    required this.buyPerLuong,
    required this.sellPerLuong,
    required this.change,
    required this.icon,
    required this.source,
    this.currency = 'VND',
    this.unit = 'lượng',
    this.region = 'national',
    this.updatedAt,
  });

  final String id;
  final String name;
  final String brand;
  final String category;
  final int buyPerLuong;
  final int sellPerLuong;
  final int change;
  final String source;
  final String currency;
  final String unit;
  final String region;
  final int icon;
  final DateTime? updatedAt;

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'brand': brand,
    'category': category,
    'buy': buyPerLuong,
    'sell': sellPerLuong,
    'change': change,
    'icon': icon,
    'source': source,
    'currency': currency,
    'unit': unit,
    'region': region,
    'updatedAt': updatedAt?.toIso8601String(),
  };
  factory GoldProduct.fromJson(Map<String, dynamic> json) => GoldProduct(
    id: json['id'] as String,
    name: json['name'] as String,
    brand: json['brand'] as String,
    category: json['category'] as String,
    buyPerLuong: json['buy'] as int,
    sellPerLuong: json['sell'] as int,
    change: json['change'] as int? ?? 0,
    icon: json['icon'] as int? ?? 0xe3ee,
    source: json['source'] as String? ?? 'Không rõ nguồn',
    currency: json['currency'] as String? ?? 'VND',
    unit: json['unit'] as String? ?? 'lượng',
    region: json['region'] as String? ?? 'national',
    updatedAt: json['updatedAt'] is String
        ? DateTime.tryParse(json['updatedAt'] as String)
        : null,
  );

  static const demo = <GoldProduct>[
    GoldProduct(
      id: 'sjc-bar',
      name: 'Vàng miếng SJC',
      brand: 'SJC',
      category: 'Vàng miếng',
      buyPerLuong: 119300000,
      sellPerLuong: 120300000,
      change: 300000,
      icon: 0xe3ee,
      source: 'Dữ liệu minh họa',
    ),
    GoldProduct(
      id: 'sjc-ring',
      name: 'Nhẫn SJC 9999',
      brand: 'SJC',
      category: 'Vàng nhẫn 9999',
      buyPerLuong: 118700000,
      sellPerLuong: 119700000,
      change: 400000,
      icon: 0xe3ee,
      source: 'Dữ liệu minh họa',
    ),
    GoldProduct(
      id: 'doji-bar',
      name: 'Vàng miếng DOJI',
      brand: 'DOJI',
      category: 'Vàng miếng',
      buyPerLuong: 119200000,
      sellPerLuong: 120200000,
      change: 300000,
      icon: 0xe3ee,
      source: 'Dữ liệu minh họa',
    ),
    GoldProduct(
      id: 'pnj-bar',
      name: 'Vàng miếng PNJ',
      brand: 'PNJ',
      category: 'Vàng miếng',
      buyPerLuong: 119300000,
      sellPerLuong: 120300000,
      change: 300000,
      icon: 0xe3ee,
      source: 'Dữ liệu minh họa',
    ),
    GoldProduct(
      id: 'btmc-bar',
      name: 'Vàng Thăng Long',
      brand: 'BTMC',
      category: 'Vàng miếng',
      buyPerLuong: 119250000,
      sellPerLuong: 120250000,
      change: 250000,
      icon: 0xe3ee,
      source: 'Dữ liệu minh họa',
    ),
    GoldProduct(
      id: 'phuquy-ring',
      name: 'Nhẫn tròn Phú Quý',
      brand: 'Phú Quý',
      category: 'Vàng nhẫn 9999',
      buyPerLuong: 119200000,
      sellPerLuong: 120200000,
      change: 400000,
      icon: 0xe3ee,
      source: 'Dữ liệu minh họa',
    ),
  ];

  static const liveOnly = <GoldProduct>[];
}

class WorldGoldQuote {
  const WorldGoldQuote({
    required this.price,
    required this.currency,
    required this.unit,
    required this.sourceId,
    required this.sourceUrl,
    required this.updatedAt,
    required this.isStale,
  });
  final int? price;
  final String currency;
  final String unit;
  final String sourceId;
  final String sourceUrl;
  final DateTime? updatedAt;
  final bool isStale;
  Map<String, Object?> toJson() => {
    'price': price,
    'currency': currency,
    'unit': unit,
    'sourceId': sourceId,
    'sourceUrl': sourceUrl,
    'updatedAt': updatedAt?.toIso8601String(),
    'isStale': isStale,
  };
  factory WorldGoldQuote.fromJson(Map<String, dynamic> json) => WorldGoldQuote(
    price: json['price'] as int?,
    currency: json['currency'] as String? ?? 'VND',
    unit: json['unit'] as String? ?? 'troy_ounce',
    sourceId: json['sourceId'] as String? ?? '',
    sourceUrl: json['sourceUrl'] as String? ?? '',
    updatedAt: json['updatedAt'] == null
        ? null
        : DateTime.tryParse(json['updatedAt'] as String),
    isStale: json['isStale'] as bool? ?? true,
  );
}

enum TradeType { buy, sell }

class GoldTransaction {
  const GoldTransaction({
    required this.id,
    required this.type,
    required this.productId,
    required this.weightNanoGrams,
    required this.grossAmountVnd,
    required this.feeVnd,
    required this.date,
    this.note = '',
    this.productName = '',
    this.brand = '',
  });

  final String id;
  final TradeType type;
  final String productId;
  final int weightNanoGrams;
  final int grossAmountVnd;
  final int feeVnd;
  final DateTime date;
  final String note;
  final String productName;
  final String brand;

  Map<String, Object?> toMap() => {
    'id': id,
    'type': type.name,
    'productId': productId,
    'weightNanoGrams': weightNanoGrams,
    'grossAmountVnd': grossAmountVnd,
    'feeVnd': feeVnd,
    'dateMillis': date.millisecondsSinceEpoch,
    'note': note,
    'productName': productName,
    'brand': brand,
  };

  factory GoldTransaction.fromMap(Map<String, Object?> map) => GoldTransaction(
    id: map['id']! as String,
    type: TradeType.values.byName(map['type']! as String),
    productId: map['productId']! as String,
    weightNanoGrams: map['weightNanoGrams']! as int,
    grossAmountVnd: map['grossAmountVnd']! as int,
    feeVnd: map['feeVnd']! as int,
    date: DateTime.fromMillisecondsSinceEpoch(map['dateMillis']! as int),
    note: map['note'] as String? ?? '',
    productName: map['productName'] as String? ?? '',
    brand: map['brand'] as String? ?? '',
  );
}

class HoldingPosition {
  const HoldingPosition({
    required this.productId,
    required this.weightNanoGrams,
    required this.costBasisVnd,
    required this.realizedProfitVnd,
  });

  final String productId;
  final int weightNanoGrams;
  final int costBasisVnd;
  final int realizedProfitVnd;

  int marketValue(int sellPricePerLuong) =>
      (weightNanoGrams * sellPricePerLuong + nanoGramsPerLuong ~/ 2) ~/
      nanoGramsPerLuong;

  int unrealizedProfitAt(int sellPricePerLuong) =>
      marketValue(sellPricePerLuong) - costBasisVnd;
  double returnPercentAt(int sellPricePerLuong) => costBasisVnd == 0
      ? 0
      : (unrealizedProfitAt(sellPricePerLuong) * 100 / costBasisVnd);
}

class PortfolioCalculator {
  static List<GoldTransaction> chronological(List<GoldTransaction> rows) {
    final result = [...rows]
      ..sort((a, b) {
        final byDate = a.date.compareTo(b.date);
        return byDate == 0 ? a.id.compareTo(b.id) : byDate;
      });
    final weights = <String, int>{};
    for (final row in result) {
      final current = weights[row.productId] ?? 0;
      final next = row.type == TradeType.buy
          ? current + row.weightNanoGrams
          : current - row.weightNanoGrams;
      if (row.type == TradeType.sell && next < 0) {
        throw FormatException(
          'Không thể bán vượt số vàng đang có: ${row.productId}.',
        );
      }
      weights[row.productId] = next;
    }
    return result;
  }

  static List<HoldingPosition> positions(List<GoldTransaction> transactions) {
    final rows = chronological(transactions);
    final weights = <String, int>{};
    final costs = <String, int>{};
    final realized = <String, int>{};
    for (final row in rows) {
      final weight = weights[row.productId] ?? 0;
      final cost = costs[row.productId] ?? 0;
      if (row.type == TradeType.buy) {
        weights[row.productId] = weight + row.weightNanoGrams;
        costs[row.productId] = cost + row.grossAmountVnd + row.feeVnd;
      } else if (weight > 0) {
        final costRemoved =
            (cost * row.weightNanoGrams + weight ~/ 2) ~/ weight;
        final proceeds = row.grossAmountVnd - row.feeVnd;
        weights[row.productId] = weight - row.weightNanoGrams;
        costs[row.productId] = cost - costRemoved;
        realized[row.productId] =
            (realized[row.productId] ?? 0) + proceeds - costRemoved;
      }
    }
    return weights.entries
        .where((entry) => entry.value > 0)
        .map(
          (entry) => HoldingPosition(
            productId: entry.key,
            weightNanoGrams: entry.value,
            costBasisVnd: costs[entry.key] ?? 0,
            realizedProfitVnd: realized[entry.key] ?? 0,
          ),
        )
        .toList();
  }
}

int parseMoney(String raw) {
  final normalized = raw
      .trim()
      .replaceAll('.', '')
      .replaceAll(',', '')
      .replaceAll(RegExp(r'[^0-9-]'), '');
  return int.tryParse(normalized) ?? 0;
}

int parseScaledDecimal(String raw, {required int scale}) {
  final value = raw.trim().replaceAll(',', '.');
  final match = RegExp(r'^([+-]?)(\d+)(?:\.(\d*))?$').firstMatch(value);
  if (match == null) return 0;
  final whole = int.parse(match.group(2)!);
  final fraction = (match.group(3) ?? '').padRight(
    scale.toString().length - 1,
    '0',
  );
  final decimals = scale == 1
      ? 0
      : int.parse(fraction.substring(0, scale.toString().length - 1));
  final result = whole * scale + decimals;
  return match.group(1) == '-' ? -result : result;
}

String formatQuantity(int nanoGrams, {String unit = 'lượng'}) {
  const unitFactors = {
    'lượng': 3750000000,
    'chỉ': 375000000,
    'phân': 37500000,
    'g': 100000000,
    'oz': 3110347680,
  };
  final factor = unitFactors[unit] ?? nanoGramsPerLuong;
  final scaled = (nanoGrams * 100 + factor ~/ 2) ~/ factor;
  final whole = scaled ~/ 100;
  final decimal = scaled % 100;
  return decimal == 0
      ? '$whole $unit'
      : '$whole,${decimal.toString().padLeft(2, '0').replaceFirst(RegExp(r'0+$'), '')} $unit';
}

int roundedWeightedCost(int costBasis, int soldWeight, int currentWeight) =>
    currentWeight == 0
    ? 0
    : (costBasis * soldWeight + currentWeight ~/ 2) ~/ currentWeight;

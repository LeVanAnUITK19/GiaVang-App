import 'package:flutter_test/flutter_test.dart';
import 'package:vang_viet/core/models.dart';

void main() {
  group('PortfolioCalculator', () {
    test('uses weighted average cost for a partial sale', () {
      final rows = [
        GoldTransaction(
          id: 'buy',
          type: TradeType.buy,
          productId: 'sjc-bar',
          weightNanoGrams: nanoGramsPerLuong,
          grossAmountVnd: 120000000,
          feeVnd: 1000000,
          date: DateTime(2025, 1, 1),
        ),
        GoldTransaction(
          id: 'sell',
          type: TradeType.sell,
          productId: 'sjc-bar',
          weightNanoGrams: nanoGramsPerLuong ~/ 2,
          grossAmountVnd: 70000000,
          feeVnd: 1000000,
          date: DateTime(2025, 1, 2),
        ),
      ];

      final position = PortfolioCalculator.positions(rows).single;
      expect(position.weightNanoGrams, nanoGramsPerLuong ~/ 2);
      expect(position.costBasisVnd, 60500000);
      expect(position.realizedProfitVnd, 8500000);
    });

    test('rejects sales before enough gold has been purchased', () {
      final sale = GoldTransaction(
        id: 'sell',
        type: TradeType.sell,
        productId: 'sjc-bar',
        weightNanoGrams: 1,
        grossAmountVnd: 100,
        feeVnd: 0,
        date: DateTime(2025, 1, 1),
      );
      expect(
        () => PortfolioCalculator.chronological([sale]),
        throwsFormatException,
      );
    });
  });

  test(
    'converts common Vietnamese gold units without floating point values',
    () {
      expect(formatQuantity(nanoGramsPerLuong), '1 lượng');
      expect(formatQuantity(nanoGramsPerLuong, unit: 'chỉ'), '10 chỉ');
      expect(parseScaledDecimal('1,25', scale: 10000), 12500);
    },
  );
}

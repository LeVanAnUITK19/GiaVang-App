import 'package:flutter/material.dart';

import '../../core/app_state.dart';
import '../../core/design.dart';
import '../../core/models.dart';
import '../utilities/utility_pages.dart';
import 'transaction_form.dart';
import 'transaction_history_screen.dart';

class PortfolioScreen extends StatefulWidget {
  const PortfolioScreen({super.key});
  @override
  State<PortfolioScreen> createState() => _PortfolioScreenState();
}

class _PortfolioScreenState extends State<PortfolioScreen> {
  bool _hidden = false;

  @override
  Widget build(BuildContext context) {
    final model = AppScope.of(context);
    final positions = PortfolioCalculator.positions(model.transactions);
    var totalValue = 0;
    var totalCost = 0;
    var totalWeight = 0;
    var realized = 0;
    var valuesAvailable = true;
    for (final position in positions) {
      final product = model.product(position.productId);
      if (product == null) {
        valuesAvailable = false;
      } else {
        totalValue += position.marketValue(product.sellPerLuong);
      }
      totalCost += position.costBasisVnd;
      totalWeight += position.weightNanoGrams;
      realized += position.realizedProfitVnd;
    }
    final unrealized = valuesAvailable ? totalValue - totalCost : null;
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(17, 13, 17, 22),
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Tài sản của tôi',
                  style: TextStyle(fontSize: 23, fontWeight: FontWeight.w900),
                ),
              ),
              IconButton(
                tooltip: 'Hiệu quả đầu tư',
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const InvestmentPerformanceScreen(),
                  ),
                ),
                icon: const Icon(Icons.query_stats_rounded),
              ),
            ],
          ),
          _summaryCard(
            context,
            totalValue,
            totalCost,
            totalWeight,
            unrealized,
            realized,
            valuesAvailable,
          ),
          const SectionTitle(
            'Danh mục tài sản',
            action: 'Lịch sử',
            onAction: null,
          ),
          if (positions.isEmpty)
            VVCard(
              padding: const EdgeInsets.all(19),
              child: Column(
                children: [
                  const Icon(
                    Icons.account_balance_wallet_outlined,
                    color: gold,
                    size: 36,
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Bạn chưa có tài sản vàng nào.',
                    style: TextStyle(fontWeight: FontWeight.w900),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Thêm giao dịch đầu tiên để bắt đầu theo dõi.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: secondaryText, fontSize: 12),
                  ),
                  const SizedBox(height: 11),
                  FilledButton.icon(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const AddTransactionScreen(),
                      ),
                    ),
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('Thêm giao dịch'),
                  ),
                ],
              ),
            )
          else
            ...positions.map(
              (position) => Padding(
                padding: const EdgeInsets.only(top: 8),
                child: _holdingCard(context, model, position),
              ),
            ),
          const SectionTitle(
            'Hiệu quả đầu tư',
            action: 'Xem chi tiết',
            onAction: null,
          ),
          VVCard(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const InvestmentPerformanceScreen(),
              ),
            ),
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                const Icon(Icons.bar_chart_rounded, color: gold),
                const SizedBox(width: 9),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Lãi/lỗ và tỷ suất sinh lời',
                        style: TextStyle(fontWeight: FontWeight.w800),
                      ),
                      SizedBox(height: 3),
                      Text(
                        'Theo dõi hiệu quả danh mục',
                        style: TextStyle(color: secondaryText, fontSize: 11),
                      ),
                    ],
                  ),
                ),
                Text(
                  unrealized == null
                      ? '—'
                      : '${unrealized >= 0 ? '+' : ''}${formatMoney(unrealized)} đ',
                  style: TextStyle(
                    color: unrealized == null
                        ? secondaryText
                        : unrealized >= 0
                        ? positive
                        : negative,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const Icon(Icons.chevron_right_rounded),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const TransactionHistoryScreen(),
                    ),
                  ),
                  icon: const Icon(Icons.receipt_long_outlined),
                  label: const Text('Lịch sử giao dịch'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const PortfolioReportScreen(),
                    ),
                  ),
                  icon: const Icon(Icons.ios_share_rounded),
                  label: const Text('Xuất báo cáo'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 49,
            child: FilledButton.icon(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AddTransactionScreen()),
              ),
              icon: const Icon(Icons.add_card_rounded),
              label: const Text('Thêm giao dịch'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _summaryCard(
    BuildContext context,
    int value,
    int cost,
    int weight,
    int? profit,
    int realized,
    bool valuesAvailable,
  ) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(20),
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFB87500), Color(0xFF714000)],
      ),
      boxShadow: [
        BoxShadow(
          color: darkGold.withValues(alpha: .22),
          blurRadius: 15,
          offset: const Offset(0, 6),
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Tổng giá trị hiện tại',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            IconButton(
              visualDensity: VisualDensity.compact,
              onPressed: () => setState(() => _hidden = !_hidden),
              icon: Icon(
                _hidden
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                color: Colors.white,
              ),
            ),
          ],
        ),
        Text(
          _hidden
              ? '••••••••••'
              : valuesAvailable
              ? '${formatMoney(value)} đ'
              : 'Chưa có giá cập nhật',
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w900,
            fontSize: 25,
          ),
        ),
        const SizedBox(height: 7),
        Row(
          children: [
            Icon(
              profit == null
                  ? Icons.info_outline
                  : profit >= 0
                  ? Icons.arrow_upward_rounded
                  : Icons.arrow_downward_rounded,
              size: 14,
              color: Colors.white,
            ),
            const SizedBox(width: 4),
            Text(
              _hidden
                  ? '••••••'
                  : profit == null
                  ? 'Chưa có dữ liệu giá hiện tại'
                  : '${profit >= 0 ? '+' : ''}${formatMoney(profit)} đ',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 12,
              ),
            ),
            const Spacer(),
            if (AppModel.demoEnabled && valuesAvailable)
              const Text(
                'GIÁ MINH HỌA',
                style: TextStyle(
                  fontSize: 9,
                  color: Colors.white70,
                  fontWeight: FontWeight.w800,
                ),
              ),
          ],
        ),
        const Divider(height: 23, color: Colors.white30),
        Row(
          children: [
            Expanded(
              child: _summaryMetric(
                'Tổng vốn còn lại',
                _hidden ? '••••••' : '${formatMoney(cost)} đ',
              ),
            ),
            Expanded(
              child: _summaryMetric(
                'Tổng lượng vàng',
                _hidden ? '••••' : formatQuantity(weight),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: _summaryMetric(
                'Lãi/lỗ đã thực hiện',
                _hidden ? '••••••' : '${formatMoney(realized)} đ',
              ),
            ),
            Expanded(
              child: _summaryMetric(
                'Sản phẩm',
                '${PortfolioCalculator.positions(AppScope.of(context).transactions).length}',
              ),
            ),
          ],
        ),
      ],
    ),
  );

  Widget _summaryMetric(String title, String value) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(title, style: const TextStyle(color: Colors.white70, fontSize: 10)),
      const SizedBox(height: 3),
      Text(
        value,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w900,
          fontSize: 13,
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    ],
  );

  Widget _holdingCard(
    BuildContext context,
    AppModel model,
    HoldingPosition position,
  ) {
    final product = model.product(position.productId);
    final current = product == null
        ? null
        : position.marketValue(product.sellPerLuong);
    final profit = current == null ? null : current - position.costBasisVnd;
    return VVCard(
      padding: const EdgeInsets.fromLTRB(12, 12, 10, 12),
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => AssetDetailScreen(position: position),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: champagne,
              borderRadius: BorderRadius.circular(13),
            ),
            child: const Icon(Icons.circle, color: gold),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product?.name ?? _customLabel(model, position.productId),
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '${formatQuantity(position.weightNanoGrams)} · Giá vốn ${formatMoney(position.costBasisVnd)} đ',
                  style: const TextStyle(fontSize: 10, color: secondaryText),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                current == null ? '—' : '${formatMoney(current)} đ',
                style: const TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                profit == null
                    ? 'Giá chưa có'
                    : '${profit >= 0 ? '+' : ''}${formatMoney(profit)} đ',
                style: TextStyle(
                  color: profit == null
                      ? secondaryText
                      : profit >= 0
                      ? positive
                      : negative,
                  fontWeight: FontWeight.w800,
                  fontSize: 10,
                ),
              ),
            ],
          ),
          const Icon(
            Icons.chevron_right_rounded,
            size: 18,
            color: secondaryText,
          ),
        ],
      ),
    );
  }
}

class AssetDetailScreen extends StatelessWidget {
  const AssetDetailScreen({super.key, required this.position});
  final HoldingPosition position;

  @override
  Widget build(BuildContext context) {
    final model = AppScope.of(context);
    final product = model.product(position.productId);
    final value = product == null
        ? null
        : position.marketValue(product.sellPerLuong);
    final profit = value == null ? null : value - position.costBasisVnd;
    final avgCost = position.weightNanoGrams == 0
        ? 0
        : (position.costBasisVnd * nanoGramsPerLuong +
                  position.weightNanoGrams ~/ 2) ~/
              position.weightNanoGrams;
    return Scaffold(
      appBar: AppBar(title: const Text('Chi tiết tài sản')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          VVCard(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                const VangVietLogo(size: 48),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product?.name ??
                            _customLabel(model, position.productId),
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      Text(
                        product?.brand ??
                            _customBrand(model, position.productId),
                        style: const TextStyle(
                          color: secondaryText,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SectionTitle('Thông tin danh mục'),
          VVCard(
            padding: const EdgeInsets.all(15),
            child: Column(
              children: [
                _info('Tổng lượng', formatQuantity(position.weightNanoGrams)),
                _info(
                  'Tổng vốn còn lại',
                  '${formatMoney(position.costBasisVnd)} đ',
                ),
                _info('Giá mua trung bình', '${formatMoney(avgCost)} đ/lượng'),
                _info(
                  'Giá hiện tại',
                  product == null
                      ? 'Chưa có dữ liệu'
                      : '${formatMoney(product.sellPerLuong)} đ/lượng',
                ),
                _info(
                  'Giá trị hiện tại',
                  value == null ? 'Chưa có dữ liệu' : '${formatMoney(value)} đ',
                ),
                _info(
                  'Lãi/lỗ chưa thực hiện',
                  profit == null
                      ? '—'
                      : '${profit >= 0 ? '+' : ''}${formatMoney(profit)} đ',
                ),
                _info(
                  'Lãi/lỗ đã thực hiện',
                  '${formatMoney(position.realizedProfitVnd)} đ',
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => AddTransactionScreen(
                        initialProductId: position.productId,
                      ),
                    ),
                  ),
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Giao dịch'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const TransactionHistoryScreen(),
                    ),
                  ),
                  icon: const Icon(Icons.receipt_long_outlined),
                  label: const Text('Lịch sử'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _info(String title, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 7),
    child: Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(color: secondaryText, fontSize: 12),
          ),
        ),
        Text(
          value,
          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12),
        ),
      ],
    ),
  );
}

String _customLabel(AppModel model, String id) {
  final rows = model.transactions.where((t) => t.productId == id);
  return rows.isEmpty || rows.first.productName.isEmpty
      ? 'Vàng tự nhập'
      : rows.first.productName;
}

String _customBrand(AppModel model, String id) {
  final rows = model.transactions.where((t) => t.productId == id);
  return rows.isEmpty || rows.first.brand.isEmpty
      ? 'Thông tin giá chưa có'
      : rows.first.brand;
}

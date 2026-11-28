import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/app_state.dart';
import '../../core/design.dart';
import '../charts/chart_screen.dart';
import '../portfolio/transaction_form.dart';
import '../utilities/utility_pages.dart';

class GoldDetailScreen extends StatelessWidget {
  const GoldDetailScreen({super.key, required this.productId});
  final String productId;

  @override
  Widget build(BuildContext context) {
    final model = AppScope.of(context);
    final showDemoHistory = model.liveProducts.isEmpty && AppModel.demoEnabled;
    final product = model.product(productId);
    if (product == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Chi tiết giá vàng')),
        body: const Center(
          child: Padding(
            padding: EdgeInsets.all(28),
            child: Text(
              'Sản phẩm chưa có dữ liệu. Hãy kết nối nguồn giá đã xác thực.',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: const Text('Chi tiết giá vàng'),
        actions: [
          IconButton(
            tooltip: 'Chia sẻ giá',
            onPressed: () async {
              await Clipboard.setData(
                ClipboardData(
                  text:
                      '${product.name}: mua ${formatMoney(product.buyPerLuong)} đ/lượng, bán ${formatMoney(product.sellPerLuong)} đ/lượng • Vàng Việt • ${product.source}',
                ),
              );
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Đã sao chép tóm tắt giá vàng.'),
                  ),
                );
              }
            },
            icon: const Icon(Icons.ios_share_rounded),
          ),
          IconButton(
            tooltip: 'Yêu thích',
            onPressed: () => model.toggleFavorite(product.id),
            icon: Icon(
              model.favorites.contains(product.id)
                  ? Icons.favorite_rounded
                  : Icons.favorite_border_rounded,
              color: model.favorites.contains(product.id) ? negative : null,
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 3, 18, 26),
        children: [
          VVCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 43,
                      height: 43,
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
                            product.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 16,
                            ),
                          ),
                          Text(
                            '${product.brand} · ${product.category} · 9999',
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
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: _priceBox(
                        context,
                        'Mua vào',
                        product.buyPerLuong,
                        positive,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _priceBox(
                        context,
                        'Bán ra',
                        product.sellPerLuong,
                        negative,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Icon(
                      product.change < 0
                          ? Icons.trending_down_rounded
                          : Icons.trending_up_rounded,
                      size: 17,
                      color: product.change < 0 ? negative : positive,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      '${formatSignedMoney(product.change)} đ',
                      style: TextStyle(
                        color: product.change < 0 ? negative : positive,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      product.change == 0
                          ? 'Chưa có biến động'
                          : 'so với lần trước',
                      style: TextStyle(fontSize: 11, color: secondaryText),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SectionTitle('Thông tin giá'),
          VVCard(
            padding: const EdgeInsets.all(15),
            child: Column(
              children: [
                _detailRow('Loại vàng', product.category),
                _detailRow('Thương hiệu', product.brand),
                _detailRow(
                  'Chênh lệch mua – bán',
                  '${formatMoney(product.sellPerLuong - product.buyPerLuong)} đ/lượng',
                ),
                _detailRow('Khu vực', 'Toàn quốc'),
                _detailRow(
                  'Cập nhật',
                  product.updatedAt == null
                      ? product.source == 'Dữ liệu minh họa'
                            ? 'Dữ liệu minh họa'
                            : 'Nguồn chưa cung cấp thời gian'
                      : _formatDate(product.updatedAt!.toLocal()),
                ),
                _detailRow('Nguồn dữ liệu', product.source),
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: champagne.withValues(alpha: .6),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    showDemoHistory
                        ? 'Thông tin minh họa để xem giao diện. Không sử dụng làm giá giao dịch.'
                        : 'Giá tham khảo từ ${product.source}. Hãy kiểm tra lại với đơn vị kinh doanh trước khi giao dịch.',
                    style: TextStyle(
                      color: darkGold,
                      fontSize: 11,
                      height: 1.35,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SectionTitle(
            'Xu hướng tham khảo',
            action: 'Mở biểu đồ',
            onAction: null,
          ),
          VVCard(
            padding: const EdgeInsets.all(12),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ChartDetailScreen(productId: product.id),
              ),
            ),
            child: Column(
              children: [
                SizedBox(
                  height: 100,
                  child: GoldLineChart(
                    values: showDemoHistory ? demoSjcHistory : null,
                    height: 100,
                    showGrid: false,
                  ),
                ),
                const SizedBox(height: 3),
                Row(
                  children: [
                    Text(
                      showDemoHistory ? '7 ngày · minh họa' : 'Lịch sử chưa có',
                      style: TextStyle(color: secondaryText, fontSize: 11),
                    ),
                    const Spacer(),
                    Text(
                      '${formatSignedMoney(product.change)} đ',
                      style: TextStyle(
                        color: product.change < 0 ? negative : positive,
                        fontWeight: FontWeight.w800,
                        fontSize: 12,
                      ),
                    ),
                    const Icon(Icons.chevron_right_rounded, color: gold),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 49,
            child: FilledButton.icon(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ChartDetailScreen(productId: product.id),
                ),
              ),
              icon: const Icon(Icons.show_chart_rounded),
              label: const Text('Xem biểu đồ và lịch sử giá'),
            ),
          ),
          const SizedBox(height: 9),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          PriceAlertsScreen(initialProductId: product.id),
                    ),
                  ),
                  icon: const Icon(Icons.notifications_active_outlined),
                  label: const Text('Tạo cảnh báo'),
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          GoldCalculatorScreen(initialProductId: product.id),
                    ),
                  ),
                  icon: const Icon(Icons.calculate_outlined),
                  label: const Text('Tính giá'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),
          SizedBox(
            height: 47,
            child: FilledButton.tonalIcon(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      AddTransactionScreen(initialProductId: product.id),
                ),
              ),
              icon: const Icon(Icons.add_card_rounded),
              label: const Text('Thêm vào tài sản'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _priceBox(
    BuildContext context,
    String title,
    int price,
    Color accent,
  ) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: accent.withValues(alpha: .09),
      borderRadius: BorderRadius.circular(14),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            color: accent,
            fontSize: 12,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          formatMoney(price),
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
        ),
        const Text(
          'đồng/lượng',
          style: TextStyle(fontSize: 10, color: secondaryText),
        ),
        const SizedBox(height: 5),
        Text(
          price == 0 ? 'Chưa có giá' : 'Giá tham khảo',
          style: TextStyle(
            color: accent,
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    ),
  );

  Widget _detailRow(String title, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 7),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(color: secondaryText, fontSize: 12),
          ),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
          ),
        ),
      ],
    ),
  );

  String _formatDate(DateTime date) {
    String d(int n) => n.toString().padLeft(2, '0');
    return '${d(date.hour)}:${d(date.minute)}, ${d(date.day)}/${d(date.month)}/${date.year}';
  }
}

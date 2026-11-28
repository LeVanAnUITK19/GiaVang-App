import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/app_state.dart';
import '../../core/design.dart';
import '../../core/models.dart';
import '../prices/gold_detail_screen.dart';
import '../prices/prices_screen.dart';
import '../utilities/utility_pages.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _featured = 0;
  bool _portfolioInviteVisible = true;
  late final PageController _controller = PageController(viewportFraction: .94);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final model = AppScope.of(context);
    final products = model.products;
    final showDemoHistory = model.liveProducts.isEmpty && AppModel.demoEnabled;
    return SafeArea(
      child: RefreshIndicator(
        color: gold,
        onRefresh: () async {
          if (model.marketApi.configured) {
            await model.refreshMarket();
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Chưa kết nối nguồn dữ liệu trực tiếp.'),
              ),
            );
          }
        },
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(18, 11, 18, 24),
              sliver: SliverList.list(
                children: [
                  Row(
                    children: [
                      const VangVietLogo(size: 42),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Vàng Việt',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            Text(
                              'Theo dõi giá vàng • Quản lý tài sản',
                              style: TextStyle(
                                fontSize: 11,
                                color: Theme.of(context).hintColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Cảnh báo giá',
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const PriceAlertsScreen(),
                          ),
                        ),
                        icon: const Icon(Icons.notifications_none_rounded),
                      ),
                      IconButton(
                        tooltip: 'Làm mới',
                        onPressed: () {
                          if (model.marketApi.configured) {
                            unawaited(model.refreshMarket());
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Chưa kết nối nguồn dữ liệu trực tiếp.',
                                ),
                              ),
                            );
                          }
                        },
                        icon: const Icon(Icons.refresh_rounded),
                      ),
                    ],
                  ),
                  const SizedBox(height: 11),
                  Row(
                    children: [
                      const Icon(
                        Icons.schedule_rounded,
                        size: 14,
                        color: secondaryText,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        model.liveProducts.isNotEmpty
                            ? model.marketError != null
                                  ? 'Đang dùng giá đã lưu trên thiết bị'
                                  : model.livePricesStale
                                  ? 'Giá mới nhất có thể đã cũ'
                                  : 'Nguồn giá đã kết nối'
                            : model.products.isNotEmpty
                            ? 'Giá minh họa'
                            : 'Chưa có dữ liệu giá',
                        style: const TextStyle(
                          color: secondaryText,
                          fontSize: 12,
                        ),
                      ),
                      const Spacer(),
                      _statusTag(model),
                    ],
                  ),
                  const SizedBox(height: 13),
                  if (products.isEmpty)
                    _noMarketData(context)
                  else ...[
                    SizedBox(
                      height: 174,
                      child: PageView.builder(
                        controller: _controller,
                        itemCount: products.take(3).length,
                        onPageChanged: (value) =>
                            setState(() => _featured = value),
                        itemBuilder: (context, index) => Padding(
                          padding: const EdgeInsets.only(right: 9),
                          child: _featuredCard(context, products[index]),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        products.take(3).length,
                        (i) => Container(
                          margin: const EdgeInsets.symmetric(horizontal: 3),
                          width: _featured == i ? 18 : 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: _featured == i ? gold : borderColor,
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                    ),
                  ],
                  const SectionTitle(
                    'Truy cập nhanh',
                    padding: EdgeInsets.fromLTRB(2, 17, 2, 9),
                  ),
                  Row(
                    children: [
                      _quickAction(
                        context,
                        Icons.notifications_active_outlined,
                        'Cảnh báo\ngiá',
                        const PriceAlertsScreen(),
                      ),
                      _quickAction(
                        context,
                        Icons.calculate_outlined,
                        'Tính giá\nvàng',
                        const GoldCalculatorScreen(),
                      ),
                      _quickAction(
                        context,
                        Icons.compare_arrows_rounded,
                        'So sánh\ngiá',
                        const ComparePricesScreen(),
                      ),
                      _quickAction(
                        context,
                        Icons.favorite_border_rounded,
                        'Yêu thích',
                        const FavoritesScreen(),
                      ),
                    ],
                  ),
                  SectionTitle(
                    'Giá vàng nổi bật',
                    action: 'Bảng giá',
                    onAction: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const PricesScreen()),
                    ),
                  ),
                  if (products.isEmpty)
                    const VVCard(
                      child: Text(
                        'Các sản phẩm sẽ xuất hiện khi kết nối được nguồn dữ liệu giá đã xác thực.',
                      ),
                    )
                  else
                    SizedBox(
                      height: 148,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: 3,
                        separatorBuilder: (_, _) => const SizedBox(width: 10),
                        itemBuilder: (context, i) =>
                            _popularTile(context, products[i]),
                      ),
                    ),
                  const SectionTitle('Biến động 7 ngày · SJC'),
                  VVCard(
                    padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.trending_up_rounded,
                              size: 18,
                              color: positive,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              showDemoHistory
                                  ? '+1.200.000 đ (+1,01%)'
                                  : model.liveProducts.isNotEmpty
                                  ? model.livePricesStale
                                        ? 'Giá mới nhất có thể đã cũ'
                                        : 'Chưa có đủ lịch sử giá'
                                  : 'Chưa có dữ liệu',
                              style: TextStyle(
                                color: showDemoHistory
                                    ? positive
                                    : secondaryText,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const Spacer(),
                            Text(
                              '7 ngày',
                              style: TextStyle(
                                color: Theme.of(context).hintColor,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                        if (showDemoHistory) ...[
                          const SizedBox(height: 5),
                          const SizedBox(
                            height: 48,
                            child: GoldLineChart(
                              values: demoSjcHistory,
                              height: 48,
                              showGrid: false,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (model.transactions.isEmpty && _portfolioInviteVisible)
                    Padding(
                      padding: const EdgeInsets.only(top: 14),
                      child: VVCard(
                        padding: const EdgeInsets.all(13),
                        child: Row(
                          children: [
                            const Icon(Icons.savings_outlined, color: gold),
                            const SizedBox(width: 10),
                            const Expanded(
                              child: Text(
                                'Theo dõi tài sản vàng của bạn ngay trên thiết bị.',
                              ),
                            ),
                            TextButton(
                              onPressed: () => setState(
                                () => _portfolioInviteVisible = false,
                              ),
                              child: const Text('Ẩn'),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statusTag(AppModel model) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    decoration: BoxDecoration(
      color: model.products.isEmpty
          ? const Color(0xFFFFF0CD)
          : const Color(0xFFFFF0CD),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      model.liveProducts.isNotEmpty
          ? model.marketError != null
                ? 'BẢN ĐÃ LƯU'
                : model.livePricesStale
                ? 'GIÁ CŨ'
                : model.refreshingMarket
                ? 'ĐANG CẬP NHẬT'
                : 'TRỰC TIẾP'
          : model.products.isEmpty
          ? 'CHƯA KẾT NỐI'
          : 'BẢN XEM TRƯỚC',
      style: const TextStyle(
        color: darkGold,
        fontSize: 10,
        fontWeight: FontWeight.w800,
      ),
    ),
  );

  Widget _noMarketData(BuildContext context) => VVCard(
    gradient: const LinearGradient(
      colors: [Color(0xFFFFF3D5), Color(0xFFFFE3A4)],
    ),
    child: Row(
      children: [
        const Icon(Icons.cloud_off_outlined, color: darkGold, size: 32),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            'Giá trực tiếp chưa được cấu hình. Kết nối API nguồn giá để xem dữ liệu thị trường.',
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurface,
              height: 1.35,
            ),
          ),
        ),
      ],
    ),
  );

  Widget _featuredCard(BuildContext context, GoldProduct item) => InkWell(
    onTap: () => Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => GoldDetailScreen(productId: item.id)),
    ),
    borderRadius: BorderRadius.circular(20),
    child: Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFC98A0A), Color(0xFF784000)],
        ),
        boxShadow: [
          BoxShadow(
            color: darkGold.withValues(alpha: .22),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -2,
            bottom: -6,
            child: Icon(
              Icons.auto_graph_rounded,
              size: 106,
              color: Colors.white.withValues(alpha: .12),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      item.name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: Colors.white70,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                '${formatMoney(item.sellPerLuong)} đ',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 27,
                  height: 1.1,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 2),
              const Text(
                'Giá bán · đồng/lượng',
                style: TextStyle(color: Colors.white70, fontSize: 11),
              ),
              const Spacer(),
              Row(
                children: [
                  const Icon(
                    Icons.arrow_upward_rounded,
                    color: Colors.white,
                    size: 14,
                  ),
                  Text(
                    '${formatSignedMoney(item.change)} đ',
                    style: TextStyle(
                      color: item.change < 0
                          ? const Color(0xFFFFD9D9)
                          : Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(width: 5),
                  Text(
                    item.sellPerLuong > 0 && item.change != 0
                        ? 'so với lần trước'
                        : 'chưa có biến động',
                    style: const TextStyle(color: Colors.white70, fontSize: 11),
                  ),
                  const Spacer(),
                  Text(
                    item.source.toUpperCase(),
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ),
  );

  Widget _quickAction(
    BuildContext context,
    IconData icon,
    String title,
    Widget page,
  ) => Expanded(
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 3),
      child: VVCard(
        padding: const EdgeInsets.fromLTRB(4, 11, 4, 10),
        onTap: () =>
            Navigator.push(context, MaterialPageRoute(builder: (_) => page)),
        child: Column(
          children: [
            Icon(icon, color: gold, size: 24),
            const SizedBox(height: 6),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                height: 1.2,
              ),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _popularTile(BuildContext context, GoldProduct item) => SizedBox(
    width: 126,
    child: VVCard(
      padding: const EdgeInsets.all(11),
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => GoldDetailScreen(productId: item.id)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.circle, color: gold, size: 21),
          const SizedBox(height: 7),
          Text(item.brand, style: const TextStyle(fontWeight: FontWeight.w800)),
          Text(
            item.category,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 10, color: secondaryText),
          ),
          const Spacer(),
          Text(
            formatMoney(item.sellPerLuong),
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w900),
          ),
          Text(
            formatSignedMoney(item.change),
            style: TextStyle(
              color: item.change < 0 ? negative : positive,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    ),
  );
}

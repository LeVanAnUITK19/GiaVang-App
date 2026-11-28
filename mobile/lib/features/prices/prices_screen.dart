import 'package:flutter/material.dart';

import '../../core/app_state.dart';
import '../../core/design.dart';
import '../../core/models.dart';
import 'gold_detail_screen.dart';

class PricesScreen extends StatefulWidget {
  const PricesScreen({super.key});
  @override
  State<PricesScreen> createState() => _PricesScreenState();
}

class _PricesScreenState extends State<PricesScreen> {
  bool _world = false;
  String _brand = 'Tất cả';
  String _category = 'Tất cả';
  String _query = '';
  String _sort = 'Mặc định';
  String _region = 'Toàn quốc';
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final model = AppScope.of(context);
    var products = [...model.products];
    if (_brand != 'Tất cả') {
      products = products.where((p) => p.brand == _brand).toList();
    }
    if (_category != 'Tất cả') {
      products = products.where((p) => p.category == _category).toList();
    }
    if (_query.isNotEmpty) {
      products = products
          .where(
            (p) => '${p.brand} ${p.name} ${p.category}'.toLowerCase().contains(
              _query.toLowerCase(),
            ),
          )
          .toList();
    }
    if (_sort == 'Giá bán thấp đến cao') {
      products.sort((a, b) => a.sellPerLuong.compareTo(b.sellPerLuong));
    }
    if (_sort == 'Biến động cao đến thấp') {
      products.sort((a, b) => b.change.compareTo(a.change));
    }
    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 15, 18, 10),
            child: Row(
              children: [
                const Expanded(
                  child: Text(
                    'Bảng giá vàng',
                    style: TextStyle(fontSize: 23, fontWeight: FontWeight.w900),
                  ),
                ),
                IconButton(
                  tooltip: 'Tải lại',
                  onPressed: () {
                    if (model.marketApi.configured) {
                      model.refreshMarket();
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Nguồn dữ liệu chưa được cấu hình.'),
                        ),
                      );
                    }
                  },
                  icon: const Icon(Icons.refresh_rounded),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: _segmented(
              ['Trong nước', 'Thế giới'],
              _world ? 1 : 0,
              (i) => setState(() => _world = i == 1),
            ),
          ),
          const SizedBox(height: 10),
          if (!_world)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  model.liveProducts.isNotEmpty
                      ? model.marketError != null
                            ? 'Đang dùng giá đã lưu trên thiết bị'
                            : model.livePricesStale
                            ? 'Giá mới nhất có thể đã cũ'
                            : 'Giá từ nguồn đã kết nối'
                      : model.products.isNotEmpty
                      ? 'BẢN XEM TRƯỚC · DỮ LIỆU MINH HỌA'
                      : 'Chưa có dữ liệu giá',
                  style: TextStyle(
                    color:
                        model.liveProducts.isNotEmpty &&
                            model.marketError == null &&
                            !model.livePricesStale
                        ? positive
                        : secondaryText,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          if (!_world) ...[
            SizedBox(
              height: 39,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                children: ['Tất cả', 'SJC', 'DOJI', 'PNJ', 'BTMC', 'Phú Quý']
                    .map(
                      (b) => Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: _filterChip(
                          b,
                          _brand == b,
                          () => setState(() => _brand = b),
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
            SizedBox(
              height: 39,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                children:
                    [
                          'Tất cả',
                          'Vàng miếng',
                          'Vàng nhẫn 9999',
                          'Vàng 24K',
                          'Vàng 18K',
                        ]
                        .map(
                          (c) => Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: _filterChip(
                              c,
                              _category == c,
                              () => setState(() => _category = c),
                            ),
                          ),
                        )
                        .toList(),
              ),
            ),
          ],
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 8),
            child: Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 44,
                    child: TextField(
                      controller: _search,
                      onChanged: (v) => setState(() => _query = v),
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.search_rounded),
                        hintText: 'Tìm thương hiệu, loại vàng',
                        contentPadding: EdgeInsets.symmetric(vertical: 9),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                PopupMenuButton<String>(
                  icon: const Icon(Icons.tune_rounded),
                  onSelected: (v) => setState(() => _sort = v),
                  itemBuilder: (_) => const [
                    PopupMenuItem(value: 'Mặc định', child: Text('Mặc định')),
                    PopupMenuItem(
                      value: 'Giá bán thấp đến cao',
                      child: Text('Giá bán thấp đến cao'),
                    ),
                    PopupMenuItem(
                      value: 'Biến động cao đến thấp',
                      child: Text('Biến động cao đến thấp'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (!_world)
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 0, 18, 7),
              child: Row(
                children: [
                  const Icon(
                    Icons.location_on_outlined,
                    size: 17,
                    color: secondaryText,
                  ),
                  const SizedBox(width: 4),
                  DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _region,
                      isDense: true,
                      items: const [
                        DropdownMenuItem(
                          value: 'Toàn quốc',
                          child: Text('Toàn quốc'),
                        ),
                        DropdownMenuItem(
                          value: 'TP. Hồ Chí Minh',
                          child: Text('TP. Hồ Chí Minh'),
                        ),
                        DropdownMenuItem(
                          value: 'Hà Nội',
                          child: Text('Hà Nội'),
                        ),
                      ],
                      onChanged: (v) =>
                          setState(() => _region = v ?? 'Toàn quốc'),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    'Đơn vị: đồng/lượng',
                    style: TextStyle(
                      fontSize: 11,
                      color: Theme.of(context).hintColor,
                    ),
                  ),
                ],
              ),
            ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
            color: champagne.withValues(alpha: .55),
            child: const Row(
              children: [
                Expanded(
                  flex: 5,
                  child: Text(
                    'Loại vàng',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800),
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: Text(
                    'Mua vào',
                    textAlign: TextAlign.right,
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800),
                  ),
                ),
                SizedBox(width: 10),
                Expanded(
                  flex: 3,
                  child: Text(
                    'Bán ra',
                    textAlign: TextAlign.right,
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800),
                  ),
                ),
              ],
            ),
          ),
          if (model.marketError != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 5),
              child: Text(
                model.marketError!,
                style: const TextStyle(color: negative, fontSize: 11),
              ),
            ),
          Expanded(
            child: _world
                ? model.worldGold == null
                      ? const _WorldEmptyState()
                      : _WorldQuoteCard(quote: model.worldGold!)
                : products.isEmpty
                ? const _NoPrices()
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(14, 8, 14, 16),
                    itemCount: products.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 7),
                    itemBuilder: (context, index) =>
                        _priceRow(context, model, products[index]),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _segmented(
    List<String> labels,
    int selected,
    ValueChanged<int> onChanged,
  ) => Container(
    padding: const EdgeInsets.all(3),
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.surface,
      border: Border.all(color: borderColor),
      borderRadius: BorderRadius.circular(30),
    ),
    child: Row(
      children: List.generate(
        labels.length,
        (i) => Expanded(
          child: GestureDetector(
            onTap: () => onChanged(i),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              padding: const EdgeInsets.symmetric(vertical: 9),
              decoration: BoxDecoration(
                color: selected == i ? gold : Colors.transparent,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Text(
                labels[i],
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: selected == i ? Colors.white : null,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );

  Widget _filterChip(String label, bool selected, VoidCallback onTap) =>
      ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onTap(),
        selectedColor: gold,
        labelStyle: TextStyle(
          color: selected ? Colors.white : null,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
        visualDensity: VisualDensity.compact,
        side: BorderSide(color: selected ? gold : borderColor),
      );

  Widget _priceRow(BuildContext context, AppModel model, GoldProduct product) =>
      VVCard(
        padding: const EdgeInsets.fromLTRB(11, 10, 10, 10),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => GoldDetailScreen(productId: product.id),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: _brandColor(product.brand).withValues(alpha: .13),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                Icons.circle,
                color: _brandColor(product.brand),
                size: 20,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              flex: 5,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.brand,
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 13,
                    ),
                  ),
                  Text(
                    product.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 10, color: secondaryText),
                  ),
                ],
              ),
            ),
            Expanded(
              flex: 3,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    formatMoney(product.buyPerLuong),
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    formatSignedMoney(product.change),
                    style: TextStyle(
                      color: product.change < 0 ? negative : positive,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 9),
            Expanded(
              flex: 3,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    formatMoney(product.sellPerLuong),
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  Text(
                    formatSignedMoney(product.change),
                    style: TextStyle(
                      color: product.change < 0 ? negative : positive,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              constraints: const BoxConstraints.tightFor(width: 34, height: 38),
              padding: EdgeInsets.zero,
              onPressed: () => model.toggleFavorite(product.id),
              icon: Icon(
                model.favorites.contains(product.id)
                    ? Icons.favorite_rounded
                    : Icons.favorite_border_rounded,
                size: 19,
                color: model.favorites.contains(product.id)
                    ? negative
                    : secondaryText,
              ),
            ),
          ],
        ),
      );

  Color _brandColor(String brand) => switch (brand) {
    'SJC' => const Color(0xFF1673C8),
    'DOJI' => const Color(0xFFDB3443),
    'PNJ' => const Color(0xFF154889),
    _ => gold,
  };
}

class _NoPrices extends StatelessWidget {
  const _NoPrices();
  @override
  Widget build(BuildContext context) => const Center(
    child: Padding(
      padding: EdgeInsets.all(28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.cloud_off_outlined, size: 44, color: gold),
          SizedBox(height: 12),
          Text(
            'Chưa có dữ liệu giá trực tiếp',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
          ),
          SizedBox(height: 7),
          Text(
            'Hãy kết nối backend với nguồn giá được cấp phép. Bảng giá sẽ tự hiển thị khi dữ liệu sẵn sàng.',
            textAlign: TextAlign.center,
            style: TextStyle(color: secondaryText, height: 1.4),
          ),
        ],
      ),
    ),
  );
}

class _WorldEmptyState extends StatelessWidget {
  const _WorldEmptyState();
  @override
  Widget build(BuildContext context) => const Center(
    child: Padding(
      padding: EdgeInsets.all(28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.public_rounded, size: 44, color: gold),
          SizedBox(height: 12),
          Text(
            'Giá vàng thế giới chưa khả dụng',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
          ),
          SizedBox(height: 7),
          Text(
            'Cần cấu hình nguồn XAU/USD và tỷ giá USD/VND có quyền sử dụng phù hợp.',
            textAlign: TextAlign.center,
            style: TextStyle(color: secondaryText, height: 1.4),
          ),
        ],
      ),
    ),
  );
}

class _WorldQuoteCard extends StatelessWidget {
  const _WorldQuoteCard({required this.quote});
  final WorldGoldQuote quote;
  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(16),
    children: [
      VVCard(
        gradient: const LinearGradient(
          colors: [Color(0xFFFFF2D2), Color(0xFFFFE3AC)],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.public_rounded, color: darkGold),
                SizedBox(width: 8),
                Text(
                  'Vàng thế giới · XAU/VND',
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    color: darkGold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              quote.price == null ? '—' : '${formatMoney(quote.price!)} đ',
              style: const TextStyle(
                fontSize: 26,
                color: darkGold,
                fontWeight: FontWeight.w900,
              ),
            ),
            Text(
              'Mỗi ${quote.unit == 'troy_ounce' ? 'ounce troy' : quote.unit}',
              style: const TextStyle(color: darkGold, fontSize: 12),
            ),
            const Divider(height: 23, color: Color(0x55B8860B)),
            Text(
              quote.isStale
                  ? 'Dữ liệu đã cũ — cần cập nhật lại'
                  : 'Giá tham khảo từ ${quote.sourceId}',
              style: const TextStyle(
                color: darkGold,
                fontWeight: FontWeight.w700,
                fontSize: 12,
              ),
            ),
            if (quote.updatedAt != null)
              Text(
                'Cập nhật: ${_date(quote.updatedAt!)}',
                style: const TextStyle(color: secondaryText, fontSize: 11),
              ),
          ],
        ),
      ),
      const SizedBox(height: 10),
      const Text(
        'Đây là giá vàng quốc tế theo ounce troy. Không thể so sánh trực tiếp với giá vàng miếng trong nước.',
        style: TextStyle(color: secondaryText, height: 1.4, fontSize: 12),
      ),
    ],
  );
  String _date(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
}

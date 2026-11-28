import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/app_state.dart';
import '../../core/design.dart';
import '../../core/market_api.dart';
import '../prices/gold_detail_screen.dart';

class ChartScreen extends StatefulWidget {
  const ChartScreen({super.key, this.productId});
  final String? productId;
  @override
  State<ChartScreen> createState() => _ChartScreenState();
}

class _ChartScreenState extends State<ChartScreen> {
  String _productId = 'sjc-bar';
  String _range = '7 ngày';
  String _series = 'Giá bán';
  String _chartType = 'Đường';
  bool _ma20 = false;
  bool _rsi = false;
  bool _bollinger = false;
  String _historyKey = '';
  bool _loadingHistory = false;
  bool _historyFailed = false;
  List<MarketHistoryPoint> _history = const [];

  @override
  void initState() {
    super.initState();
    _productId = widget.productId ?? 'sjc-bar';
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadHistory(AppScope.of(context));
  }

  void _loadHistory(AppModel model) {
    if (!model.marketApi.configured || model.liveProducts.isEmpty) {
      _historyKey = '';
      _history = const [];
      _loadingHistory = false;
      return;
    }
    final key = '$_productId|$_range|$_series';
    if (_historyKey == key) return;
    _historyKey = key;
    _history = const [];
    _historyFailed = false;
    _loadingHistory = true;
    final days = switch (_range) {
      '1 ngày' => 1,
      '30 ngày' => 30,
      '3 tháng' => 90,
      '1 năm' => 365,
      _ => 7,
    };
    unawaited(
      model.marketApi
          .fetchHistory(_productId, days: days, selling: _series == 'Giá bán')
          .then((points) {
            if (!mounted || _historyKey != key) return;
            setState(() {
              _history = points;
              _loadingHistory = false;
            });
          })
          .catchError((Object _) {
            if (!mounted || _historyKey != key) return;
            setState(() {
              _historyFailed = true;
              _loadingHistory = false;
            });
          }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final model = AppScope.of(context);
    final product = model.product(_productId);
    if (product == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Biểu đồ giá vàng')),
        body: const _NoChartData(),
      );
    }
    final showDemoHistory = model.liveProducts.isEmpty && AppModel.demoEnabled;
    final values = showDemoHistory
        ? _series == 'Giá bán'
              ? demoSjcHistory
              : demoSjcHistory.map((v) => v - 1000000).toList()
        : _history.isEmpty
        ? null
        : _history.map((point) => point.price).toList();
    final hasHistory = values != null && values.length > 1;
    final high = hasHistory ? values.reduce((a, b) => a > b ? a : b) : null;
    final low = hasHistory ? values.reduce((a, b) => a < b ? a : b) : null;
    final average = hasHistory
        ? values.reduce((a, b) => a + b) ~/ values.length
        : null;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.productId == null ? 'Biểu đồ giá vàng' : 'Biểu đồ chi tiết',
        ),
        actions: [
          IconButton(
            onPressed: () => _customize(context, model),
            icon: const Icon(Icons.tune_rounded),
          ),
          IconButton(
            onPressed: () {
              _historyKey = '';
              _loadHistory(model);
              unawaited(model.refreshMarket());
            },
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 5, 18, 22),
        children: [
          Row(
            children: [
              Expanded(child: _selector(context, model)),
              const SizedBox(width: 8),
              PopupMenuButton<String>(
                onSelected: (v) => setState(() => _chartType = v),
                itemBuilder: (_) => const [
                  PopupMenuItem(value: 'Đường', child: Text('Biểu đồ đường')),
                  PopupMenuItem(value: 'Vùng', child: Text('Biểu đồ vùng')),
                  PopupMenuItem(value: 'Nến', child: Text('Nến OHLC')),
                ],
                child: Chip(
                  avatar: const Icon(Icons.show_chart_rounded, size: 16),
                  label: Text(_chartType),
                  visualDensity: VisualDensity.compact,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Text(
                '${formatMoney(_series == 'Giá bán' ? product.sellPerLuong : product.buyPerLuong)} đ',
                style: const TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(width: 7),
              const Text(
                '/lượng',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              const Spacer(),
              Icon(
                product.change < 0
                    ? Icons.arrow_downward_rounded
                    : Icons.arrow_upward_rounded,
                color: product.change < 0 ? negative : positive,
                size: 15,
              ),
              Text(
                formatSignedMoney(product.change),
                style: TextStyle(
                  color: product.change < 0 ? negative : positive,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Icon(Icons.info_outline_rounded, size: 14, color: secondaryText),
              const SizedBox(width: 5),
              Text(
                showDemoHistory
                    ? 'Biểu đồ minh họa • không phải dữ liệu lịch sử thật'
                    : _loadingHistory
                    ? 'Đang tải dữ liệu lịch sử'
                    : _historyFailed
                    ? 'Không tải được lịch sử giá'
                    : 'Lịch sử được lưu từ nguồn giá đã kết nối',
                style: const TextStyle(color: secondaryText, fontSize: 11),
              ),
            ],
          ),
          const SizedBox(height: 17),
          VVCard(
            padding: const EdgeInsets.fromLTRB(8, 12, 8, 9),
            child: Column(
              children: [
                SizedBox(
                  height: 210,
                  child: GoldLineChart(
                    values: values,
                    height: 210,
                    color: _series == 'Giá bán'
                        ? const Color(0xFFE89A00)
                        : positive,
                  ),
                ),
                const SizedBox(height: 5),
                if (showDemoHistory)
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Text(
                        '20/01',
                        style: TextStyle(fontSize: 10, color: secondaryText),
                      ),
                      Text(
                        '21/01',
                        style: TextStyle(fontSize: 10, color: secondaryText),
                      ),
                      Text(
                        '22/01',
                        style: TextStyle(fontSize: 10, color: secondaryText),
                      ),
                      Text(
                        '23/01',
                        style: TextStyle(fontSize: 10, color: secondaryText),
                      ),
                      Text(
                        '24/01',
                        style: TextStyle(fontSize: 10, color: secondaryText),
                      ),
                      Text(
                        '25/01',
                        style: TextStyle(fontSize: 10, color: secondaryText),
                      ),
                      Text(
                        '26/01',
                        style: TextStyle(fontSize: 10, color: secondaryText),
                      ),
                    ],
                  )
                else if (_history.length > 1)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: _history
                        .where((point) {
                          final stride = (_history.length / 7).ceil();
                          return _history.indexOf(point) % stride == 0 ||
                              point == _history.last;
                        })
                        .map(
                          (point) => Text(
                            '${point.observedAt.day.toString().padLeft(2, '0')}/${point.observedAt.month.toString().padLeft(2, '0')}',
                            style: const TextStyle(
                              fontSize: 10,
                              color: secondaryText,
                            ),
                          ),
                        )
                        .toList(),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 13),
          _chips(['1 ngày', '7 ngày', '30 ngày', '3 tháng', '1 năm'], _range, (
            v,
          ) {
            setState(() => _range = v);
            _historyKey = '';
            _loadHistory(model);
          }),
          const SizedBox(height: 13),
          Row(
            children: [
              Expanded(
                child: _stat(
                  'Cao nhất',
                  high == null ? '—' : formatMoney(high),
                  positive,
                  Icons.arrow_upward_rounded,
                ),
              ),
              const SizedBox(width: 7),
              Expanded(
                child: _stat(
                  'Thấp nhất',
                  low == null ? '—' : formatMoney(low),
                  negative,
                  Icons.arrow_downward_rounded,
                ),
              ),
              const SizedBox(width: 7),
              Expanded(
                child: _stat(
                  'Trung bình',
                  average == null ? '—' : formatMoney(average),
                  null,
                  Icons.swap_horiz_rounded,
                ),
              ),
            ],
          ),
          if (_ma20 || _rsi || _bollinger) ...[
            const SectionTitle('Chỉ báo đang bật'),
            Wrap(
              spacing: 7,
              children: [
                if (_ma20) const Chip(label: Text('MA20')),
                if (_rsi) const Chip(label: Text('RSI')),
                if (_bollinger) const Chip(label: Text('Bollinger Bands')),
              ],
            ),
          ],
          const SectionTitle('Lịch sử giá'),
          if (showDemoHistory)
            ...List.generate(4, _historyRow)
          else if (_history.isEmpty)
            Text(
              _loadingHistory
                  ? 'Đang tải lịch sử từ máy chủ…'
                  : 'Chưa có bản ghi lịch sử trong khoảng thời gian này.',
              style: const TextStyle(color: secondaryText, fontSize: 12),
            )
          else
            ..._history.reversed.take(4).map(_liveHistoryRow),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => GoldDetailScreen(productId: product.id),
              ),
            ),
            icon: const Icon(Icons.open_in_new_rounded),
            label: const Text('Chi tiết sản phẩm'),
          ),
        ],
      ),
    );
  }

  Widget _selector(BuildContext context, AppModel model) =>
      DropdownButtonFormField<String>(
        initialValue: model.product(_productId) == null
            ? model.products.first.id
            : _productId,
        decoration: const InputDecoration(
          contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        ),
        items: model.products
            .map(
              (p) => DropdownMenuItem(
                value: p.id,
                child: Text(p.name, overflow: TextOverflow.ellipsis),
              ),
            )
            .toList(),
        onChanged: (v) {
          setState(() => _productId = v ?? _productId);
          _historyKey = '';
          _loadHistory(model);
        },
      );

  Widget _chips(
    List<String> labels,
    String selected,
    ValueChanged<String> onSelect,
  ) => SizedBox(
    height: 38,
    child: ListView(
      scrollDirection: Axis.horizontal,
      children: labels
          .map(
            (l) => Padding(
              padding: const EdgeInsets.only(right: 7),
              child: ChoiceChip(
                label: Text(l),
                selected: selected == l,
                onSelected: (_) => onSelect(l),
                selectedColor: gold,
                labelStyle: TextStyle(
                  color: selected == l ? Colors.white : null,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
                visualDensity: VisualDensity.compact,
              ),
            ),
          )
          .toList(),
    ),
  );

  Widget _stat(String title, String value, Color? color, IconData icon) =>
      VVCard(
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 13, color: color ?? secondaryText),
                const SizedBox(width: 3),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(fontSize: 10),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 5),
            Text(
              value,
              style: TextStyle(
                fontWeight: FontWeight.w900,
                color: color,
                fontSize: 10,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      );

  Widget _historyRow(int i) {
    final date = ['26/01/2025', '25/01/2025', '24/01/2025', '23/01/2025'][i];
    final value = demoSjcHistory[demoSjcHistory.length - 1 - i];
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Text(date, style: const TextStyle(fontSize: 12)),
          const Spacer(),
          Text(
            formatMoney(value),
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _liveHistoryRow(MarketHistoryPoint point) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Row(
      children: [
        Text(
          '${point.observedAt.day.toString().padLeft(2, '0')}/${point.observedAt.month.toString().padLeft(2, '0')}/${point.observedAt.year}',
          style: const TextStyle(fontSize: 12),
        ),
        const Spacer(),
        Text(
          formatMoney(point.price),
          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12),
        ),
      ],
    ),
  );

  void _customize(BuildContext context, AppModel model) =>
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        builder: (context) => StatefulBuilder(
          builder: (context, setSheet) => Padding(
            padding: EdgeInsets.fromLTRB(
              22,
              18,
              22,
              24 + MediaQuery.of(context).viewInsets.bottom,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Tùy chỉnh biểu đồ',
                        style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
                const SectionTitle(
                  'Loại biểu đồ',
                  padding: EdgeInsets.fromLTRB(0, 10, 0, 8),
                ),
                _chips(['Đường', 'Vùng', 'Nến'], _chartType, (v) {
                  setState(() => _chartType = v);
                  setSheet(() {});
                }),
                const SectionTitle(
                  'Chuỗi giá',
                  padding: EdgeInsets.fromLTRB(0, 12, 0, 8),
                ),
                _chips(['Giá mua', 'Giá bán'], _series, (v) {
                  setState(() => _series = v);
                  _historyKey = '';
                  _loadHistory(model);
                  setSheet(() {});
                }),
                SwitchListTile(
                  title: const Text('Đường trung bình MA20'),
                  value: _ma20,
                  onChanged: (v) {
                    setState(() => _ma20 = v);
                    setSheet(() {});
                  },
                ),
                SwitchListTile(
                  title: const Text('RSI'),
                  value: _rsi,
                  onChanged: (v) {
                    setState(() => _rsi = v);
                    setSheet(() {});
                  },
                ),
                SwitchListTile(
                  title: const Text('Bollinger Bands'),
                  value: _bollinger,
                  onChanged: (v) {
                    setState(() => _bollinger = v);
                    setSheet(() {});
                  },
                ),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: FilledButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Áp dụng'),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
}

class ChartDetailScreen extends StatelessWidget {
  const ChartDetailScreen({super.key, required this.productId});
  final String productId;
  @override
  Widget build(BuildContext context) => ChartScreen(productId: productId);
}

class _NoChartData extends StatelessWidget {
  const _NoChartData();
  @override
  Widget build(BuildContext context) => const Center(
    child: Padding(
      padding: EdgeInsets.all(32),
      child: Text(
        'Chưa có sản phẩm hoặc dữ liệu lịch sử để vẽ biểu đồ. Kết nối nguồn dữ liệu đã xác thực để tiếp tục.',
        textAlign: TextAlign.center,
        style: TextStyle(color: secondaryText, height: 1.5),
      ),
    ),
  );
}

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/app_state.dart';
import '../../core/design.dart';
import '../../core/models.dart';
import '../../core/local_store.dart';
import '../prices/gold_detail_screen.dart';

const _weightUnits = <String, int>{
  'lượng': nanoGramsPerLuong,
  'chỉ': 375000000,
  'phân': 37500000,
  'gram': 100000000,
  'ounce troy': 3110347680,
};

class GoldCalculatorScreen extends StatefulWidget {
  const GoldCalculatorScreen({super.key, this.initialProductId});
  final String? initialProductId;
  @override
  State<GoldCalculatorScreen> createState() => _GoldCalculatorScreenState();
}

class _GoldCalculatorScreenState extends State<GoldCalculatorScreen> {
  String _productId = 'sjc-bar';
  String _unit = 'chỉ';
  String _mode = 'Tính mua';
  final _quantity = TextEditingController(text: '5');
  final _price = TextEditingController();
  final _manualProductName = TextEditingController(text: 'Vàng 9999');

  @override
  void initState() {
    super.initState();
    _productId = widget.initialProductId ?? 'sjc-bar';
  }

  @override
  void dispose() {
    _quantity.dispose();
    _price.dispose();
    _manualProductName.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final model = AppScope.of(context);
    final product = model.product(_productId);
    final basePrice = product == null
        ? 0
        : _mode == 'Tính mua'
        ? product.sellPerLuong
        : product.buyPerLuong;
    final unitNano = _weightUnits[_unit]!;
    final unitPrice =
        (basePrice * unitNano + nanoGramsPerLuong ~/ 2) ~/ nanoGramsPerLuong;
    final manualPrice = _price.text.isEmpty
        ? unitPrice
        : parseMoney(_price.text);
    final quantityScaled = parseScaledDecimal(_quantity.text, scale: 10000);
    final amount = (manualPrice * quantityScaled + 5000) ~/ 10000;
    return Scaffold(
      appBar: AppBar(title: const Text('Tính giá vàng')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 7, 18, 28),
        children: [
          _segmented(
            ['Tính mua', 'Tính bán'],
            _mode,
            (v) => setState(() {
              _mode = v;
              _price.clear();
            }),
          ),
          const SizedBox(height: 14),
          if (model.products.isEmpty) ...[
            const Text(
              'Loại vàng',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12),
            ),
            const SizedBox(height: 6),
            TextField(
              controller: _manualProductName,
              decoration: const InputDecoration(
                labelText: 'Tên loại vàng',
                hintText: 'Ví dụ: Vàng nhẫn 9999',
              ),
            ),
          ] else ...[
            const Text(
              'Loại vàng',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12),
            ),
            const SizedBox(height: 6),
            DropdownButtonFormField<String>(
              initialValue: model.product(_productId) == null
                  ? model.products.first.id
                  : _productId,
              items: model.products
                  .map(
                    (p) => DropdownMenuItem(value: p.id, child: Text(p.name)),
                  )
                  .toList(),
              onChanged: (v) => setState(() => _productId = v ?? _productId),
            ),
          ],
          const SizedBox(height: 13),
          const Text(
            'Số lượng',
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _quantity,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(hintText: 'Nhập số lượng'),
                ),
              ),
              const SizedBox(width: 9),
              SizedBox(
                width: 142,
                child: DropdownButtonFormField<String>(
                  initialValue: _unit,
                  items: _weightUnits.keys
                      .map(
                        (unit) =>
                            DropdownMenuItem(value: unit, child: Text(unit)),
                      )
                      .toList(),
                  onChanged: (v) => setState(() => _unit = v ?? _unit),
                ),
              ),
            ],
          ),
          const SizedBox(height: 13),
          Text(
            'Giá ${_mode == 'Tính mua' ? 'bán ra' : 'mua vào'} ($_unit)',
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12),
          ),
          const SizedBox(height: 6),
          TextField(
            controller: _price,
            keyboardType: TextInputType.number,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: unitPrice > 0
                  ? formatMoney(unitPrice)
                  : 'Nhập đơn giá thủ công',
              suffixText: 'đ/$_unit',
            ),
          ),
          const SizedBox(height: 14),
          VVCard(
            gradient: const LinearGradient(
              colors: [Color(0xFFFFF1CB), Color(0xFFFFE3A2)],
            ),
            padding: const EdgeInsets.all(17),
            child: Column(
              children: [
                const Text(
                  'Số tiền ước tính',
                  style: TextStyle(
                    color: darkGold,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  manualPrice > 0 ? '${formatMoney(amount)} đ' : 'Nhập đơn giá',
                  style: const TextStyle(
                    color: darkGold,
                    fontWeight: FontWeight.w900,
                    fontSize: 27,
                  ),
                ),
                Text(
                  '${manualPrice > 0 ? '≈ ${formatMoney(manualPrice)} đ × ' : ''}${_quantity.text} $_unit',
                  style: const TextStyle(color: darkGold, fontSize: 11),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          if (product != null)
            VVCard(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Giá tham khảo hiện tại',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 9),
                  _infoRow(
                    'Mua vào',
                    '${formatMoney(product.buyPerLuong)} đ/lượng',
                  ),
                  _infoRow(
                    'Bán ra',
                    '${formatMoney(product.sellPerLuong)} đ/lượng',
                  ),
                  const SizedBox(height: 5),
                  const Text(
                    'Giá có thể khác tại từng cửa hàng. Đây là phép tính tham khảo.',
                    style: TextStyle(color: secondaryText, fontSize: 11),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _segmented(
    List<String> labels,
    String selected,
    ValueChanged<String> onSelect,
  ) => Row(
    children: labels
        .map(
          (label) => Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: ChoiceChip(
                label: Center(child: Text(label)),
                selected: label == selected,
                onSelected: (_) => onSelect(label),
                selectedColor: gold,
                labelStyle: TextStyle(
                  color: label == selected ? Colors.white : null,
                  fontWeight: FontWeight.w800,
                ),
                showCheckmark: false,
              ),
            ),
          ),
        )
        .toList(),
  );
}

class UnitConverterScreen extends StatefulWidget {
  const UnitConverterScreen({super.key});
  @override
  State<UnitConverterScreen> createState() => _UnitConverterScreenState();
}

class _UnitConverterScreenState extends State<UnitConverterScreen> {
  String _from = 'lượng';
  String _to = 'chỉ';
  final _input = TextEditingController(text: '1');
  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final value = parseScaledDecimal(_input.text, scale: 10000);
    final fromFactor = _weightUnits[_from]!;
    final toFactor = _weightUnits[_to]!;
    final resultScaled =
        (value * fromFactor * 10000 + toFactor ~/ 2) ~/ toFactor;
    final result = resultScaled;
    return Scaffold(
      appBar: AppBar(title: const Text('Quy đổi đơn vị vàng')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          VVCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Số lượng cần quy đổi',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _input,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(suffixText: 'đơn vị'),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: _unitDropdown(
                        _from,
                        (v) => setState(() => _from = v),
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 10),
                      child: Icon(Icons.arrow_forward_rounded, color: gold),
                    ),
                    Expanded(
                      child: _unitDropdown(_to, (v) => setState(() => _to = v)),
                    ),
                  ],
                ),
                const SizedBox(height: 17),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: champagne,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    children: [
                      Text(
                        '${_formatScaled(result)} $_to',
                        style: const TextStyle(
                          fontSize: 24,
                          color: darkGold,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const Text(
                        'Kết quả quy đổi',
                        style: TextStyle(color: secondaryText, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SectionTitle('Quy ước khối lượng vàng'),
          const VVCard(
            padding: EdgeInsets.all(15),
            child: Column(
              children: [
                Text(
                  '1 lượng = 10 chỉ = 100 phân',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
                SizedBox(height: 7),
                Text(
                  '1 lượng = 37,5 g  •  1 chỉ = 3,75 g  •  1 ounce troy = 31,1034768 g',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: secondaryText,
                    fontSize: 12,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _unitDropdown(String value, ValueChanged<String> onChanged) =>
      DropdownButtonFormField<String>(
        initialValue: value,
        items: _weightUnits.keys
            .map((unit) => DropdownMenuItem(value: unit, child: Text(unit)))
            .toList(),
        onChanged: (v) => onChanged(v ?? value),
      );
}

class PriceAlertsScreen extends StatefulWidget {
  const PriceAlertsScreen({super.key, this.initialProductId});
  final String? initialProductId;
  @override
  State<PriceAlertsScreen> createState() => _PriceAlertsScreenState();
}

class _PriceAlertsScreenState extends State<PriceAlertsScreen> {
  String _productId = 'sjc-bar';
  String _direction = 'Trên mức';
  final _threshold = TextEditingController();
  @override
  void initState() {
    super.initState();
    _productId = widget.initialProductId ?? 'sjc-bar';
  }

  @override
  void dispose() {
    _threshold.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final model = AppScope.of(context);
    if (model.products.isEmpty) {
      return _simpleScaffold(
        context,
        'Cảnh báo giá',
        const _NoMarketProducts(),
      );
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Cảnh báo giá')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 6, 18, 24),
        children: [
          const Text(
            'Tạo cảnh báo mới',
            style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
          ),
          const SizedBox(height: 10),
          DropdownButtonFormField<String>(
            initialValue: model.product(_productId) == null
                ? model.products.first.id
                : _productId,
            items: model.products
                .map((p) => DropdownMenuItem(value: p.id, child: Text(p.name)))
                .toList(),
            onChanged: (v) => setState(() => _productId = v ?? _productId),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(child: _thresholdDirection('Trên mức')),
              Expanded(child: _thresholdDirection('Dưới mức')),
            ],
          ),
          const SizedBox(height: 9),
          TextField(
            controller: _threshold,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Mức giá mục tiêu',
              suffixText: 'đ/lượng',
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 48,
            child: FilledButton.icon(
              onPressed: () async {
                final amount = parseMoney(_threshold.text);
                if (amount <= 0) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Nhập mức giá lớn hơn 0.')),
                  );
                  return;
                }
                final record =
                    '$_productId|${_direction == 'Trên mức' ? 'above' : 'below'}|$amount|${DateTime.now().microsecondsSinceEpoch}';
                await model.addAlert(record);
                _threshold.clear();
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Đã lưu cảnh báo trên thiết bị.'),
                  ),
                );
              },
              icon: const Icon(Icons.add_alert_rounded),
              label: const Text('Lưu cảnh báo'),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Cảnh báo đang được lưu cục bộ. Thông báo đẩy khi ứng dụng đóng cần backend và Firebase được cấu hình.',
            style: TextStyle(color: secondaryText, fontSize: 11, height: 1.35),
          ),
          const SectionTitle('Cảnh báo của bạn'),
          if (model.alerts.isEmpty)
            const _EmptyText('Chưa có cảnh báo giá nào.')
          else
            ...model.alerts.map((raw) {
              final parts = raw.split('|');
              final product = model.product(parts[0]);
              final amount = parts.length > 2 ? int.tryParse(parts[2]) ?? 0 : 0;
              final direction = parts.length > 1 && parts[1] == 'above'
                  ? 'Vượt lên trên'
                  : 'Giảm xuống dưới';
              return Padding(
                padding: const EdgeInsets.only(bottom: 7),
                child: VVCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 13,
                    vertical: 12,
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.notifications_active_outlined,
                        color: gold,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              product?.name ?? parts[0],
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              '$direction ${formatMoney(amount)} đ/lượng',
                              style: const TextStyle(
                                color: secondaryText,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => model.removeAlert(raw),
                        icon: const Icon(
                          Icons.delete_outline_rounded,
                          color: negative,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }

  Widget _thresholdDirection(String label) => Padding(
    padding: const EdgeInsets.only(right: 5),
    child: ChoiceChip(
      label: SizedBox(
        width: double.infinity,
        child: Text(label, textAlign: TextAlign.center),
      ),
      selected: _direction == label,
      onSelected: (_) => setState(() => _direction = label),
      selectedColor: gold,
      labelStyle: TextStyle(
        color: _direction == label ? Colors.white : null,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}

class ComparePricesScreen extends StatefulWidget {
  const ComparePricesScreen({super.key});
  @override
  State<ComparePricesScreen> createState() => _ComparePricesScreenState();
}

class _ComparePricesScreenState extends State<ComparePricesScreen> {
  String? _first;
  String? _second;
  @override
  Widget build(BuildContext context) {
    final model = AppScope.of(context);
    if (model.products.isEmpty) {
      return _simpleScaffold(context, 'So sánh giá', const _NoMarketProducts());
    }
    _first ??= model.products.first.id;
    _second ??= model.products.length > 1
        ? model.products[1].id
        : model.products.first.id;
    final a = model.product(_first!)!;
    final b = model.product(_second!)!;
    return Scaffold(
      appBar: AppBar(title: const Text('So sánh giá vàng')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          const Text(
            'Chọn hai sản phẩm cùng đơn vị để so sánh.',
            style: TextStyle(color: secondaryText),
          ),
          const SizedBox(height: 13),
          _productPicker(model, _first!, (v) => setState(() => _first = v)),
          const SizedBox(height: 8),
          _productPicker(model, _second!, (v) => setState(() => _second = v)),
          const SectionTitle('Bảng giá so sánh'),
          VVCard(
            padding: const EdgeInsets.all(15),
            child: Column(
              children: [
                _compareHeader(a, b),
                const Divider(height: 22),
                _compareRow('Mua vào', a.buyPerLuong, b.buyPerLuong),
                _compareRow('Bán ra', a.sellPerLuong, b.sellPerLuong),
                _compareRow(
                  'Chênh lệch',
                  a.sellPerLuong - a.buyPerLuong,
                  b.sellPerLuong - b.buyPerLuong,
                ),
                const SizedBox(height: 11),
                const Text(
                  'Giá minh họa trong bản phát triển.',
                  style: TextStyle(color: secondaryText, fontSize: 11),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _productPicker(
    AppModel model,
    String selected,
    ValueChanged<String> onChanged,
  ) => DropdownButtonFormField<String>(
    initialValue: selected,
    items: model.products
        .map(
          (p) => DropdownMenuItem(
            value: p.id,
            child: Text('${p.brand} · ${p.name}'),
          ),
        )
        .toList(),
    onChanged: (v) {
      if (v != null) onChanged(v);
    },
  );
  Widget _compareHeader(GoldProduct a, GoldProduct b) => Row(
    children: [
      const Expanded(child: Text('')),
      Expanded(
        child: Text(
          a.brand,
          textAlign: TextAlign.center,
          style: const TextStyle(fontWeight: FontWeight.w900),
        ),
      ),
      Expanded(
        child: Text(
          b.brand,
          textAlign: TextAlign.center,
          style: const TextStyle(fontWeight: FontWeight.w900),
        ),
      ),
    ],
  );
  Widget _compareRow(String title, int first, int second) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(color: secondaryText, fontSize: 12),
          ),
        ),
        Expanded(
          child: Text(
            formatMoney(first),
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
          ),
        ),
        Expanded(
          child: Text(
            formatMoney(second),
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
          ),
        ),
      ],
    ),
  );
}

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final model = AppScope.of(context);
    final items = model.products
        .where((p) => model.favorites.contains(p.id))
        .toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Giá vàng yêu thích')),
      body: items.isEmpty
          ? const _EmptyText('Bạn chưa đánh dấu sản phẩm yêu thích.')
          : ListView(
              padding: const EdgeInsets.all(15),
              children: items
                  .map(
                    (p) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: VVCard(
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => GoldDetailScreen(productId: p.id),
                          ),
                        ),
                        padding: const EdgeInsets.all(13),
                        child: Row(
                          children: [
                            const Icon(Icons.circle, color: gold),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                p.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            Text(
                              '${formatMoney(p.sellPerLuong)} đ',
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            IconButton(
                              onPressed: () => model.toggleFavorite(p.id),
                              icon: const Icon(
                                Icons.favorite_rounded,
                                color: negative,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
    );
  }
}

class SavingGoalsScreen extends StatefulWidget {
  const SavingGoalsScreen({super.key});
  @override
  State<SavingGoalsScreen> createState() => _SavingGoalsScreenState();
}

class _SavingGoalsScreenState extends State<SavingGoalsScreen> {
  final _target = TextEditingController();
  int _savedTarget = 0;

  @override
  void initState() {
    super.initState();
    _savedTarget = LocalStore.instance.savingsGoalVnd;
    _target.text = _savedTarget == 0 ? '' : formatMoney(_savedTarget);
  }

  @override
  void dispose() {
    _target.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final model = AppScope.of(context);
    final positions = PortfolioCalculator.positions(model.transactions);
    var currentValue = 0;
    var hasAllPrices = true;
    for (final position in positions) {
      final product = model.product(position.productId);
      if (product == null) {
        hasAllPrices = false;
      } else {
        currentValue += position.marketValue(product.sellPerLuong);
      }
    }
    final progress = _savedTarget == 0 || !hasAllPrices
        ? 0.0
        : (currentValue / _savedTarget).clamp(0.0, 1.0);
    return Scaffold(
      appBar: AppBar(title: const Text('Kế hoạch tích lũy')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          VVCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Mục tiêu tích lũy',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _target,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Giá trị mục tiêu',
                    suffixText: 'đ',
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () async {
                      final target = parseMoney(_target.text);
                      if (target <= 0) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Nhập mục tiêu lớn hơn 0.'),
                          ),
                        );
                        return;
                      }
                      await LocalStore.instance.saveSavingsGoal(target);
                      setState(() => _savedTarget = target);
                    },
                    child: const Text('Lưu mục tiêu'),
                  ),
                ),
              ],
            ),
          ),
          const SectionTitle('Tiến độ'),
          if (_savedTarget > 0) ...[
            LinearProgressIndicator(
              value: progress,
              minHeight: 10,
              color: gold,
              backgroundColor: champagne,
            ),
            const SizedBox(height: 7),
            Text(
              hasAllPrices
                  ? 'Mục tiêu ${formatMoney(_savedTarget)} đ · Đã tích lũy theo giá tham khảo ${formatMoney(currentValue)} đ.'
                  : 'Mục tiêu ${formatMoney(_savedTarget)} đ · Cần có giá hiện tại để tính tiến độ danh mục.',
              style: const TextStyle(fontSize: 12, color: secondaryText),
            ),
          ] else
            const _EmptyText(
              'Đặt mục tiêu để bắt đầu theo dõi kế hoạch tích lũy.',
            ),
        ],
      ),
    );
  }
}

class GoldKnowledgeScreen extends StatelessWidget {
  const GoldKnowledgeScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Kiến thức về vàng')),
    body: ListView(
      padding: const EdgeInsets.all(17),
      children: const [
        Text(
          'Thông tin cơ bản',
          style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18),
        ),
        SizedBox(height: 10),
        _KnowledgeCard(
          icon: Icons.scale_outlined,
          title: 'Đơn vị vàng tại Việt Nam',
          body: '1 lượng (cây) = 10 chỉ = 100 phân. 1 lượng tương đương 37,5 gram. Ounce troy là đơn vị thường dùng cho giá vàng quốc tế.',
        ),
        _KnowledgeCard(
          icon: Icons.workspace_premium_outlined,
          title: 'Tuổi vàng và hàm lượng',
          body: 'Vàng 9999 tương đương hàm lượng vàng 99,99%. Vàng 24K, 18K và các tuổi vàng khác có hàm lượng khác nhau; hãy xem thông tin do nơi bán công bố.',
        ),
        _KnowledgeCard(
          icon: Icons.compare_arrows_rounded,
          title: 'Giá mua vào và bán ra',
          body: 'Giá mua vào là giá cửa hàng trả khi mua vàng từ khách. Giá bán ra là giá khách trả khi mua vàng từ cửa hàng. Chênh lệch thay đổi theo sản phẩm và thời điểm.',
        ),
        _KnowledgeCard(
          icon: Icons.info_outline_rounded,
          title: 'Lưu ý khi tham khảo',
          body: 'Giá có thể khác nhau giữa thương hiệu, khu vực và thời điểm. Kiểm tra nguồn, thời gian cập nhật và hóa đơn thực tế trước khi quyết định giao dịch.',
        ),
      ],
    ),
  );
}

class _KnowledgeCard extends StatelessWidget {
  const _KnowledgeCard({
    required this.icon,
    required this.title,
    required this.body,
  });
  final IconData icon;
  final String title;
  final String body;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 9),
    child: VVCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: gold),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.w900),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            body,
            style: const TextStyle(
              height: 1.45,
              color: secondaryText,
              fontSize: 13,
            ),
          ),
        ],
      ),
    ),
  );
}

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final model = AppScope.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Cài đặt ứng dụng')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SectionTitle('Hiển thị'),
          VVCard(
            padding: EdgeInsets.zero,
            child: SwitchListTile(
              title: const Text('Giao diện tối'),
              subtitle: const Text('Tùy chỉnh giao diện ứng dụng'),
              value: model.darkMode,
              activeThumbColor: gold,
              onChanged: model.setDarkMode,
            ),
          ),
          const SectionTitle('Dữ liệu'),
          _nav(
            context,
            Icons.notifications_none_rounded,
            'Cảnh báo giá',
            const PriceAlertsScreen(),
          ),
          _nav(
            context,
            Icons.cloud_upload_outlined,
            'Sao lưu / Khôi phục',
            const BackupRestoreScreen(),
          ),
          _nav(
            context,
            Icons.favorite_border_rounded,
            'Sản phẩm yêu thích',
            const FavoritesScreen(),
          ),
          const SectionTitle('Pháp lý'),
          _nav(
            context,
            Icons.privacy_tip_outlined,
            'Chính sách quyền riêng tư',
            const LegalInfoScreen(),
          ),
          const _DisclaimerCard(),
        ],
      ),
    );
  }
}

class BackupRestoreScreen extends StatefulWidget {
  const BackupRestoreScreen({super.key});
  @override
  State<BackupRestoreScreen> createState() => _BackupRestoreScreenState();
}

class _BackupRestoreScreenState extends State<BackupRestoreScreen> {
  final _import = TextEditingController();
  String? _export;
  @override
  void dispose() {
    _import.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final model = AppScope.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Sao lưu / Khôi phục')),
      body: ListView(
        padding: const EdgeInsets.all(17),
        children: [
          const VVCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Dữ liệu được lưu trên thiết bị',
                  style: TextStyle(fontWeight: FontWeight.w900),
                ),
                SizedBox(height: 7),
                Text(
                  'Tệp sao lưu có thông tin giao dịch cá nhân. Lưu ở nơi riêng tư và không chia sẻ công khai.',
                  style: TextStyle(color: secondaryText, height: 1.4),
                ),
              ],
            ),
          ),
          const SectionTitle('Sao lưu'),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () => setState(
                () => _export = jsonEncode({
                  'version': 1,
                  'createdAt': DateTime.now().toIso8601String(),
                  'transactions': model.transactions
                      .map((t) => t.toMap())
                      .toList(),
                  'favorites': model.favorites.toList(),
                }),
              ),
              icon: const Icon(Icons.file_upload_outlined),
              label: const Text('Tạo bản sao lưu JSON'),
            ),
          ),
          if (_export != null) ...[
            const SizedBox(height: 8),
            TextField(
              readOnly: true,
              controller: TextEditingController(text: _export),
              maxLines: 5,
              decoration: const InputDecoration(
                labelText: 'Sao chép nội dung sao lưu',
              ),
            ),
            TextButton.icon(
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: _export!));
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Đã sao chép bản sao lưu.')),
                  );
                }
              },
              icon: const Icon(Icons.copy_rounded),
              label: const Text('Sao chép'),
            ),
          ],
          const SectionTitle('Khôi phục'),
          TextField(
            controller: _import,
            maxLines: 4,
            decoration: const InputDecoration(
              labelText: 'Dán nội dung JSON sao lưu',
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 9),
          OutlinedButton.icon(
            onPressed: () async {
              try {
                final decoded =
                    jsonDecode(_import.text) as Map<String, dynamic>;
                if (decoded['version'] != 1 ||
                    decoded['transactions'] is! List) {
                  throw const FormatException(
                    'Định dạng bản sao lưu không được hỗ trợ.',
                  );
                }
                final rows = (decoded['transactions'] as List)
                    .map(
                      (entry) => GoldTransaction.fromMap(
                        Map<String, Object?>.from(entry as Map),
                      ),
                    )
                    .toList();
                final favorites = (decoded['favorites'] as List? ?? const [])
                    .whereType<String>()
                    .toSet();
                await model.replaceLocalBackup(rows, favorites);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Đã khôi phục dữ liệu trên thiết bị.'),
                    ),
                  );
                }
              } catch (error) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Không thể khôi phục: $error')),
                  );
                }
              }
            },
            icon: const Icon(Icons.restore_rounded),
            label: const Text('Kiểm tra và khôi phục'),
          ),
          const SizedBox(height: 8),
          const Text(
            'Khôi phục sẽ thay thế danh sách giao dịch và yêu thích trên thiết bị này.',
            style: TextStyle(color: secondaryText, fontSize: 11),
          ),
        ],
      ),
    );
  }
}

class InvestmentPerformanceScreen extends StatelessWidget {
  const InvestmentPerformanceScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final model = AppScope.of(context);
    final positions = PortfolioCalculator.positions(model.transactions);
    var value = 0;
    var cost = 0;
    var realized = 0;
    var valuesAvailable = true;
    for (final position in positions) {
      final product = model.product(position.productId);
      if (product == null) {
        valuesAvailable = false;
      } else {
        value += position.marketValue(product.sellPerLuong);
      }
      cost += position.costBasisVnd;
      realized += position.realizedProfitVnd;
    }
    final unrealized = valuesAvailable ? value - cost : null;
    return Scaffold(
      appBar: AppBar(title: const Text('Hiệu quả đầu tư')),
      body: ListView(
        padding: const EdgeInsets.all(17),
        children: [
          VVCard(
            gradient: const LinearGradient(
              colors: [Color(0xFFFFE4A5), Color(0xFFFFF2CF)],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Lợi nhuận chưa thực hiện',
                  style: TextStyle(
                    color: darkGold,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  unrealized == null
                      ? 'Chưa có giá hiện tại'
                      : '${unrealized >= 0 ? '+' : ''}${formatMoney(unrealized)} đ',
                  style: TextStyle(
                    color: unrealized == null
                        ? secondaryText
                        : unrealized >= 0
                        ? positive
                        : negative,
                    fontSize: 26,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                Text(
                  valuesAvailable
                      ? 'Giá trị hiện tại ${formatMoney(value)} đ'
                      : 'Cần giá hiện tại cho mọi sản phẩm trong danh mục.',
                  style: const TextStyle(color: darkGold, fontSize: 12),
                ),
              ],
            ),
          ),
          const SectionTitle('Tổng quan'),
          VVCard(
            padding: const EdgeInsets.all(14),
            child: Column(
              children: [
                _infoRow('Tổng vốn còn lại', '${formatMoney(cost)} đ'),
                _infoRow(
                  'Lãi/lỗ chưa thực hiện',
                  unrealized == null
                      ? 'Chưa đủ dữ liệu'
                      : '${formatMoney(unrealized)} đ',
                ),
                _infoRow('Lãi/lỗ đã thực hiện', '${formatMoney(realized)} đ'),
                _infoRow('Số danh mục đang nắm giữ', '${positions.length}'),
              ],
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Hiệu quả dựa trên các giao dịch đã ghi nhận và giá tham khảo hiện có. Biểu đồ lịch sử cần dữ liệu thị trường đã xác thực.',
            style: TextStyle(color: secondaryText, fontSize: 11, height: 1.45),
          ),
        ],
      ),
    );
  }
}

class PortfolioReportScreen extends StatelessWidget {
  const PortfolioReportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final model = AppScope.of(context);
    final rows = PortfolioCalculator.positions(model.transactions);
    return Scaffold(
      appBar: AppBar(title: const Text('Báo cáo tài sản')),
      body: ListView(
        padding: const EdgeInsets.all(17),
        children: [
          VVCard(
            padding: const EdgeInsets.all(15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Báo cáo danh mục',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 8),
                _infoRow('Sản phẩm đang nắm giữ', '${rows.length}'),
                _infoRow('Số giao dịch', '${model.transactions.length}'),
                _infoRow(
                  'Thời gian xuất',
                  DateTime.now().toIso8601String().substring(0, 10),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () async {
                final csv = StringBuffer(
                  'san_pham,so_luong_ng,gia_von_vnd,gia_tri_tham_khao_vnd\\n',
                );
                for (final row in rows) {
                  final product = model.product(row.productId);
                  final value = product == null
                      ? ''
                      : row.marketValue(product.sellPerLuong).toString();
                  final name = product?.name ?? row.productId;
                  csv.writeln(
                    '"$name",${row.weightNanoGrams},${row.costBasisVnd},$value',
                  );
                }
                await Clipboard.setData(ClipboardData(text: csv.toString()));
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Đã sao chép báo cáo dạng CSV.'),
                    ),
                  );
                }
              },
              icon: const Icon(Icons.copy_rounded),
              label: const Text('Sao chép báo cáo CSV'),
            ),
          ),
        ],
      ),
    );
  }
}

class LegalInfoScreen extends StatelessWidget {
  const LegalInfoScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Thông tin và pháp lý')),
    body: ListView(
      padding: const EdgeInsets.all(18),
      children: const [
        _DisclaimerCard(),
        SectionTitle('Nguồn dữ liệu'),
        VVCard(
          child: Text(
            'Ứng dụng chưa bật nhà cung cấp dữ liệu giá trực tiếp. Nội dung giá mẫu chỉ dùng để xem giao diện phát triển. Nguồn dữ liệu và điều khoản sử dụng sẽ được công bố khi tích hợp xong.',
            style: TextStyle(height: 1.45),
          ),
        ),
        SectionTitle('Quyền riêng tư'),
        VVCard(
          child: Text(
            'Giao dịch và tài sản cá nhân được lưu trên thiết bị bằng SQLite. Phiên bản này chưa gửi dữ liệu tài chính cá nhân tới backend, Firebase Analytics hoặc dịch vụ quảng cáo.',
            style: TextStyle(height: 1.45),
          ),
        ),
        SectionTitle('Điều khoản sử dụng'),
        VVCard(
          child: Text(
            'Ứng dụng là công cụ tham khảo và ghi chép cá nhân; không phải dịch vụ mua bán vàng, môi giới hay tư vấn đầu tư.',
            style: TextStyle(height: 1.45),
          ),
        ),
      ],
    ),
  );
}

class _DisclaimerCard extends StatelessWidget {
  const _DisclaimerCard();
  @override
  Widget build(BuildContext context) => const VVCard(
    child: Text(
      'Vàng Việt cung cấp thông tin giá vàng tham khảo và các công cụ quản lý tài sản cá nhân. Dữ liệu có thể có độ trễ hoặc chênh lệch so với giá giao dịch thực tế. Ứng dụng không cung cấp dịch vụ mua bán vàng và không đưa ra khuyến nghị đầu tư.',
      style: TextStyle(height: 1.45, fontSize: 12),
    ),
  );
}

class _NoMarketProducts extends StatelessWidget {
  const _NoMarketProducts();
  @override
  Widget build(BuildContext context) => const Center(
    child: Padding(
      padding: EdgeInsets.all(28),
      child: Text(
        'Chưa có nguồn giá trực tiếp. Hãy cấu hình API nhà cung cấp đã được xác thực để sử dụng tính năng này.',
        textAlign: TextAlign.center,
        style: TextStyle(color: secondaryText, height: 1.5),
      ),
    ),
  );
}

class _EmptyText extends StatelessWidget {
  const _EmptyText(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(28),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: const TextStyle(color: secondaryText, height: 1.4),
      ),
    ),
  );
}

Scaffold _simpleScaffold(BuildContext context, String title, Widget body) =>
    Scaffold(
      appBar: AppBar(title: Text(title)),
      body: body,
    );
Widget _infoRow(String title, String value) => Padding(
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
Widget _nav(BuildContext context, IconData icon, String title, Widget page) =>
    Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: VVCard(
        onTap: () =>
            Navigator.push(context, MaterialPageRoute(builder: (_) => page)),
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Icon(icon, color: gold),
            const SizedBox(width: 9),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: secondaryText),
          ],
        ),
      ),
    );
String _formatScaled(int value) {
  const scale = 10000;
  final whole = value ~/ scale;
  final fraction = (value % scale)
      .toString()
      .padLeft(4, '0')
      .replaceFirst(RegExp(r'0+$'), '');
  return fraction.isEmpty ? '$whole' : '$whole,$fraction';
}

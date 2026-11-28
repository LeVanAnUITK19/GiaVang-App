import 'package:flutter/material.dart';

import '../../core/app_state.dart';
import '../../core/design.dart';
import '../../core/models.dart';

const _transactionUnits = <String, int>{
  'lượng': nanoGramsPerLuong,
  'chỉ': 375000000,
  'phân': 37500000,
  'gram': 100000000,
};

class AddTransactionScreen extends StatefulWidget {
  const AddTransactionScreen({super.key, this.initialProductId, this.editing});
  final String? initialProductId;
  final GoldTransaction? editing;
  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  final _formKey = GlobalKey<FormState>();
  late String _productId;
  late String _unit;
  late TradeType _type;
  late DateTime _date;
  final _quantity = TextEditingController();
  final _price = TextEditingController();
  final _fee = TextEditingController(text: '0');
  final _customName = TextEditingController();
  final _brand = TextEditingController();
  final _location = TextEditingController();
  final _notes = TextEditingController();
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final edit = widget.editing;
    _productId = edit?.productId ?? widget.initialProductId ?? 'sjc-bar';
    _unit = 'chỉ';
    _type = edit?.type ?? TradeType.buy;
    _date = edit?.date ?? DateTime.now();
    if (edit != null) {
      final unitNg = _transactionUnits[_unit]!;
      final quantityScaled =
          (edit.weightNanoGrams * 10000 + unitNg ~/ 2) ~/ unitNg;
      _quantity.text = _scaledText(quantityScaled, 10000);
      _price.text =
          (edit.grossAmountVnd *
                  10000 ~/
                  (quantityScaled == 0 ? 1 : quantityScaled))
              .toString();
      _fee.text = edit.feeVnd.toString();
      _customName.text = edit.productName;
      _brand.text = edit.brand;
      _notes.text = edit.note;
    } else {
      _quantity.text = '1';
    }
  }

  @override
  void dispose() {
    _quantity.dispose();
    _price.dispose();
    _fee.dispose();
    _customName.dispose();
    _brand.dispose();
    _location.dispose();
    _notes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final model = AppScope.of(context);
    final product = model.product(_productId);
    final isCustom = product == null;
    final units = _transactionUnits[_unit]!;
    final quantityScaled = parseScaledDecimal(_quantity.text, scale: 10000);
    final weight = (quantityScaled * units + 5000) ~/ 10000;
    final unitPrice = parseMoney(_price.text);
    final gross = (unitPrice * quantityScaled + 5000) ~/ 10000;
    final fee = parseMoney(_fee.text);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.editing == null ? 'Thêm giao dịch' : 'Sửa giao dịch',
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 5, 18, 28),
          children: [
            _typeSelector(),
            const SizedBox(height: 14),
            const Text(
              'Loại vàng',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12),
            ),
            const SizedBox(height: 6),
            DropdownButtonFormField<String>(
              initialValue: product == null ? '__custom__' : _productId,
              items: [
                ...model.products.map(
                  (item) => DropdownMenuItem(
                    value: item.id,
                    child: Text(
                      '${item.brand} · ${item.name}',
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                const DropdownMenuItem(
                  value: '__custom__',
                  child: Text('Khác · nhập sản phẩm'),
                ),
              ],
              onChanged: _saving
                  ? null
                  : (v) => setState(() {
                      if (v != null) _productId = v == '__custom__' ? '' : v;
                    }),
            ),
            if (isCustom) ...[
              const SizedBox(height: 9),
              TextFormField(
                controller: _customName,
                decoration: const InputDecoration(labelText: 'Tên sản phẩm *'),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Nhập tên sản phẩm.' : null,
              ),
              const SizedBox(height: 9),
              TextField(
                controller: _brand,
                decoration: const InputDecoration(
                  labelText: 'Thương hiệu (không bắt buộc)',
                ),
              ),
            ],
            const SizedBox(height: 14),
            const Text(
              'Số lượng',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _quantity,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    onChanged: (_) => setState(() {}),
                    decoration: const InputDecoration(hintText: 'Ví dụ: 1,5'),
                    validator: (v) {
                      final parsed = parseScaledDecimal(v ?? '', scale: 10000);
                      return parsed <= 0 ? 'Số lượng phải lớn hơn 0.' : null;
                    },
                  ),
                ),
                const SizedBox(width: 9),
                SizedBox(
                  width: 135,
                  child: DropdownButtonFormField<String>(
                    initialValue: _unit,
                    items: _transactionUnits.keys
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
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Giá mỗi đơn vị',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12),
                  ),
                ),
                if (product != null)
                  TextButton.icon(
                    onPressed: () => _useMarketPrice(product),
                    icon: const Icon(Icons.price_change_outlined, size: 16),
                    label: const Text('Dùng giá hiện tại'),
                  ),
              ],
            ),
            const SizedBox(height: 2),
            TextFormField(
              controller: _price,
              keyboardType: TextInputType.number,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'Nhập giá thực tế',
                suffixText: 'đ/$_unit',
              ),
              validator: (v) =>
                  parseMoney(v ?? '') <= 0 ? 'Giá phải lớn hơn 0.' : null,
            ),
            const SizedBox(height: 13),
            TextFormField(
              controller: _fee,
              keyboardType: TextInputType.number,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                labelText: 'Phí giao dịch',
                suffixText: 'đ',
              ),
              validator: (v) =>
                  parseMoney(v ?? '') < 0 ? 'Phí không hợp lệ.' : null,
            ),
            const SizedBox(height: 13),
            InkWell(
              onTap: _chooseDate,
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Ngày giao dịch *',
                  suffixIcon: Icon(Icons.calendar_month_outlined),
                ),
                child: Text(_formatDate(_date)),
              ),
            ),
            const SizedBox(height: 13),
            TextField(
              controller: _location,
              decoration: const InputDecoration(
                labelText: 'Cửa hàng / địa điểm (không bắt buộc)',
              ),
            ),
            const SizedBox(height: 13),
            TextField(
              controller: _notes,
              maxLines: 2,
              decoration: const InputDecoration(labelText: 'Ghi chú'),
            ),
            const SizedBox(height: 13),
            VVCard(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Tổng tiền giao dịch',
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                  Text(
                    '${formatMoney(gross)} đ',
                    style: const TextStyle(
                      color: darkGold,
                      fontWeight: FontWeight.w900,
                      fontSize: 18,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 6),
            Text(
              '${formatQuantity(weight)} ${_type == TradeType.buy ? 'được cộng vào danh mục' : 'sẽ được trừ khỏi danh mục'} · Phí ${formatMoney(fee)} đ',
              style: const TextStyle(color: secondaryText, fontSize: 11),
            ),
            const SizedBox(height: 15),
            SizedBox(
              height: 50,
              child: FilledButton.icon(
                onPressed: _saving
                    ? null
                    : () => _save(model, gross, weight, fee),
                icon: _saving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.check_rounded),
                label: Text(_saving ? 'Đang lưu...' : 'Lưu giao dịch'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _typeSelector() => Row(
    children: [
      Expanded(
        child: ChoiceChip(
          label: const SizedBox(
            width: double.infinity,
            child: Text('Mua vàng', textAlign: TextAlign.center),
          ),
          selected: _type == TradeType.buy,
          onSelected: (_) => setState(() {
            _type = TradeType.buy;
            _price.clear();
          }),
          selectedColor: gold,
          showCheckmark: false,
          labelStyle: TextStyle(
            color: _type == TradeType.buy ? Colors.white : null,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      const SizedBox(width: 7),
      Expanded(
        child: ChoiceChip(
          label: const SizedBox(
            width: double.infinity,
            child: Text('Bán vàng', textAlign: TextAlign.center),
          ),
          selected: _type == TradeType.sell,
          onSelected: (_) => setState(() {
            _type = TradeType.sell;
            _price.clear();
          }),
          selectedColor: gold,
          showCheckmark: false,
          labelStyle: TextStyle(
            color: _type == TradeType.sell ? Colors.white : null,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    ],
  );

  Future<void> _chooseDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (date != null) setState(() => _date = date);
  }

  void _useMarketPrice(GoldProduct product) {
    final perLuong = _type == TradeType.buy
        ? product.sellPerLuong
        : product.buyPerLuong;
    final perUnit =
        (perLuong * _transactionUnits[_unit]! + nanoGramsPerLuong ~/ 2) ~/
        nanoGramsPerLuong;
    _price.text = perUnit.toString();
    setState(() {});
  }

  Future<void> _save(AppModel model, int gross, int weight, int fee) async {
    if (!_formKey.currentState!.validate()) return;
    final price = parseMoney(_price.text);
    if (weight <= 0 || gross <= 0 || price <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Số lượng và giá giao dịch phải lớn hơn 0.'),
        ),
      );
      return;
    }
    if (fee < 0 || fee > gross) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Phí phải hợp lệ và không vượt tổng tiền giao dịch.'),
        ),
      );
      return;
    }
    final product = model.product(_productId);
    final name = product?.name ?? _customName.text.trim();
    final brand = product?.brand ?? _brand.text.trim();
    if (name.isEmpty) return;
    final id = product?.id ?? _customProductId(name, brand);
    final item = GoldTransaction(
      id:
          widget.editing?.id ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      type: _type,
      productId: id,
      productName: name,
      brand: brand,
      weightNanoGrams: weight,
      grossAmountVnd: gross,
      feeVnd: fee,
      date: DateTime(_date.year, _date.month, _date.day),
      note: [
        _location.text.trim(),
        _notes.text.trim(),
      ].where((e) => e.isNotEmpty).join(' · '),
    );
    setState(() => _saving = true);
    try {
      await model.putTransaction(item);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Đã lưu giao dịch trên thiết bị.')),
      );
      Navigator.pop(context);
    } on FormatException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.message)));
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Không thể lưu giao dịch: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  String _customProductId(String name, String brand) {
    final normalized = '${brand}_$name'
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
        .replaceAll(RegExp(r'^-+|-+$'), '');
    return 'custom-${normalized.isEmpty ? DateTime.now().millisecondsSinceEpoch : normalized}';
  }

  String _formatDate(DateTime value) =>
      '${value.day.toString().padLeft(2, '0')}/${value.month.toString().padLeft(2, '0')}/${value.year}';
}

String _scaledText(int value, int scale) {
  final digits = scale.toString().length - 1;
  final whole = value ~/ scale;
  final fraction = (value % scale)
      .toString()
      .padLeft(digits, '0')
      .replaceFirst(RegExp(r'0+$'), '');
  return fraction.isEmpty ? '$whole' : '$whole.$fraction';
}

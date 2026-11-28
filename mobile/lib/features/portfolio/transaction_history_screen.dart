import 'package:flutter/material.dart';

import '../../core/app_state.dart';
import '../../core/design.dart';
import '../../core/models.dart';
import 'transaction_form.dart';

class TransactionHistoryScreen extends StatelessWidget {
  const TransactionHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final model = AppScope.of(context);
    final rows = [...model.transactions]
      ..sort((a, b) => b.date.compareTo(a.date));
    return Scaffold(
      appBar: AppBar(title: const Text('Lịch sử giao dịch')),
      body: rows.isEmpty
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(28),
                child: Text(
                  'Chưa có giao dịch nào được ghi nhận.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: secondaryText),
                ),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(14),
              itemCount: rows.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final item = rows[index];
                final product = model.product(item.productId);
                final name = product?.name ?? item.productName;
                return VVCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 8,
                  ),
                  child: Row(
                    children: [
                      Icon(
                        item.type == TradeType.buy
                            ? Icons.south_west_rounded
                            : Icons.north_east_rounded,
                        color: item.type == TradeType.buy ? positive : negative,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              name.isEmpty ? 'Sản phẩm đã lưu' : name,
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 12,
                              ),
                            ),
                            Text(
                              '${item.type == TradeType.buy ? 'Mua' : 'Bán'} · ${_date(item.date)} · ${formatQuantity(item.weightNanoGrams)}',
                              style: const TextStyle(
                                color: secondaryText,
                                fontSize: 10,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            '${formatMoney(item.grossAmountVnd)} đ',
                            style: const TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 11,
                            ),
                          ),
                          Text(
                            'Phí ${formatMoney(item.feeVnd)} đ',
                            style: const TextStyle(
                              color: secondaryText,
                              fontSize: 9,
                            ),
                          ),
                        ],
                      ),
                      PopupMenuButton<String>(
                        onSelected: (action) async {
                          if (action == 'edit') {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    AddTransactionScreen(editing: item),
                              ),
                            );
                          } else if (action == 'delete') {
                            final confirm = await showDialog<bool>(
                              context: context,
                              builder: (dialogContext) => AlertDialog(
                                title: const Text('Xóa giao dịch?'),
                                content: const Text(
                                  'Danh mục sẽ được tính lại theo ngày giao dịch. Hành động này không thể hoàn tác.',
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.pop(dialogContext, false),
                                    child: const Text('Hủy'),
                                  ),
                                  FilledButton(
                                    onPressed: () =>
                                        Navigator.pop(dialogContext, true),
                                    child: const Text('Xóa'),
                                  ),
                                ],
                              ),
                            );
                            if (confirm == true) {
                              try {
                                await model.removeTransaction(item.id);
                              } catch (error) {
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text('Không thể xóa: $error'),
                                    ),
                                  );
                                }
                              }
                            }
                          }
                        },
                        itemBuilder: (_) => const [
                          PopupMenuItem(value: 'edit', child: Text('Sửa')),
                          PopupMenuItem(value: 'delete', child: Text('Xóa')),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }

  String _date(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
}

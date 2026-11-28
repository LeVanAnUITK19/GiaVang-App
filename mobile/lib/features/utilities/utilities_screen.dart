import 'package:flutter/material.dart';

import '../../core/design.dart';
import '../portfolio/transaction_history_screen.dart';
import 'utility_pages.dart';

class UtilitiesScreen extends StatelessWidget {
  const UtilitiesScreen({super.key});

  @override
  Widget build(BuildContext context) => SafeArea(
    child: ListView(
      padding: const EdgeInsets.fromLTRB(18, 15, 18, 24),
      children: [
        const Text(
          'Tiện ích',
          style: TextStyle(fontSize: 23, fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 13),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 9,
          crossAxisSpacing: 9,
          childAspectRatio: 1.21,
          children: [
            _tool(
              context,
              Icons.calculate_outlined,
              'Tính giá vàng',
              'Tính tiền mua/bán',
              const GoldCalculatorScreen(),
            ),
            _tool(
              context,
              Icons.swap_horiz_rounded,
              'Quy đổi đơn vị',
              'Lượng, chỉ, phân, gram, ounce',
              const UnitConverterScreen(),
            ),
            _tool(
              context,
              Icons.notifications_active_outlined,
              'Cảnh báo giá',
              'Nhắc khi đạt mức giá',
              const PriceAlertsScreen(),
            ),
            _tool(
              context,
              Icons.compare_arrows_rounded,
              'So sánh giá',
              'So sánh giữa thương hiệu',
              const ComparePricesScreen(),
            ),
            _tool(
              context,
              Icons.savings_outlined,
              'Kế hoạch tích lũy',
              'Đặt mục tiêu mua vàng',
              const SavingGoalsScreen(),
            ),
            _tool(
              context,
              Icons.menu_book_outlined,
              'Kiến thức về vàng',
              'Kinh nghiệm, lưu ý cơ bản',
              const GoldKnowledgeScreen(),
            ),
          ],
        ),
        const SectionTitle(
          'Cá nhân',
          padding: EdgeInsets.fromLTRB(2, 19, 2, 9),
        ),
        _setting(
          context,
          Icons.favorite_border_rounded,
          'Giá vàng yêu thích',
          const FavoritesScreen(),
        ),
        _setting(
          context,
          Icons.receipt_long_outlined,
          'Lịch sử giao dịch',
          const TransactionHistoryScreen(),
        ),
        _setting(
          context,
          Icons.query_stats_rounded,
          'Hiệu quả đầu tư',
          const InvestmentPerformanceScreen(),
        ),
        _setting(
          context,
          Icons.description_outlined,
          'Xuất báo cáo tài sản',
          const PortfolioReportScreen(),
        ),
        const SectionTitle(
          'Ứng dụng',
          padding: EdgeInsets.fromLTRB(2, 19, 2, 9),
        ),
        _setting(
          context,
          Icons.settings_outlined,
          'Cài đặt ứng dụng',
          const SettingsScreen(),
        ),
        _setting(
          context,
          Icons.cloud_upload_outlined,
          'Sao lưu / Khôi phục dữ liệu',
          const BackupRestoreScreen(),
        ),
        _setting(
          context,
          Icons.privacy_tip_outlined,
          'Quyền riêng tư và điều khoản',
          const LegalInfoScreen(),
        ),
      ],
    ),
  );

  Widget _tool(
    BuildContext context,
    IconData icon,
    String title,
    String sub,
    Widget page,
  ) => VVCard(
    onTap: () =>
        Navigator.push(context, MaterialPageRoute(builder: (_) => page)),
    padding: const EdgeInsets.fromLTRB(10, 11, 10, 9),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, color: gold, size: 27),
        const SizedBox(height: 6),
        Text(
          title,
          textAlign: TextAlign.center,
          style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13),
        ),
        const SizedBox(height: 3),
        Text(
          sub,
          textAlign: TextAlign.center,
          maxLines: 2,
          style: const TextStyle(
            color: secondaryText,
            fontSize: 10,
            height: 1.2,
          ),
        ),
      ],
    ),
  );

  Widget _setting(
    BuildContext context,
    IconData icon,
    String title,
    Widget page,
  ) => Padding(
    padding: const EdgeInsets.only(bottom: 7),
    child: VVCard(
      onTap: () =>
          Navigator.push(context, MaterialPageRoute(builder: (_) => page)),
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
      child: Row(
        children: [
          Icon(icon, color: darkGold, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
            ),
          ),
          const Icon(Icons.chevron_right_rounded, color: secondaryText),
        ],
      ),
    ),
  );
}

import 'package:flutter/material.dart';

import '../core/app_state.dart';
import '../core/design.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  int _page = 0;
  static const _pages = [
    (
      Icons.show_chart_rounded,
      'Theo dõi giá vàng mỗi ngày',
      'Xem giá mua, giá bán và biến động của các thương hiệu trên một màn hình.',
    ),
    (
      Icons.account_balance_wallet_outlined,
      'Quản lý tài sản vàng',
      'Lưu giao dịch riêng trên thiết bị và theo dõi giá vốn, lãi lỗ của bạn.',
    ),
    (
      Icons.notifications_active_outlined,
      'Chủ động với mức giá mục tiêu',
      'Tạo nhắc giá theo sản phẩm để tiện theo dõi thị trường.',
    ),
  ];

  Future<void> _finish() => AppScope.of(context).finishOnboarding();

  @override
  Widget build(BuildContext context) {
    final page = _pages[_page];
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: _finish,
                  child: const Text('Bỏ qua'),
                ),
              ),
              const Spacer(),
              Container(
                width: 178,
                height: 178,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: champagne.withValues(alpha: .72),
                ),
                child: Icon(page.$1, size: 82, color: gold),
              ),
              const SizedBox(height: 36),
              Text(
                page.$2,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                page.$3,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: secondaryText,
                  height: 1.5,
                  fontSize: 15,
                ),
              ),
              const Spacer(),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  3,
                  (i) => AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: i == _page ? 22 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: i == _page ? gold : borderColor,
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton(
                  onPressed: () {
                    if (_page == 2) {
                      _finish();
                    } else {
                      setState(() => _page++);
                    }
                  },
                  child: Text(_page == 2 ? 'Bắt đầu sử dụng' : 'Tiếp tục'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

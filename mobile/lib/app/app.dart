import 'package:flutter/material.dart';

import '../core/app_state.dart';
import '../core/design.dart';
import 'onboarding.dart';
import 'shell.dart';

class VangVietApp extends StatefulWidget {
  const VangVietApp({super.key, required this.model});
  final AppModel model;

  @override
  State<VangVietApp> createState() => _VangVietAppState();
}

class _VangVietAppState extends State<VangVietApp> {
  @override
  void initState() {
    super.initState();
    widget.model.initialize();
  }

  @override
  Widget build(BuildContext context) => AppScope(
    model: widget.model,
    child: AnimatedBuilder(
      animation: widget.model,
      builder: (context, _) => MaterialApp(
        title: 'Vàng Việt - Giá vàng hôm nay',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(dark: false),
        darkTheme: buildTheme(dark: true),
        themeMode: widget.model.darkMode ? ThemeMode.dark : ThemeMode.light,
        home: !widget.model.ready
            ? const _SplashScreen()
            : widget.model.onboardingDone
            ? const MainShell()
            : const OnboardingScreen(),
      ),
    ),
  );
}

class _SplashScreen extends StatelessWidget {
  const _SplashScreen();
  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const VangVietLogo(size: 88),
          const SizedBox(height: 18),
          Text(
            'Vàng Việt',
            style: Theme.of(context).textTheme.headlineMedium
                ?.copyWith(fontWeight: FontWeight.w900, color: darkGold),
          ),
          const SizedBox(height: 5),
          const Text('Theo dõi giá vàng • Quản lý tài sản'),
          const SizedBox(height: 24),
          const SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(strokeWidth: 2, color: gold),
          ),
        ],
      ),
    ),
  );
}

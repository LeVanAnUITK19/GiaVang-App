import 'package:flutter/material.dart';

const gold = Color(0xFFB8860B);
const darkGold = Color(0xFF805000);
const lightGold = Color(0xFFF5D78E);
const champagne = Color(0xFFFFF0CD);
const warmWhite = Color(0xFFFFFDF8);
const positive = Color(0xFF16803D);
const negative = Color(0xFFDC2626);
const secondaryText = Color(0xFF746E65);
const borderColor = Color(0xFFEDE4D4);

ThemeData buildTheme({required bool dark}) {
  final scheme = ColorScheme.fromSeed(
    seedColor: gold,
    brightness: dark ? Brightness.dark : Brightness.light,
    primary: dark ? lightGold : gold,
    secondary: dark ? lightGold : darkGold,
    surface: dark ? const Color(0xFF211E19) : Colors.white,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: dark ? const Color(0xFF171511) : warmWhite,
    appBarTheme: AppBarTheme(
      backgroundColor: dark ? const Color(0xFF171511) : warmWhite,
      foregroundColor: scheme.onSurface,
      centerTitle: false,
      elevation: 0,
      titleTextStyle: TextStyle(
        color: scheme.onSurface,
        fontSize: 21,
        fontWeight: FontWeight.w800,
      ),
    ),
    cardTheme: CardThemeData(
      color: scheme.surface,
      elevation: dark ? 0 : 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: dark
              ? const Color(0xFF39342B)
              : borderColor.withValues(alpha: .75),
        ),
      ),
      margin: EdgeInsets.zero,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: dark ? const Color(0xFF29251F) : const Color(0xFFFFFCF6),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(color: borderColor),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(color: borderColor),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(color: gold, width: 1.5),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      height: 68,
      backgroundColor: scheme.surface,
      indicatorColor: champagne.withValues(alpha: dark ? .13 : .75),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => TextStyle(
          fontSize: 11,
          fontWeight: states.contains(WidgetState.selected)
              ? FontWeight.w800
              : FontWeight.w500,
        ),
      ),
    ),
    dividerColor: borderColor,
    textTheme: ThemeData(brightness: dark ? Brightness.dark : Brightness.light)
        .textTheme
        .apply(bodyColor: scheme.onSurface, displayColor: scheme.onSurface),
  );
}

class VangVietLogo extends StatelessWidget {
  const VangVietLogo({super.key, this.size = 42});
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(size * .28),
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFFFD767), Color(0xFFD89400), Color(0xFF8E4B00)],
      ),
      boxShadow: [
        BoxShadow(
          color: darkGold.withValues(alpha: .24),
          blurRadius: 10,
          offset: const Offset(0, 4),
        ),
      ],
    ),
    child: Stack(
      alignment: Alignment.center,
      children: [
        Icon(
          Icons.auto_graph_rounded,
          size: size * .63,
          color: const Color(0xFFFFF7D5),
        ),
        Positioned(
          bottom: size * .15,
          child: Icon(
            Icons.circle,
            size: size * .12,
            color: const Color(0xFFFFF5CE),
          ),
        ),
      ],
    ),
  );
}

class VVCard extends StatelessWidget {
  const VVCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.gradient,
    this.onTap,
    this.margin,
  });
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Gradient? gradient;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry? margin;

  @override
  Widget build(BuildContext context) {
    final decoration = BoxDecoration(
      color: Theme.of(context).colorScheme.surface,
      gradient: gradient,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(
        color: Theme.of(context).brightness == Brightness.dark
            ? const Color(0xFF39342B)
            : borderColor.withValues(alpha: .75),
      ),
      boxShadow: Theme.of(context).brightness == Brightness.dark
          ? const []
          : [
              BoxShadow(
                color: const Color(0xFF805000).withValues(alpha: .06),
                blurRadius: 16,
                offset: const Offset(0, 5),
              ),
            ],
    );
    final content = Container(
      padding: padding,
      decoration: decoration,
      child: child,
    );
    return Padding(
      padding: margin ?? EdgeInsets.zero,
      child: onTap == null
          ? content
          : Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: onTap,
                borderRadius: BorderRadius.circular(18),
                child: content,
              ),
            ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(
    this.title, {
    super.key,
    this.action,
    this.onAction,
    this.padding = const EdgeInsets.fromLTRB(2, 19, 2, 10),
  });
  final String title;
  final String? action;
  final VoidCallback? onAction;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => Padding(
    padding: padding,
    child: Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
          ),
        ),
        if (action != null)
          TextButton(
            onPressed: onAction,
            child: Text(
              action!,
              style: const TextStyle(color: gold, fontWeight: FontWeight.w700),
            ),
          ),
      ],
    ),
  );
}

class ChangePill extends StatelessWidget {
  const ChangePill({super.key, required this.value, this.compact = false});
  final int value;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final up = value >= 0;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 10,
        vertical: compact ? 4 : 6,
      ),
      decoration: BoxDecoration(
        color: (up ? positive : negative).withValues(alpha: .12),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            up ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded,
            size: compact ? 12 : 14,
            color: up ? positive : negative,
          ),
          const SizedBox(width: 3),
          Text(
            '${formatMoney(value.abs())} đ',
            style: TextStyle(
              fontSize: compact ? 11 : 12,
              fontWeight: FontWeight.w800,
              color: up ? positive : negative,
            ),
          ),
        ],
      ),
    );
  }
}

String formatMoney(int value) {
  final digits = value.abs().toString();
  final grouped = digits.replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (_) => '.',
  );
  return '${value < 0 ? '-' : ''}$grouped';
}

String formatSignedMoney(int value) =>
    '${value > 0
        ? '+'
        : value < 0
        ? '−'
        : ''}${formatMoney(value.abs())}';

class GoldLineChart extends StatelessWidget {
  const GoldLineChart({
    super.key,
    this.values,
    this.height = 140,
    this.showGrid = true,
    this.color = gold,
  });
  final List<int>? values;
  final double height;
  final bool showGrid;
  final Color color;

  @override
  Widget build(BuildContext context) {
    if (values == null || values!.length < 2) {
      return SizedBox(
        height: height,
        child: Center(
          child: Text(
            'Chưa có đủ dữ liệu lịch sử để vẽ biểu đồ.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Theme.of(context).hintColor),
          ),
        ),
      );
    }
    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(
        painter: _GoldChartPainter(
          values!,
          color,
          Theme.of(context).brightness == Brightness.dark,
          showGrid,
        ),
      ),
    );
  }
}

class _GoldChartPainter extends CustomPainter {
  _GoldChartPainter(this.values, this.color, this.dark, this.showGrid);
  final List<int> values;
  final Color color;
  final bool dark;
  final bool showGrid;

  @override
  void paint(Canvas canvas, Size size) {
    const inset = 8.0;
    final rect = Rect.fromLTWH(
      inset,
      inset,
      size.width - inset * 2,
      size.height - inset * 2,
    );
    if (showGrid) {
      final grid = Paint()
        ..color = (dark ? Colors.white : darkGold).withValues(alpha: .10)
        ..strokeWidth = 1;
      for (var i = 0; i < 4; i++) {
        final y = rect.top + rect.height * i / 3;
        canvas.drawLine(Offset(rect.left, y), Offset(rect.right, y), grid);
      }
    }
    final minValue = values.reduce((a, b) => a < b ? a : b).toDouble();
    final maxValue = values.reduce((a, b) => a > b ? a : b).toDouble();
    final range = (maxValue - minValue).abs() < 1 ? 1.0 : maxValue - minValue;
    final points = <Offset>[];
    for (var i = 0; i < values.length; i++) {
      final x = rect.left + rect.width * i / (values.length - 1);
      final y =
          rect.bottom -
          ((values[i] - minValue) / range) * (rect.height * .82) -
          rect.height * .09;
      points.add(Offset(x, y));
    }
    final line = Path()..moveTo(points.first.dx, points.first.dy);
    for (var i = 1; i < points.length; i++) {
      final previous = points[i - 1];
      final current = points[i];
      final midpoint = (previous.dx + current.dx) / 2;
      line.cubicTo(
        midpoint,
        previous.dy,
        midpoint,
        current.dy,
        current.dx,
        current.dy,
      );
    }
    final area = Path.from(line)
      ..lineTo(points.last.dx, rect.bottom)
      ..lineTo(points.first.dx, rect.bottom)
      ..close();
    canvas.drawPath(
      area,
      Paint()
        ..shader = LinearGradient(
          colors: [color.withValues(alpha: .30), color.withValues(alpha: .015)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(rect),
    );
    canvas.drawPath(
      line,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.drawCircle(points.last, 4.5, Paint()..color = color);
    canvas.drawCircle(points.last, 2.0, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant _GoldChartPainter oldDelegate) =>
      oldDelegate.values != values ||
      oldDelegate.color != color ||
      oldDelegate.dark != dark;
}

const demoSjcHistory = <int>[
  118700000,
  119050000,
  118950000,
  119350000,
  119200000,
  119550000,
  119450000,
  119900000,
  119720000,
  120100000,
  119960000,
  120300000,
];

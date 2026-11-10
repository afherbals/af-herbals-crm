import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart' show NumberFormat;
import 'package:supabase_flutter/supabase_flutter.dart';
import '../config.dart';
import '../services/orders_controller.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/order_sheet.dart';

class DashboardTab extends StatelessWidget {
  final OrdersController ctrl;
  final VoidCallback onSeeAll;
  const DashboardTab({super.key, required this.ctrl, required this.onSeeAll});

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good morning';
    if (h < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: ctrl,
      builder: (context, _) {
        final total = ctrl.all.length;
        final stats = [
          ('Total', total, AppColors.accent, Icons.inventory_2_rounded),
          ('Pending', ctrl.countStatus('Pending'), AppColors.amber, Icons.hourglass_top_rounded),
          ('In Transit', ctrl.countStatus('In Transit'), AppColors.blue, Icons.local_shipping_rounded),
          ('Delivered', ctrl.countStatus('Delivered'), AppColors.accent, Icons.check_circle_rounded),
        ];
        return SafeArea(
          bottom: false,
          child: RefreshIndicator(
            color: AppColors.accent,
            backgroundColor: AppColors.card,
            onRefresh: ctrl.load,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 130),
              children: [
                Row(children: [
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(_greeting(), style: const TextStyle(color: AppColors.text2, fontSize: 13)),
                      const Text('AF Herbals',
                          style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, letterSpacing: -.6)),
                    ]),
                  ),
                  IconButton(
                    tooltip: 'Sign out',
                    onPressed: () => Supabase.instance.client.auth.signOut(),
                    icon: const Icon(Icons.logout_rounded, color: AppColors.text2),
                  ),
                ]).animate().fadeIn(duration: 400.ms).slideY(begin: -.15, end: 0),
                const SizedBox(height: 18),
                // revenue hero
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFF0F6B4F), Color(0xFF00A887)],
                    ),
                    boxShadow: [BoxShadow(color: AppColors.accent.withAlpha(60), blurRadius: 28, offset: const Offset(0, 10))],
                  ),
                  child: Row(children: [
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        const Text("Today's revenue", style: TextStyle(color: Colors.white70, fontSize: 12.5)),
                        const SizedBox(height: 4),
                        AnimatedCount(
                          ctrl.revenueToday,
                          prefix: 'LKR ',
                          format: (v) => NumberFormat('#,##0').format(v),
                          style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w900, color: Colors.white),
                        ),
                        const SizedBox(height: 6),
                        Text('${ctrl.ordersToday} orders today',
                            style: const TextStyle(color: Colors.white70, fontSize: 12)),
                      ]),
                    ),
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(color: Colors.white.withAlpha(34), shape: BoxShape.circle),
                      child: const Icon(Icons.trending_up_rounded, color: Colors.white, size: 30),
                    ),
                  ]),
                ).animate().fadeIn(delay: 100.ms, duration: 450.ms).slideY(begin: .12, end: 0),
                const SizedBox(height: 14),
                Row(children: [
                  Expanded(child: _StatCard(stats[0], 0)),
                  const SizedBox(width: 12),
                  Expanded(child: _StatCard(stats[1], 1)),
                ]),
                const SizedBox(height: 12),
                Row(children: [
                  Expanded(child: _StatCard(stats[2], 2)),
                  const SizedBox(width: 12),
                  Expanded(child: _StatCard(stats[3], 3)),
                ]),
                const SizedBox(height: 18),
                _Panel(
                  title: 'Status breakdown',
                  delay: 450,
                  child: _StatusBar(
                    parts: [
                      for (final s in AppConfig.statuses) (s, ctrl.countStatus(s)),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                _Panel(
                  title: 'Last 7 days',
                  delay: 550,
                  child: SizedBox(
                    height: 150,
                    child: TweenAnimationBuilder<double>(
                      tween: Tween<double>(begin: 0, end: 1),
                      duration: const Duration(milliseconds: 1000),
                      curve: Curves.easeOutCubic,
                      builder: (_, p, __) => CustomPaint(
                        size: Size.infinite,
                        painter: _BarsPainter(ctrl.last7Days(), ctrl.last7Labels(), p),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Row(children: [
                  const Text('Recent orders', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
                  const Spacer(),
                  TextButton(onPressed: onSeeAll, child: const Text('See all')),
                ]),
                for (var i = 0; i < math.min(5, ctrl.all.length); i++)
                  _RecentTile(ctrl: ctrl, index: i),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _StatCard extends StatelessWidget {
  final (String, int, Color, IconData) s;
  final int i;
  const _StatCard(this.s, this.i);

  @override
  Widget build(BuildContext context) {
    final (label, value, color, icon) = s;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(color: color.withAlpha(30), borderRadius: BorderRadius.circular(12)),
          child: Icon(icon, color: color, size: 20),
        ),
        const SizedBox(height: 12),
        AnimatedCount(value, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900)),
        Text(label, style: const TextStyle(color: AppColors.text2, fontSize: 12.5)),
      ]),
    ).animate().fadeIn(delay: (220 + 80 * i).ms, duration: 400.ms).slideY(begin: .2, end: 0, curve: Curves.easeOut);
  }
}

class _Panel extends StatelessWidget {
  final String title;
  final Widget child;
  final int delay;
  const _Panel({required this.title, required this.child, required this.delay});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14.5)),
        const SizedBox(height: 14),
        child,
      ]),
    ).animate().fadeIn(delay: delay.ms, duration: 400.ms).slideY(begin: .15, end: 0);
  }
}

class _StatusBar extends StatelessWidget {
  final List<(String, int)> parts;
  const _StatusBar({required this.parts});

  @override
  Widget build(BuildContext context) {
    final total = parts.fold<int>(0, (a, p) => a + p.$2);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      LayoutBuilder(builder: (context, box) {
        return TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0, end: 1),
          duration: const Duration(milliseconds: 900),
          curve: Curves.easeOutCubic,
          builder: (_, p, __) => ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Container(
              height: 12,
              width: box.maxWidth,
              color: AppColors.border,
              alignment: Alignment.centerLeft,
              child: Row(children: [
                if (total > 0)
                  for (final part in parts)
                    if (part.$2 > 0)
                      Container(
                        width: box.maxWidth * (part.$2 / total) * p,
                        height: 12,
                        color: AppColors.status(part.$1),
                      ),
              ]),
            ),
          ),
        );
      }),
      const SizedBox(height: 14),
      Wrap(spacing: 16, runSpacing: 8, children: [
        for (final part in parts)
          Row(mainAxisSize: MainAxisSize.min, children: [
            Container(width: 9, height: 9, decoration: BoxDecoration(color: AppColors.status(part.$1), shape: BoxShape.circle)),
            const SizedBox(width: 6),
            Text('${part.$1} ${part.$2}', style: const TextStyle(color: AppColors.text2, fontSize: 12)),
          ]),
      ]),
    ]);
  }
}

class _BarsPainter extends CustomPainter {
  final List<int> values;
  final List<String> labels;
  final double progress;
  _BarsPainter(this.values, this.labels, this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final maxV = math.max(1, values.fold<int>(0, math.max));
    final chartH = size.height - 24;
    final slot = size.width / values.length;
    final barW = slot * 0.5;
    for (var i = 0; i < values.length; i++) {
      final h = (values[i] / maxV) * (chartH - 18) * progress;
      final x = slot * i + (slot - barW) / 2;
      final rect = RRect.fromRectAndRadius(
        Rect.fromLTWH(x, chartH - h, barW, math.max(h, 3)),
        const Radius.circular(8),
      );
      final paint = Paint()
        ..shader = const LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: [Color(0xFF0F6B4F), AppColors.accent],
        ).createShader(rect.outerRect);
      canvas.drawRRect(rect, paint);

      _text(canvas, '${values[i]}', Offset(x + barW / 2, chartH - h - 14), 11, AppColors.text, bold: true);
      _text(canvas, labels[i], Offset(x + barW / 2, chartH + 6), 11, AppColors.text3);
    }
  }

  void _text(Canvas c, String t, Offset center, double size, Color color, {bool bold = false}) {
    final tp = TextPainter(
      text: TextSpan(
        text: t,
        style: TextStyle(color: color, fontSize: size, fontWeight: bold ? FontWeight.w800 : FontWeight.w500),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(c, Offset(center.dx - tp.width / 2, center.dy));
  }

  @override
  bool shouldRepaint(covariant _BarsPainter old) =>
      old.progress != progress || old.values.join() != values.join();
}

class _RecentTile extends StatelessWidget {
  final OrdersController ctrl;
  final int index;
  const _RecentTile({required this.ctrl, required this.index});

  @override
  Widget build(BuildContext context) {
    final o = ctrl.all[index];
    return GestureDetector(
      onTap: () => OrderSheet.show(context, ctrl, o),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(color: AppColors.status(o.status).withAlpha(30), shape: BoxShape.circle),
            child: Icon(Icons.local_shipping_rounded, size: 19, color: AppColors.status(o.status)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(o.recipient, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700)),
              Text('#${o.id}  -  ${o.toCity}', style: const TextStyle(color: AppColors.text3, fontSize: 12)),
            ]),
          ),
          StatusBadge(o.status),
        ]),
      ),
    ).animate().fadeIn(delay: (700 + 70 * index).ms, duration: 350.ms).slideX(begin: .08, end: 0);
  }
}

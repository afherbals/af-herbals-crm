import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import '../config.dart';
import '../models/order.dart';
import '../services/orders_controller.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/order_sheet.dart';

class OrdersTab extends StatefulWidget {
  final OrdersController ctrl;
  const OrdersTab({super.key, required this.ctrl});
  @override
  State<OrdersTab> createState() => _OrdersTabState();
}

class _OrdersTabState extends State<OrdersTab> {
  final _search = TextEditingController();
  OrdersController get ctrl => widget.ctrl;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _pickRange() async {
    final now = DateTime.now();
    final r = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2024),
      lastDate: now.add(const Duration(days: 1)),
      builder: (c, child) => Theme(
        data: Theme.of(c).copyWith(
          colorScheme: Theme.of(c).colorScheme.copyWith(
                primary: AppColors.accent,
                onPrimary: Colors.black,
                surface: AppColors.bg2,
              ),
        ),
        child: child!,
      ),
    );
    if (r == null) return;
    final iso = DateFormat('yyyy-MM-dd');
    final f = DateFormat('d MMM');
    ctrl.setDate('range',
        from: iso.format(r.start), to: iso.format(r.end), label: '${f.format(r.start)} - ${f.format(r.end)}');
  }

  void _open(Order o) {
    if (ctrl.selecting) {
      ctrl.toggle(o.id);
    } else {
      OrderSheet.show(context, ctrl, o);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: ctrl,
      builder: (context, _) {
        final items = ctrl.filtered;
        return SafeArea(
          bottom: false,
          child: Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 12, 0),
              child: Row(children: [
                const Text('Orders', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900, letterSpacing: -.5)),
                const SizedBox(width: 10),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  child: Container(
                    key: ValueKey(items.length),
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.accent.withAlpha(30),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text('${items.length}',
                        style: const TextStyle(color: AppColors.accent, fontWeight: FontWeight.w800, fontSize: 12)),
                  ),
                ),
                const Spacer(),
                IconButton(
                  tooltip: 'Select all shown',
                  onPressed: items.isEmpty ? null : ctrl.selectAllShown,
                  icon: const Icon(Icons.checklist_rounded, color: AppColors.accent),
                ),
              ]),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 10),
              child: TextField(
                controller: _search,
                onChanged: ctrl.setQuery,
                decoration: fieldDeco('Search name, phone, ID, district', icon: Icons.search_rounded).copyWith(
                  suffixIcon: _search.text.isEmpty
                      ? null
                      : IconButton(
                          icon: const Icon(Icons.close_rounded, size: 18),
                          onPressed: () {
                            _search.clear();
                            ctrl.setQuery('');
                          },
                        ),
                ),
              ),
            ),
            SizedBox(
              height: 38,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                children: [
                  Pill(
                    label: 'All dates',
                    icon: Icons.calendar_month_rounded,
                    active: ctrl.dateMode == 'all',
                    onTap: () => ctrl.setDate('all'),
                  ),
                  const SizedBox(width: 8),
                  Pill(label: 'Today', active: ctrl.dateMode == 'today', onTap: () => ctrl.setDate('today')),
                  const SizedBox(width: 8),
                  Pill(label: 'Yesterday', active: ctrl.dateMode == 'yesterday', onTap: () => ctrl.setDate('yesterday')),
                  const SizedBox(width: 8),
                  Pill(
                    label: ctrl.dateMode == 'range' ? ctrl.rangeLabel : 'Pick range',
                    icon: Icons.date_range_rounded,
                    active: ctrl.dateMode == 'range',
                    onTap: _pickRange,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 38,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                children: [
                  for (final s in ['All', ...AppConfig.statuses])
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: Pill(
                        label: s,
                        active: ctrl.statusFilter == s,
                        color: s == 'All' ? AppColors.accent : AppColors.status(s),
                        onTap: () => ctrl.setStatusFilter(s),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 6),
            Expanded(child: _body(items)),
          ]),
        );
      },
    );
  }

  Widget _body(List<Order> items) {
    if (ctrl.loading && ctrl.all.isEmpty) {
      return ListView.builder(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
        itemCount: 6,
        itemBuilder: (_, __) => Container(
          height: 84,
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(18)),
        ).animate(onPlay: (c) => c.repeat()).shimmer(duration: 1200.ms, color: Colors.white10),
      );
    }
    if (ctrl.error != null && ctrl.all.isEmpty) {
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.cloud_off_rounded, size: 46, color: AppColors.text3),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 30),
            child: Text(ctrl.error!, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.text2)),
          ),
          const SizedBox(height: 12),
          FilledButton(onPressed: ctrl.load, child: const Text('Retry')),
        ]),
      );
    }
    if (items.isEmpty) {
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: const [
          Icon(Icons.inbox_rounded, size: 54, color: AppColors.text3),
          SizedBox(height: 10),
          Text('No orders found', style: TextStyle(color: AppColors.text2, fontWeight: FontWeight.w600)),
        ]).animate().fadeIn().scale(begin: const Offset(.9, .9)),
      );
    }
    return RefreshIndicator(
      color: AppColors.accent,
      backgroundColor: AppColors.card,
      onRefresh: ctrl.load,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 130),
        itemCount: items.length,
        itemBuilder: (_, i) {
          final o = items[i];
          return OrderCard(
            key: ValueKey(o.id),
            order: o,
            index: i,
            selected: ctrl.selected.contains(o.id),
            selecting: ctrl.selecting,
            onTap: () => _open(o),
            onLongPress: () => ctrl.toggle(o.id),
          );
        },
      ),
    );
  }
}

class OrderCard extends StatelessWidget {
  final Order order;
  final int index;
  final bool selected;
  final bool selecting;
  final VoidCallback onTap;
  final VoidCallback onLongPress;
  const OrderCard({
    super.key,
    required this.order,
    required this.index,
    required this.selected,
    required this.selecting,
    required this.onTap,
    required this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final o = order;
    final c = AppColors.status(o.status);
    final money = NumberFormat('#,##0.00').format(o.amount);
    return GestureDetector(
      onTap: onTap,
      onLongPress: onLongPress,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: selected ? AppColors.accent.withAlpha(18) : AppColors.card,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: selected ? AppColors.accent : AppColors.border, width: selected ? 1.6 : 1),
          boxShadow: selected ? [BoxShadow(color: AppColors.accent.withAlpha(40), blurRadius: 16)] : const [],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(17),
          child: IntrinsicHeight(
            child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Container(width: 4, color: c),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 12, 14, 12),
                  child: Row(children: [
                    AnimatedSize(
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeOut,
                      child: selecting
                          ? Padding(
                              padding: const EdgeInsets.only(right: 12),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                width: 24,
                                height: 24,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: selected ? AppColors.accent : Colors.transparent,
                                  border: Border.all(color: selected ? AppColors.accent : AppColors.text3, width: 1.6),
                                ),
                                child: selected
                                    ? const Icon(Icons.check_rounded, size: 16, color: Colors.black)
                                    : null,
                              ),
                            )
                          : const SizedBox.shrink(),
                    ),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Row(children: [
                          Text('#${o.id}',
                              style: const TextStyle(color: AppColors.accent, fontWeight: FontWeight.w800, fontSize: 12.5)),
                          const Spacer(),
                          Text(o.date, style: const TextStyle(color: AppColors.text3, fontSize: 11)),
                        ]),
                        const SizedBox(height: 4),
                        Text(o.recipient,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15.5)),
                        const SizedBox(height: 2),
                        Row(children: [
                          const Icon(Icons.local_shipping_outlined, size: 13, color: AppColors.text3),
                          const SizedBox(width: 5),
                          Expanded(
                            child: Text('${o.fromCity} -> ${o.toCity}  -  ${o.weight}kg',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(color: AppColors.text2, fontSize: 12)),
                          ),
                        ]),
                        if (o.trackingNo.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 3),
                            child: Row(children: [
                              const Icon(Icons.local_post_office_outlined, size: 13, color: AppColors.accent),
                              const SizedBox(width: 5),
                              Text(o.trackingNo, style: const TextStyle(color: AppColors.accent, fontSize: 12, fontWeight: FontWeight.w700)),
                            ]),
                          ),
                        const SizedBox(height: 8),
                        Row(children: [
                          StatusBadge(o.status),
                          const Spacer(),
                          Text('LKR $money', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
                        ]),
                      ]),
                    ),
                  ]),
                ),
              ),
            ]),
          ),
        ),
      ),
    )
        .animate()
        .fadeIn(duration: 320.ms, delay: (28 * math.min(index, 10)).ms)
        .slideY(begin: .12, end: 0, duration: 320.ms, curve: Curves.easeOut);
  }
}

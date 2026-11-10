import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../config.dart';
import '../models/order.dart';
import '../services/orders_controller.dart';
import '../services/waybill_pdf.dart';
import '../theme.dart';
import 'common.dart';
import 'status_flow.dart';
import 'waybill_view.dart';

/// Bottom sheet: waybill preview + status change + print.
class OrderSheet extends StatelessWidget {
  final OrdersController ctrl;
  final Order order;
  const OrderSheet({super.key, required this.ctrl, required this.order});

  static Future<void> show(BuildContext context, OrdersController ctrl, Order order) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => OrderSheet(ctrl: ctrl, order: order),
    );
  }

  @override
  Widget build(BuildContext context) {
    final h = MediaQuery.of(context).size.height;
    return ListenableBuilder(
      listenable: ctrl,
      builder: (context, _) {
        final o = ctrl.all.firstWhere((x) => x.id == order.id, orElse: () => order);
        return Container(
          decoration: const BoxDecoration(
            color: AppColors.bg2,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            border: Border(top: BorderSide(color: AppColors.border)),
          ),
          padding: EdgeInsets.fromLTRB(20, 10, 20, 16 + MediaQuery.of(context).padding.bottom),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(
              width: 42,
              height: 4,
              decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(4)),
            ),
            const SizedBox(height: 14),
            Row(children: [
              Expanded(
                child: Text('#${o.id}',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.accent)),
              ),
              StatusBadge(o.status),
            ]),
            const SizedBox(height: 14),
            SizedBox(
              height: h * 0.46,
              child: Center(
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(6),
                    boxShadow: [BoxShadow(color: AppColors.accent.withAlpha(40), blurRadius: 30, spreadRadius: 1)],
                  ),
                  child: WaybillView(order: o),
                )
                    .animate()
                    .fadeIn(duration: 350.ms)
                    .scale(begin: const Offset(.92, .92), end: const Offset(1, 1), curve: Curves.easeOutBack, duration: 450.ms),
              ),
            ),
            const SizedBox(height: 14),
            SizedBox(
              height: 36,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  for (final s in AppConfig.statuses)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: Pill(
                        label: s,
                        active: o.status == s,
                        color: AppColors.status(s),
                        onTap: () async {
                          if (o.status == s) return;
                          await changeStatus(context, ctrl, [o], s);
                        },
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Row(children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.text,
                    side: const BorderSide(color: AppColors.border),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  child: const Text('Close'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: FilledButton.icon(
                  onPressed: () async {
                    try {
                      await WaybillPdf.printOrders([o]);
                    } catch (e) {
                      if (context.mounted) toast(context, 'Print failed: $e', error: true);
                    }
                  },
                  icon: const Icon(Icons.print_rounded),
                  label: const Text('Print Waybill', style: TextStyle(fontWeight: FontWeight.w800)),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.accent,
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                ),
              ),
            ]),
          ]),
        );
      },
    );
  }
}

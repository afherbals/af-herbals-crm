import 'package:flutter/material.dart';
import '../models/order.dart';
import '../services/orders_controller.dart';
import '../theme.dart';
import 'common.dart';

class TrackingResult {
  final Map<String, String> numbers;
  final bool sendSms;
  const TrackingResult(this.numbers, this.sendSms);
}

Future<TrackingResult?> askTracking(BuildContext context, List<Order> orders) {
  final ctrls = {for (final o in orders) o.id: TextEditingController(text: o.trackingNo)};
  var sms = true;
  return showModalBottomSheet<TrackingResult>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => StatefulBuilder(builder: (ctx, setS) {
      final mq = MediaQuery.of(ctx);
      return Container(
        constraints: BoxConstraints(maxHeight: mq.size.height * 0.85),
        padding: EdgeInsets.fromLTRB(20, 16, 20, 16 + mq.viewInsets.bottom),
        decoration: const BoxDecoration(
          color: AppColors.bg2,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Sri Lanka Post tracking number', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          const Text('Enter the post office number, then the order goes to In Transit. Blank = SMS without a number.',
              style: TextStyle(color: AppColors.text2, fontSize: 12)),
          const SizedBox(height: 14),
          Flexible(
            child: ListView(shrinkWrap: true, children: [
              for (final o in orders)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: TextField(
                    controller: ctrls[o.id],
                    textCapitalization: TextCapitalization.characters,
                    decoration: fieldDeco('#${o.id}  ${o.recipient}', icon: Icons.local_post_office_outlined, hint: 'RR123456789LK'),
                  ),
                ),
            ]),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            activeColor: AppColors.accent,
            value: sms,
            onChanged: (v) => setS(() => sms = v),
            title: const Text('Send In Transit SMS to customer', style: TextStyle(fontSize: 14)),
          ),
          const SizedBox(height: 6),
          Row(children: [
            Expanded(child: OutlinedButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel'))),
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: FilledButton(
                onPressed: () => Navigator.pop(
                  ctx,
                  TrackingResult({for (final e in ctrls.entries) e.key: e.value.text.trim().toUpperCase()}, sms),
                ),
                style: FilledButton.styleFrom(backgroundColor: AppColors.accent, foregroundColor: Colors.black),
                child: const Text('Mark In Transit', style: TextStyle(fontWeight: FontWeight.w800)),
              ),
            ),
          ]),
        ]),
      );
    }),
  );
}

/// One entry point for every status change. In Transit asks for the post tracking number and sends the SMS.
/// Returns true when the change was applied.
Future<bool> changeStatus(BuildContext context, OrdersController ctrl, List<Order> orders, String status) async {
  try {
    if (status == 'In Transit') {
      final r = await askTracking(context, orders);
      if (r == null) return false;
      final sms = await ctrl.markInTransit(orders, r.numbers, r.sendSms);
      if (!context.mounted) return true;
      if (sms == null) {
        toast(context, '${orders.length} order(s) -> In Transit');
      } else if (sms.noCredentials) {
        toast(context, 'In Transit saved. SMS not sent: Notify.lk is not set up in the web CRM Settings');
      } else if (sms.failed > 0) {
        toast(context, 'SMS ${sms.sent} sent, ${sms.failed} failed: ${sms.error}', error: true);
      } else {
        toast(context, 'In Transit + ${sms.sent} SMS sent');
      }
    } else {
      await ctrl.updateStatus(orders.map((o) => o.id), status);
      if (context.mounted) toast(context, '${orders.length} order(s) -> $status');
    }
    return true;
  } catch (e) {
    final m = e.toString();
    if (context.mounted) {
      toast(context, m.contains('tracking_no') ? 'Add the column first: alter table orders add column tracking_no text;' : 'Update failed: $m', error: true);
    }
    return false;
  }
}

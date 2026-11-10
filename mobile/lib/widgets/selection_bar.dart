import 'package:flutter/material.dart';
import '../config.dart';
import '../services/orders_controller.dart';
import '../services/waybill_pdf.dart';
import '../theme.dart';
import 'common.dart';
import 'status_flow.dart';

Future<void> showStatusPicker(BuildContext context, OrdersController ctrl) {
  return showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (sheetCtx) => Container(
      padding: EdgeInsets.fromLTRB(20, 16, 20, 20 + MediaQuery.of(sheetCtx).padding.bottom),
      decoration: const BoxDecoration(
        color: AppColors.bg2,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Change status for ${ctrl.selected.length} orders',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
        const SizedBox(height: 14),
        Wrap(spacing: 10, runSpacing: 10, children: [
          for (final s in AppConfig.statuses)
            Pill(
              label: s,
              active: false,
              color: AppColors.status(s),
              onTap: () async {
                final list = ctrl.selectedOrders;
                Navigator.pop(sheetCtx);
                final ok = await changeStatus(context, ctrl, list, s);
                if (ok) ctrl.clearSelection();
              },
            ),
        ]),
      ]),
    ),
  );
}

class SelectionBar extends StatelessWidget {
  final OrdersController ctrl;
  const SelectionBar({super.key, required this.ctrl});

  @override
  Widget build(BuildContext context) {
    final n = ctrl.selected.length;
    final shown = ctrl.filtered.length;
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      padding: const EdgeInsets.fromLTRB(6, 8, 10, 8),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.accent.withAlpha(110)),
        boxShadow: [BoxShadow(color: AppColors.accent.withAlpha(36), blurRadius: 24)],
      ),
      child: Row(children: [
        IconButton(
          onPressed: ctrl.clearSelection,
          icon: const Icon(Icons.close_rounded, color: AppColors.text2),
        ),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              transitionBuilder: (c, a) => FadeTransition(opacity: a, child: ScaleTransition(scale: a, child: c)),
              child: Text('$n selected',
                  key: ValueKey(n), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
            ),
            Text('of $shown shown', style: const TextStyle(color: AppColors.text3, fontSize: 11)),
          ]),
        ),
        IconButton(
          tooltip: 'Select all shown',
          onPressed: ctrl.selectAllShown,
          icon: const Icon(Icons.select_all_rounded, color: AppColors.accent),
        ),
        IconButton(
          tooltip: 'Change status',
          onPressed: () => showStatusPicker(context, ctrl),
          icon: const Icon(Icons.swap_horiz_rounded, color: AppColors.blue),
        ),
        const SizedBox(width: 4),
        FilledButton.icon(
          onPressed: () async {
            final list = ctrl.selectedOrders;
            if (list.isEmpty) return;
            try {
              await WaybillPdf.printOrders(list);
            } catch (e) {
              if (context.mounted) toast(context, 'Print failed: $e', error: true);
            }
          },
          icon: const Icon(Icons.print_rounded, size: 18),
          label: const Text('Print', style: TextStyle(fontWeight: FontWeight.w800)),
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.accent,
            foregroundColor: Colors.black,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
        ),
      ]),
    );
  }
}

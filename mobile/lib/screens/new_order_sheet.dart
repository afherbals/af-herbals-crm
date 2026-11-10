import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../config.dart';
import '../models/order.dart';
import '../services/orders_controller.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/place_picker.dart';

class NewOrderSheet extends StatefulWidget {
  final OrdersController ctrl;
  const NewOrderSheet({super.key, required this.ctrl});

  /// Returns the created order (or null if cancelled).
  static Future<Order?> show(BuildContext context, OrdersController ctrl) {
    return showModalBottomSheet<Order>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => NewOrderSheet(ctrl: ctrl),
    );
  }

  @override
  State<NewOrderSheet> createState() => _NewOrderSheetState();
}

class _NewOrderSheetState extends State<NewOrderSheet> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _phone2 = TextEditingController();
  final _trk = TextEditingController();
  final _addr = TextEditingController();
  final _weight = TextEditingController(text: '1.0');
  final _amount = TextEditingController(text: '0');
  final _desc = TextEditingController();
  final _notes = TextEditingController();
  String _place = '';
  bool _placeErr = false;
  String _service = AppConfig.services.first;
  String _payment = AppConfig.payments.first;
  bool _saving = false;

  @override
  void dispose() {
    for (final c in [_name, _phone, _phone2, _trk, _addr, _weight, _amount, _desc, _notes]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    final okForm = _form.currentState!.validate();
    if (_place.trim().isEmpty) setState(() => _placeErr = true);
    if (!okForm || _place.trim().isEmpty) return;
    setState(() => _saving = true);
    final order = Order(
      id: Order.newId(),
      recipient: _name.text.trim(),
      rphone: _phone.text.trim(),
      rphone2: _phone2.text.trim(),
      trackingNo: _trk.text.trim().toUpperCase(),
      raddr: _addr.text.trim(),
      fromCity: AppConfig.senderAddress,
      toCity: _place.trim(),
      weight: _weight.text.trim().isEmpty ? '1.0' : _weight.text.trim(),
      service: _service,
      description: _desc.text.trim().isEmpty ? 'Herbal Products' : _desc.text.trim(),
      notes: _notes.text.trim(),
      payment: _payment,
      status: 'Pending',
      date: Order.todayIso(),
      amount: double.tryParse(_amount.text.trim()) ?? 0,
    );
    try {
      await widget.ctrl.create(order);
      if (mounted) Navigator.pop(context, order);
    } catch (e) {
      if (mounted) {
        setState(() => _saving = false);
        toast(context, 'Could not save: $e', error: true);
      }
    }
  }

  Widget _chips(List<String> items, String current, ValueChanged<String> onPick) => Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final s in items) Pill(label: s, active: current == s, onTap: () => onPick(s)),
        ],
      );

  Widget _label(String t) => Padding(
        padding: const EdgeInsets.only(top: 16, bottom: 8),
        child: Text(t, style: const TextStyle(color: AppColors.text2, fontSize: 12, fontWeight: FontWeight.w700)),
      );

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    return Container(
      constraints: BoxConstraints(maxHeight: mq.size.height * 0.92),
      decoration: const BoxDecoration(
        color: AppColors.bg2,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      padding: EdgeInsets.only(bottom: mq.viewInsets.bottom),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        const SizedBox(height: 10),
        Container(
          width: 42,
          height: 4,
          decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(4)),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 6),
          child: Row(children: [
            const Icon(Icons.add_box_rounded, color: AppColors.accent),
            const SizedBox(width: 10),
            const Text('New Order', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
            const Spacer(),
            IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close_rounded)),
          ]),
        ),
        Flexible(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
            child: Form(
              key: _form,
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const SizedBox(height: 8),
                TextFormField(
                  controller: _name,
                  textCapitalization: TextCapitalization.words,
                  decoration: fieldDeco('Recipient name', icon: Icons.person_outline_rounded),
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _phone,
                  keyboardType: TextInputType.phone,
                  decoration: fieldDeco('Phone', icon: Icons.phone_outlined),
                  validator: (v) => (v == null || v.trim().length < 9) ? 'Enter a valid number' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _phone2,
                  keyboardType: TextInputType.phone,
                  decoration: fieldDeco('Mobile 2 (optional)', icon: Icons.phone_android_outlined),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _addr,
                  maxLines: 2,
                  decoration: fieldDeco('Address', icon: Icons.location_on_outlined),
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
                ),
                const SizedBox(height: 12),
                PlaceField(
                  value: _place,
                  errorText: _placeErr && _place.isEmpty ? 'Select the recipient city / town' : null,
                  onChanged: (v) => setState(() {
                    _place = v;
                    _placeErr = false;
                  }),
                ),
                _label('SERVICE'),
                _chips(AppConfig.services, _service, (v) => setState(() => _service = v)),
                _label('PAYMENT'),
                _chips(AppConfig.payments, _payment, (v) => setState(() => _payment = v)),
                const SizedBox(height: 16),
                Row(children: [
                  Expanded(
                    child: TextFormField(
                      controller: _weight,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: fieldDeco('Weight (kg)', icon: Icons.scale_outlined),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _amount,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: fieldDeco('Amount (LKR)', icon: Icons.payments_outlined),
                    ),
                  ),
                ]),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _desc,
                  decoration: fieldDeco('Parcel description', icon: Icons.inventory_2_outlined, hint: 'Herbal Products'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _notes,
                  decoration: fieldDeco('Notes', icon: Icons.notes_rounded),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _trk,
                  textCapitalization: TextCapitalization.characters,
                  decoration: fieldDeco('Post tracking no. (add after posting)', icon: Icons.local_post_office_outlined),
                ),
              ]).animate().fadeIn(duration: 300.ms),
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(20, 8, 20, 16 + (mq.viewInsets.bottom > 0 ? 0 : mq.padding.bottom)),
          child: SizedBox(
            width: double.infinity,
            height: 54,
            child: FilledButton(
              onPressed: _saving ? null : _save,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.accent,
                foregroundColor: Colors.black,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: _saving
                    ? const SizedBox(
                        key: ValueKey('s'),
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.black),
                      )
                    : const Text('Save & Show Waybill',
                        key: ValueKey('t'), style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
              ),
            ),
          ),
        ),
      ]),
    );
  }
}

import 'package:barcode_widget/barcode_widget.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../models/order.dart';

/// On-screen preview of the 100mm x 150mm waybill (same layout as the web CRM).
class WaybillView extends StatelessWidget {
  final Order order;
  const WaybillView({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 100 / 150,
      child: FittedBox(
        fit: BoxFit.contain,
        child: SizedBox(width: 375, height: 562.5, child: _Sheet(order: order)),
      ),
    );
  }
}

class _Sheet extends StatelessWidget {
  final Order order;
  const _Sheet({required this.order});

  static const ink = Color(0xFF111111);
  static const grey = Color(0xFF666666);

  Widget _line(String k, String v, {int maxLines = 1}) => Padding(
        padding: const EdgeInsets.only(bottom: 2),
        child: Text.rich(
          TextSpan(children: [
            TextSpan(text: '$k: ', style: const TextStyle(fontWeight: FontWeight.w800)),
            TextSpan(text: v),
          ]),
          maxLines: maxLines,
          overflow: TextOverflow.ellipsis,
        ),
      );

  Widget _block(String title, List<Widget> lines) => Padding(
        padding: const EdgeInsets.fromLTRB(14, 8, 14, 6),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13)),
          const SizedBox(height: 5),
          ...lines,
        ]),
      );

  @override
  Widget build(BuildContext context) {
    final o = order;
    final amt = o.amount.toStringAsFixed(2).replaceAllMapped(
        RegExp(r'(\d)(?=(\d{3})+\.)'), (m) => '${m[1]},');
    return Container(
      color: Colors.white,
      child: DefaultTextStyle(
        style: GoogleFonts.inter(color: ink, fontSize: 12.5, height: 1.3),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
            child: Row(children: [
              Container(
                width: 46,
                height: 46,
                decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFF0F6B4F)),
                child: const Icon(Icons.eco_rounded, color: Colors.white, size: 28),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('AF HERBALS (PVT) LTD',
                      style: TextStyle(fontWeight: FontWeight.w900, fontSize: 14)),
                  Text("Nature's finest, delivered with care.",
                      style: TextStyle(fontSize: 8.5, color: grey)),
                ]),
              ),
              Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                const Text('WAYBILL ID', style: TextStyle(fontSize: 8, color: grey)),
                Text(o.id, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 19)),
                Text('Date: ${o.date}', style: const TextStyle(fontSize: 9, color: grey)),
              ]),
            ]),
          ),
          Container(height: 3, color: ink),
          _block('RECIPIENT DETAILS', [
            _line('Name', o.recipient),
            _line('Address', o.raddr.isEmpty ? '-' : o.raddr, maxLines: 2),
            _line('Contact No', o.phonesText),
            _line('City', o.toCity.isEmpty ? '-' : o.toCity, maxLines: 2),
          ]),
          Container(height: 1, margin: const EdgeInsets.symmetric(horizontal: 14), color: const Color(0xFFCCCCCC)),
          _block('PICKUP DETAILS', [
            _line('Name', 'AF HERBALS (PVT) LTD'),
            _line('Address', 'Trincomalee'),
            _line('Contact No', '0774663542'),
            _line('Weight', '${o.weight} kg'),
            _line('Order ID', o.id),
            _line('Service', '${o.service}  |  Route: ${o.fromCity} -> ${o.toCity}'),
            _line('Parcel Desc', o.description, maxLines: 2),
          ]),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 9),
            decoration: const BoxDecoration(
              border: Border.symmetric(horizontal: BorderSide(color: ink, width: 1.5)),
            ),
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              Text('${o.payLabel} : ', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
              Text('$amt LKR', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 17)),
            ]),
          ),
          const Spacer(),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
            child: Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
              QrImageView(data: o.id, size: 104, padding: EdgeInsets.zero, backgroundColor: Colors.white),
              const SizedBox(width: 16),
              Expanded(
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  BarcodeWidget(
                    barcode: Barcode.code128(),
                    data: o.barcodeNum,
                    height: 54,
                    drawText: false,
                    color: ink,
                  ),
                  const SizedBox(height: 3),
                  Text(o.barcodeNum,
                      style: const TextStyle(fontFamily: 'monospace', fontSize: 9, letterSpacing: 1.2, color: Color(0xFF333333))),
                ]),
              ),
            ]),
          ),
        ]),
      ),
    );
  }
}

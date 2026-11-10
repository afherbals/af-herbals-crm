import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../models/order.dart';

/// Builds one 100mm x 150mm page per order and opens the system print dialog.
class WaybillPdf {
  static const _mm = PdfPageFormat.mm;
  static final _format = PdfPageFormat(100 * _mm, 150 * _mm, marginAll: 0);

  static Future<void> printOrders(List<Order> orders) async {
    final regular = await PdfGoogleFonts.openSansRegular();
    final bold = await PdfGoogleFonts.openSansBold();
    final doc = pw.Document(theme: pw.ThemeData.withFont(base: regular, bold: bold));
    for (final o in orders) {
      doc.addPage(pw.Page(
        pageFormat: _format,
        margin: pw.EdgeInsets.zero,
        build: (_) => _sheet(o),
      ));
    }
    final bytes = await doc.save();
    await Printing.layoutPdf(
      name: orders.length == 1 ? 'Waybill-${orders.first.id}' : 'Waybills-${orders.length}',
      format: _format,
      onLayout: (_) async => bytes,
    );
  }

  static pw.Widget _line(String k, String v) => pw.Padding(
        padding: const pw.EdgeInsets.only(bottom: 1.6),
        child: pw.RichText(
          text: pw.TextSpan(
            style: const pw.TextStyle(fontSize: 8.5),
            children: [
              pw.TextSpan(text: '$k: ', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
              pw.TextSpan(text: v),
            ],
          ),
        ),
      );

  static pw.Widget _block(String title, List<pw.Widget> lines) => pw.Padding(
        padding: const pw.EdgeInsets.fromLTRB(10, 6, 10, 4),
        child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
          pw.Text(title, style: pw.TextStyle(fontSize: 9.5, fontWeight: pw.FontWeight.bold)),
          pw.SizedBox(height: 3),
          ...lines,
        ]),
      );

  static pw.Widget _sheet(Order o) {
    final amt = o.amount.toStringAsFixed(2);
    return pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
      pw.Padding(
        padding: const pw.EdgeInsets.fromLTRB(10, 9, 10, 7),
        child: pw.Row(crossAxisAlignment: pw.CrossAxisAlignment.center, children: [
          pw.Container(
            width: 30,
            height: 30,
            decoration: const pw.BoxDecoration(shape: pw.BoxShape.circle, color: PdfColors.green800),
            child: pw.Center(
              child: pw.Text('AF',
                  style: pw.TextStyle(color: PdfColors.white, fontWeight: pw.FontWeight.bold, fontSize: 11)),
            ),
          ),
          pw.SizedBox(width: 7),
          pw.Expanded(
            child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
              pw.Text('AF HERBALS (PVT) LTD',
                  style: pw.TextStyle(fontSize: 10.5, fontWeight: pw.FontWeight.bold)),
              pw.Text("Nature's finest, delivered with care.",
                  style: const pw.TextStyle(fontSize: 6, color: PdfColors.grey700)),
            ]),
          ),
          pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.end, children: [
            pw.Text('WAYBILL ID', style: const pw.TextStyle(fontSize: 6, color: PdfColors.grey700)),
            pw.Text(o.id, style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold)),
            pw.Text('Date: ${o.date}', style: const pw.TextStyle(fontSize: 6.5, color: PdfColors.grey700)),
          ]),
        ]),
      ),
      pw.Container(height: 2, color: PdfColors.grey900),
      _block('RECIPIENT DETAILS', [
        _line('Name', o.recipient),
        _line('Address', o.raddr.isEmpty ? '-' : o.raddr),
        _line('Contact No', o.phonesText),
        _line('City', o.toCity.isEmpty ? '-' : o.toCity),
      ]),
      pw.Container(height: 0.6, margin: const pw.EdgeInsets.symmetric(horizontal: 10), color: PdfColors.grey400),
      _block('PICKUP DETAILS', [
        _line('Name', 'AF HERBALS (PVT) LTD'),
        _line('Address', 'Trincomalee'),
        _line('Contact No', '0774663542'),
        _line('Weight', '${o.weight} kg'),
        _line('Order ID', o.id),
        _line('Service', '${o.service}  |  Route: ${o.fromCity} -> ${o.toCity}'),
        _line('Parcel Desc', o.description),
      ]),
      pw.Container(
        width: double.infinity,
        padding: const pw.EdgeInsets.symmetric(vertical: 7),
        decoration: const pw.BoxDecoration(
          border: pw.Border.symmetric(horizontal: pw.BorderSide(color: PdfColors.grey900, width: 1.2)),
        ),
        child: pw.Row(mainAxisAlignment: pw.MainAxisAlignment.center, children: [
          pw.Text('${o.payLabel} : ', style: pw.TextStyle(fontSize: 8.5, fontWeight: pw.FontWeight.bold)),
          pw.Text('$amt LKR', style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold)),
        ]),
      ),
      pw.Spacer(),
      pw.Padding(
        padding: const pw.EdgeInsets.fromLTRB(10, 0, 10, 9),
        child: pw.Row(crossAxisAlignment: pw.CrossAxisAlignment.center, children: [
          pw.BarcodeWidget(
            barcode: pw.Barcode.qrCode(),
            data: o.id,
            width: 28 * _mm,
            height: 28 * _mm,
          ),
          pw.SizedBox(width: 12),
          pw.Expanded(
            child: pw.Column(mainAxisSize: pw.MainAxisSize.min, children: [
              pw.BarcodeWidget(
                barcode: pw.Barcode.code128(),
                data: o.barcodeNum,
                height: 38,
                drawText: false,
              ),
              pw.SizedBox(height: 2),
              pw.Text(o.barcodeNum, style: const pw.TextStyle(fontSize: 6.5, letterSpacing: 1)),
            ]),
          ),
        ]),
      ),
    ]);
  }
}

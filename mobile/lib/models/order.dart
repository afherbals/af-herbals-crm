import 'package:intl/intl.dart';
import '../config.dart';

class Order {
  final String id;
  final String recipient;
  final String rphone;
  final String rphone2;
  final String raddr;
  final String fromCity;
  final String toCity;
  final String weight;
  final String service;
  final String description;
  final String notes;
  final String trackingNo;
  final String payment;
  final String status;
  final String date; // yyyy-MM-dd (same format the web CRM saves)
  final double amount;

  const Order({
    required this.id,
    required this.recipient,
    required this.rphone,
    this.rphone2 = '',
    required this.raddr,
    required this.fromCity,
    required this.toCity,
    required this.weight,
    required this.service,
    required this.description,
    required this.notes,
    this.trackingNo = '',
    required this.payment,
    required this.status,
    required this.date,
    required this.amount,
  });

  factory Order.fromMap(Map<String, dynamic> m) {
    String s(dynamic v, [String d = '']) =>
        (v == null || v.toString().isEmpty) ? d : v.toString();
    return Order(
      id: s(m['id']),
      recipient: s(m['recipient'], '-'),
      rphone: s(m['rphone']),
      rphone2: s(m['rphone2']),
      raddr: s(m['raddr']),
      fromCity: s(m['from_city'], 'Trincomalee'),
      toCity: s(m['to_city']),
      weight: s(m['weight'], '1.0'),
      service: s(m['service'], 'Standard'),
      description: s(m['description'], 'Herbal Products'),
      notes: s(m['notes']),
      trackingNo: s(m['tracking_no']),
      payment: s(m['payment'], 'Unpaid'),
      status: s(m['status'], 'Pending'),
      date: s(m['date']),
      amount: double.tryParse(s(m['amount'], '0')) ?? 0,
    );
  }

  Map<String, dynamic> toInsert() => {
        'id': id,
        'sender': AppConfig.senderName,
        'sphone': AppConfig.senderPhone,
        'saddr': AppConfig.senderAddress,
        'recipient': recipient,
        'rphone': rphone,
        if (rphone2.isNotEmpty) 'rphone2': rphone2,
        'raddr': raddr,
        'from_city': fromCity,
        'to_city': toCity,
        'weight': weight,
        'service': service,
        'description': description,
        'notes': notes.isEmpty ? 'None' : notes,
        if (trackingNo.isNotEmpty) 'tracking_no': trackingNo,
        'amount': amount,
        'payment': payment,
        'status': status,
        'date': date,
      };

  /// Same barcode number the web CRM prints on the waybill.
  String get barcodeNum {
    int h = 0;
    for (final c in id.codeUnits) {
      h = (31 * h + c) & 0xFFFFFFFF;
    }
    final digits = h.toString().padLeft(8, '0').substring(0, 8);
    return '271${digits}4';
  }

  List<String> get phones => [rphone, rphone2].where((p) => p.trim().isNotEmpty).toList();

  String get phonesText => phones.isEmpty ? '-' : phones.join(' / ');

  String get payLabel =>
      payment == 'Cash on Delivery' ? 'COD' : (payment == 'Paid' ? 'PAID' : 'AMOUNT');

  // The web CRM stores the UTC date, so we use the same here.
  static String todayIso() => DateFormat('yyyy-MM-dd').format(DateTime.now().toUtc());

  static String newId() {
    final t = DateTime.now().millisecondsSinceEpoch.toString();
    return 'AFH-${t.substring(t.length - 6)}';
  }
}

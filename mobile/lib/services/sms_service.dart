import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart' show NumberFormat;
import 'package:supabase_flutter/supabase_flutter.dart';
import '../config.dart';
import '../models/order.dart';

class SmsResult {
  final int sent;
  final int failed;
  final String error;
  final bool noCredentials;
  const SmsResult({this.sent = 0, this.failed = 0, this.error = '', this.noCredentials = false});
}

/// Sends the "In Transit" SMS through Notify.lk, using the same credentials the web CRM saves in app_settings.
class SmsService {
  static Map<String, String>? _creds;

  static Future<Map<String, String>> _loadCreds() async {
    if (_creds != null && _creds!['uid']!.isNotEmpty) return _creds!;
    final rows = await Supabase.instance.client
        .from('app_settings')
        .select()
        .inFilter('key', ['notify_uid', 'notify_key', 'notify_sid']);
    final m = <String, String>{};
    for (final r in (rows as List)) {
      m['${r['key']}'] = '${r['value'] ?? ''}';
    }
    _creds = {'uid': m['notify_uid'] ?? '', 'key': m['notify_key'] ?? '', 'sid': m['notify_sid'] ?? ''};
    return _creds!;
  }

  static String inTransitMessage(Order o) {
    final amt = NumberFormat('#,##0.##').format(o.amount);
    final cod = o.payment == 'Cash on Delivery' ? 'COD' : 'Amt';
    final trk = o.trackingNo.isNotEmpty ? ' Post Tracking No: ${o.trackingNo}.' : '';
    final base = AppConfig.trackingBaseUrl.trim().replaceAll(RegExp(r'/+$'), '');
    final link = base.isNotEmpty ? ' Track: $base/track.html?id=${o.id}' : '';
    return 'Order #${o.id} from AF HERBALS is now In Transit. $cod: Rs.$amt. Route: ${o.fromCity} to ${o.toCity}.$trk$link Info: 0774663542';
  }

  static String _normalize(String phone) {
    var p = phone.replaceAll(RegExp(r'\D'), '');
    if (p.startsWith('0')) p = '94${p.substring(1)}';
    if (!p.startsWith('94')) p = '94$p';
    return p;
  }

  static Future<SmsResult> sendInTransit(Order o) async {
    if (o.phones.isEmpty) return const SmsResult(failed: 1, error: 'Order has no phone number');
    Map<String, String> c;
    try {
      c = await _loadCreds();
    } catch (e) {
      return SmsResult(failed: 1, error: 'Could not read SMS settings: $e');
    }
    if (c['uid']!.isEmpty || c['key']!.isEmpty || c['sid']!.isEmpty) {
      return const SmsResult(noCredentials: true);
    }
    final msg = inTransitMessage(o);
    var sent = 0, failed = 0;
    var err = '';
    for (final ph in o.phones) {
      try {
        final res = await http.post(
          Uri.parse('https://app.notify.lk/api/v1/send'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'user_id': c['uid'],
            'api_key': c['key'],
            'sender_id': c['sid'],
            'service_id': c['sid'],
            'to': _normalize(ph),
            'message': msg,
          }),
        );
        final data = jsonDecode(res.body);
        if (res.statusCode != 200 || data['status'] != 'success') {
          throw Exception(data['message'] ?? 'SMS failed');
        }
        sent++;
      } catch (e) {
        failed++;
        err = e.toString().replaceFirst('Exception: ', '');
      }
    }
    return SmsResult(sent: sent, failed: failed, error: err);
  }
}

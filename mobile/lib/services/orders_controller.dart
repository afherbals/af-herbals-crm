import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/order.dart';
import 'sms_service.dart';

class OrdersController extends ChangeNotifier {
  final SupabaseClient _db = Supabase.instance.client;

  List<Order> all = [];
  bool loading = true;
  String? error;

  String statusFilter = 'All';
  String query = '';
  String dateMode = 'all'; // all | today | yesterday | range
  String? dateFrom;
  String? dateTo;
  String rangeLabel = 'Pick range';

  final Set<String> selected = <String>{};
  RealtimeChannel? _channel;
  bool _disposed = false;

  void init() {
    load();
    // Live sync: any change in the orders table refreshes the list.
    _channel = _db
        .channel('orders-live')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'orders',
          callback: (_) => load(silent: true),
        )
        .subscribe();
  }

  @override
  void dispose() {
    _disposed = true;
    if (_channel != null) {
      _db.removeChannel(_channel!);
    }
    super.dispose();
  }

  Future<void> load({bool silent = false}) async {
    if (!silent) {
      loading = true;
      notifyListeners();
    }
    try {
      final rows = await _db.from('orders').select().order('created_at', ascending: false);
      all = (rows as List)
          .map((e) => Order.fromMap(Map<String, dynamic>.from(e as Map)))
          .toList();
      final ids = all.map((o) => o.id).toSet();
      selected.removeWhere((id) => !ids.contains(id));
      error = null;
    } catch (e) {
      error = e.toString();
    }
    loading = false;
    if (!_disposed) notifyListeners();
  }

  // ── filters ──
  List<Order> get filtered {
    final q = query.trim().toLowerCase();
    return all.where((o) {
      if (statusFilter != 'All' && o.status != statusFilter) return false;
      if (dateFrom != null && o.date.compareTo(dateFrom!) < 0) return false;
      if (dateTo != null && o.date.compareTo(dateTo!) > 0) return false;
      if (q.isNotEmpty) {
        final hay = '${o.id} ${o.recipient} ${o.rphone} ${o.rphone2} ${o.trackingNo} ${o.toCity} ${o.raddr}'.toLowerCase();
        if (!hay.contains(q)) return false;
      }
      return true;
    }).toList();
  }

  void setQuery(String v) {
    query = v;
    notifyListeners();
  }

  void setStatusFilter(String v) {
    statusFilter = v;
    notifyListeners();
  }

  void setDate(String mode, {String? from, String? to, String? label}) {
    dateMode = mode;
    final f = DateFormat('yyyy-MM-dd');
    final now = DateTime.now().toUtc();
    if (mode == 'today') {
      dateFrom = dateTo = f.format(now);
    } else if (mode == 'yesterday') {
      dateFrom = dateTo = f.format(now.subtract(const Duration(days: 1)));
    } else if (mode == 'range') {
      dateFrom = from;
      dateTo = to;
      rangeLabel = label ?? 'Pick range';
    } else {
      dateFrom = dateTo = null;
    }
    notifyListeners();
  }

  // ── selection ──
  bool get selecting => selected.isNotEmpty;

  void toggle(String id) {
    selected.contains(id) ? selected.remove(id) : selected.add(id);
    notifyListeners();
  }

  void selectAllShown() {
    for (final o in filtered) {
      selected.add(o.id);
    }
    notifyListeners();
  }

  void clearSelection() {
    selected.clear();
    notifyListeners();
  }

  List<Order> get selectedOrders => all.where((o) => selected.contains(o.id)).toList();

  // ── writes ──
  Future<void> updateStatus(Iterable<String> ids, String status) async {
    await _db.from('orders').update({'status': status}).inFilter('id', ids.toList());
    await load(silent: true);
  }

  /// Sets In Transit (+ post tracking numbers) and optionally sends the SMS. Returns the SMS result, or null if no SMS was requested.
  Future<SmsResult?> markInTransit(List<Order> orders, Map<String, String> tracking, bool sendSms) async {
    for (final o in orders) {
      final t = tracking[o.id] ?? '';
      final body = <String, dynamic>{'status': 'In Transit'};
      if (t.isNotEmpty || o.trackingNo.isNotEmpty) body['tracking_no'] = t;
      await _db.from('orders').update(body).eq('id', o.id);
    }
    await load(silent: true);
    if (!sendSms) return null;
    var sent = 0, failed = 0;
    var err = '';
    var noCred = false;
    for (final o in orders) {
      final fresh = all.firstWhere((x) => x.id == o.id, orElse: () => o);
      final r = await SmsService.sendInTransit(fresh);
      sent += r.sent;
      failed += r.failed;
      if (r.error.isNotEmpty) err = r.error;
      if (r.noCredentials) noCred = true;
    }
    return SmsResult(sent: sent, failed: failed, error: err, noCredentials: noCred && sent == 0 && failed == 0);
  }

  Future<void> create(Order o) async {
    await _db.from('orders').insert(o.toInsert());
    await load(silent: true);
  }

  // ── stats ──
  int countStatus(String s) => all.where((o) => o.status == s).length;

  double get revenueToday {
    final t = Order.todayIso();
    return all
        .where((o) => o.date == t && o.status != 'Cancelled')
        .fold(0.0, (a, o) => a + o.amount);
  }

  int get ordersToday => all.where((o) => o.date == Order.todayIso()).length;

  List<int> last7Days() {
    final f = DateFormat('yyyy-MM-dd');
    final now = DateTime.now().toUtc();
    return List.generate(7, (i) {
      final d = f.format(now.subtract(Duration(days: 6 - i)));
      return all.where((o) => o.date == d).length;
    });
  }

  List<String> last7Labels() {
    final now = DateTime.now().toUtc();
    return List.generate(7, (i) => DateFormat('E').format(now.subtract(Duration(days: 6 - i))));
  }
}

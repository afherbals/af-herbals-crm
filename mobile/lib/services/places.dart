import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;

class PlaceEntry {
  final String label;
  final String extra;
  final String folded;
  final String foldedAll;
  PlaceEntry(this.label, this.extra)
      : folded = Places.fold(label),
        foldedAll = Places.fold('$label $extra');
}

/// Offline place library (towns + villages) with spelling-tolerant search.
class Places {
  static List<PlaceEntry>? _all;
  static Future<List<PlaceEntry>>? _loading;

  static const _rules = [
    ['chch', 'ch'], ['tch', 'ch'], ['ee', 'i'], ['oo', 'u'], ['th', 't'],
    ['dh', 'd'], ['kh', 'k'], ['gh', 'g'], ['bh', 'b'], ['sh', 's'],
    ['ph', 'p'], ['zh', 'l'], ['w', 'v'], ['z', 's'], ['q', 'k'], ['c', 'k'],
  ];

  static String fold(String input) {
    final low = input.toLowerCase();
    final sb = StringBuffer();
    var i = 0;
    String last = '';
    void put(String t) {
      for (final ch in t.split('')) {
        if (ch == last && RegExp(r'[a-z]').hasMatch(ch)) continue;
        sb.write(ch);
        last = ch;
      }
    }

    while (i < low.length) {
      var hit = false;
      for (final r in _rules) {
        if (low.startsWith(r[0], i)) {
          put(r[1]);
          i += r[0].length;
          hit = true;
          break;
        }
      }
      if (hit) continue;
      var ch = low[i];
      if ('-.\',()'.contains(ch)) ch = ' ';
      put(ch);
      i++;
    }
    return sb.toString();
  }

  static Future<List<PlaceEntry>> load() {
    if (_all != null) return Future.value(_all!);
    return _loading ??= () async {
      final raw = await rootBundle.loadString('assets/places.json');
      final list = (jsonDecode(raw) as List)
          .map((e) => PlaceEntry(e[0] as String, e[1] as String))
          .toList();
      _all = list;
      return list;
    }();
  }

  static bool isKnown(String v) {
    final all = _all;
    if (all == null) return false;
    final t = v.trim().toLowerCase();
    return all.any((p) => p.label.toLowerCase() == t);
  }

  static List<PlaceEntry> search(String q, {int limit = 60}) {
    final all = _all ?? const <PlaceEntry>[];
    final raw = q.trim().toLowerCase();
    if (raw.isEmpty) return all.where((p) => p.label.contains(' District - ')).toList();
    final fq = fold(raw).replaceAll(RegExp(r'\s+'), ' ').trim();
    final toks = fq.split(' ').where((t) => t.isNotEmpty).toList();
    final scored = <MapEntry<int, PlaceEntry>>[];
    for (final p in all) {
      if (!toks.every((t) => p.foldedAll.contains(t))) continue;
      var score = 2;
      if (p.label.toLowerCase().startsWith(raw)) {
        score = -1;
      } else if (p.folded.startsWith(fq)) {
        score = 0;
      } else if (' ${p.folded}'.contains(' ${toks.first}')) {
        score = 1;
      }
      scored.add(MapEntry(score, p));
    }
    scored.sort((a, b) {
      final c = a.key.compareTo(b.key);
      if (c != 0) return c;
      final l = a.value.label.length.compareTo(b.value.label.length);
      return l != 0 ? l : a.value.label.compareTo(b.value.label);
    });
    return scored.take(limit).map((e) => e.value).toList();
  }
}

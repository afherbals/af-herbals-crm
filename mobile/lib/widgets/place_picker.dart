import 'package:flutter/material.dart';
import '../services/places.dart';
import '../theme.dart';
import 'common.dart';

/// Tap-to-open field that shows the chosen city / town / village.
class PlaceField extends StatelessWidget {
  final String value;
  final ValueChanged<String> onChanged;
  final String? errorText;
  const PlaceField({super.key, required this.value, required this.onChanged, this.errorText});

  @override
  Widget build(BuildContext context) {
    final empty = value.isEmpty;
    return GestureDetector(
      onTap: () async {
        final v = await showPlacePicker(context, initial: value);
        if (v != null) onChanged(v);
      },
      child: InputDecorator(
        decoration: fieldDeco('City / Town / Village *', icon: Icons.location_city_rounded).copyWith(
          errorText: errorText,
          suffixIcon: const Icon(Icons.search_rounded, color: AppColors.text3),
        ),
        child: Text(
          empty ? 'Tap to search...' : value,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(color: empty ? AppColors.text3 : AppColors.text, fontSize: 14.5),
        ),
      ),
    );
  }
}

Future<String?> showPlacePicker(BuildContext context, {String? initial}) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _PlaceSheet(initial: initial ?? ''),
  );
}

class _PlaceSheet extends StatefulWidget {
  final String initial;
  const _PlaceSheet({required this.initial});
  @override
  State<_PlaceSheet> createState() => _PlaceSheetState();
}

class _PlaceSheetState extends State<_PlaceSheet> {
  final _c = TextEditingController();
  List<PlaceEntry> _items = [];
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    Places.load().then((_) {
      if (!mounted) return;
      setState(() {
        _ready = true;
        _items = Places.search('');
      });
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _onChanged(String v) => setState(() => _items = Places.search(v));

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final typed = _c.text.trim();
    final showCustom = typed.isNotEmpty && _ready && !Places.isKnown(typed);
    return Container(
      height: mq.size.height * 0.88,
      padding: EdgeInsets.only(bottom: mq.viewInsets.bottom),
      decoration: const BoxDecoration(
        color: AppColors.bg2,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Column(children: [
        const SizedBox(height: 10),
        Container(width: 42, height: 4, decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(4))),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
          child: TextField(
            controller: _c,
            autofocus: true,
            onChanged: _onChanged,
            decoration: fieldDeco('Search city / town / village', icon: Icons.search_rounded, hint: 'e.g. Nilaveli, Wellampitiya, 10100'),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 22),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              !_ready ? 'Loading places...' : (typed.isEmpty ? 'Type a place - English / Sinhala / Tamil / postcode' : '${_items.length}${_items.length >= 60 ? '+' : ''} matches'),
              style: const TextStyle(color: AppColors.text3, fontSize: 11.5),
            ),
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(12, 6, 12, 20),
            itemCount: _items.length + (showCustom ? 1 : 0),
            itemBuilder: (_, i) {
              if (i == _items.length) {
                return ListTile(
                  leading: const Icon(Icons.add_circle_outline_rounded, color: AppColors.amber),
                  title: Text('Use "$typed" as custom place', style: const TextStyle(color: AppColors.amber, fontWeight: FontWeight.w700)),
                  onTap: () => Navigator.pop(context, typed),
                );
              }
              final p = _items[i];
              return ListTile(
                dense: true,
                title: Text(p.label, style: const TextStyle(fontSize: 14)),
                subtitle: p.extra.isNotEmpty && typed.isNotEmpty && !p.folded.contains(Places.fold(typed).split(' ').first)
                    ? Text(p.extra, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11, color: AppColors.text3))
                    : null,
                onTap: () => Navigator.pop(context, p.label),
              );
            },
          ),
        ),
      ]),
    );
  }
}

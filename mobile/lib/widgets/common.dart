import 'package:flutter/material.dart';
import '../theme.dart';

void toast(BuildContext context, String msg, {bool error = false}) {
  final m = ScaffoldMessenger.of(context);
  m.hideCurrentSnackBar();
  m.showSnackBar(SnackBar(
    content: Text(msg, style: const TextStyle(fontWeight: FontWeight.w600)),
    backgroundColor: error ? AppColors.red : AppColors.card,
    margin: const EdgeInsets.fromLTRB(16, 0, 16, 110),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
  ));
}

InputDecoration fieldDeco(String label, {IconData? icon, String? hint}) {
  OutlineInputBorder b(Color c, [double w = 1]) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: c, width: w),
      );
  return InputDecoration(
    labelText: label,
    hintText: hint,
    prefixIcon: icon == null ? null : Icon(icon, size: 20, color: AppColors.text3),
    filled: true,
    fillColor: AppColors.card,
    labelStyle: const TextStyle(color: AppColors.text2, fontSize: 13),
    enabledBorder: b(AppColors.border),
    focusedBorder: b(AppColors.accent, 1.6),
    errorBorder: b(AppColors.red),
    focusedErrorBorder: b(AppColors.red, 1.6),
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
  );
}

class StatusBadge extends StatelessWidget {
  final String status;
  const StatusBadge(this.status, {super.key});

  @override
  Widget build(BuildContext context) {
    final c = AppColors.status(status);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: c.withAlpha(32),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: c.withAlpha(90)),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Container(width: 6, height: 6, decoration: BoxDecoration(color: c, shape: BoxShape.circle)),
        const SizedBox(width: 6),
        Text(status, style: TextStyle(color: c, fontSize: 11, fontWeight: FontWeight.w700)),
      ]),
    );
  }
}

class AnimatedCount extends StatelessWidget {
  final num value;
  final TextStyle? style;
  final String prefix;
  final String Function(num)? format;
  const AnimatedCount(this.value, {super.key, this.style, this.prefix = '', this.format});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: value.toDouble()),
      duration: const Duration(milliseconds: 900),
      curve: Curves.easeOutCubic,
      builder: (_, v, __) => Text(
        '$prefix${format != null ? format!(v) : v.round().toString()}',
        style: style,
      ),
    );
  }
}

class Pill extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;
  final Color? color;
  final IconData? icon;
  const Pill({super.key, required this.label, required this.active, required this.onTap, this.color, this.icon});

  @override
  Widget build(BuildContext context) {
    final c = color ?? AppColors.accent;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: active ? c.withAlpha(36) : AppColors.card,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: active ? c : AppColors.border, width: active ? 1.4 : 1),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: active ? c : AppColors.text2),
            const SizedBox(width: 6),
          ],
          Text(label,
              style: TextStyle(
                color: active ? c : AppColors.text2,
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
              )),
        ]),
      ),
    );
  }
}

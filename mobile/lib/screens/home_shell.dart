import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../services/orders_controller.dart';
import '../theme.dart';
import '../widgets/order_sheet.dart';
import '../widgets/selection_bar.dart';
import 'dashboard_tab.dart';
import 'new_order_sheet.dart';
import 'orders_tab.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});
  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  late final OrdersController ctrl;
  int tab = 0;

  @override
  void initState() {
    super.initState();
    ctrl = OrdersController()..init();
  }

  @override
  void dispose() {
    ctrl.dispose();
    super.dispose();
  }

  Future<void> _newOrder() async {
    final created = await NewOrderSheet.show(context, ctrl);
    if (created != null && mounted) {
      OrderSheet.show(context, ctrl, created);
    }
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.of(context).size.width >= 900;
    if (wide) return _wide(context);
    return Scaffold(
      body: Stack(children: [
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          switchInCurve: Curves.easeOut,
          transitionBuilder: (child, anim) => FadeTransition(
            opacity: anim,
            child: SlideTransition(
              position: Tween<Offset>(begin: const Offset(0, .02), end: Offset.zero).animate(anim),
              child: child,
            ),
          ),
          child: tab == 0
              ? DashboardTab(key: const ValueKey('dash'), ctrl: ctrl, onSeeAll: () => setState(() => tab = 1))
              : OrdersTab(key: const ValueKey('orders'), ctrl: ctrl),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: SafeArea(
            top: false,
            child: ListenableBuilder(
              listenable: ctrl,
              builder: (context, _) => AnimatedSwitcher(
                duration: const Duration(milliseconds: 260),
                switchInCurve: Curves.easeOutCubic,
                transitionBuilder: (child, anim) => FadeTransition(
                  opacity: anim,
                  child: SlideTransition(
                    position: Tween<Offset>(begin: const Offset(0, .4), end: Offset.zero).animate(anim),
                    child: child,
                  ),
                ),
                child: ctrl.selecting
                    ? SelectionBar(key: const ValueKey('sel'), ctrl: ctrl)
                    : _NavBar(
                        key: const ValueKey('nav'),
                        tab: tab,
                        onTab: (i) => setState(() => tab = i),
                        onAdd: _newOrder,
                      ),
              ),
            ),
          ),
        ),
      ]),
    );
  }
}

extension _Wide on _HomeShellState {
  Widget _wide(BuildContext context) {
    return Scaffold(
      body: Row(children: [
        Container(
          width: 230,
          decoration: const BoxDecoration(
            color: AppColors.bg2,
            border: Border(right: BorderSide(color: AppColors.border)),
          ),
          padding: const EdgeInsets.fromLTRB(16, 28, 16, 20),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Row(children: [
              Icon(Icons.eco_rounded, color: AppColors.accent, size: 26),
              SizedBox(width: 10),
              Text('AF Herbals', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            ]),
            const SizedBox(height: 28),
            FilledButton.icon(
              onPressed: _newOrder,
              icon: const Icon(Icons.add_rounded),
              label: const Text('New Order', style: TextStyle(fontWeight: FontWeight.w800)),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.accent,
                foregroundColor: Colors.black,
                minimumSize: const Size.fromHeight(46),
              ),
            ),
            const SizedBox(height: 20),
            _SideItem(icon: Icons.space_dashboard_rounded, label: 'Dashboard', active: tab == 0, onTap: () => setState(() => tab = 0)),
            const SizedBox(height: 6),
            _SideItem(icon: Icons.inventory_2_rounded, label: 'Orders', active: tab == 1, onTap: () => setState(() => tab = 1)),
          ]),
        ),
        Expanded(
          child: Stack(children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1100),
                child: tab == 0
                    ? DashboardTab(key: const ValueKey('dash'), ctrl: ctrl, onSeeAll: () => setState(() => tab = 1))
                    : OrdersTab(key: const ValueKey('orders'), ctrl: ctrl),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: ListenableBuilder(
                listenable: ctrl,
                builder: (context, _) => ctrl.selecting
                    ? Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 640),
                          child: SelectionBar(key: const ValueKey('sel'), ctrl: ctrl),
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
            ),
          ]),
        ),
      ]),
    );
  }
}

class _SideItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;
  const _SideItem({required this.icon, required this.label, required this.active, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: active ? AppColors.accent.withAlpha(30) : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(children: [
          Icon(icon, size: 21, color: active ? AppColors.accent : AppColors.text3),
          const SizedBox(width: 12),
          Text(label,
              style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: active ? AppColors.accent : AppColors.text2)),
        ]),
      ),
    );
  }
}

class _NavBar extends StatelessWidget {
  final int tab;
  final ValueChanged<int> onTab;
  final VoidCallback onAdd;
  const _NavBar({super.key, required this.tab, required this.onTab, required this.onAdd});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(40, 0, 40, 16),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.bg2.withAlpha(240),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: AppColors.border),
        boxShadow: [BoxShadow(color: Colors.black.withAlpha(120), blurRadius: 24, offset: const Offset(0, 8))],
      ),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        _NavItem(icon: Icons.space_dashboard_rounded, label: 'Home', active: tab == 0, onTap: () => onTab(0)),
        GestureDetector(
          onTap: onAdd,
          child: Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(colors: [Color(0xFF00A887), AppColors.accent]),
              boxShadow: [BoxShadow(color: AppColors.accent.withAlpha(90), blurRadius: 18)],
            ),
            child: const Icon(Icons.add_rounded, color: Colors.black, size: 30),
          ),
        )
            .animate(onPlay: (c) => c.repeat(reverse: true))
            .scale(begin: const Offset(1, 1), end: const Offset(1.06, 1.06), duration: 1400.ms, curve: Curves.easeInOut),
        _NavItem(icon: Icons.inventory_2_rounded, label: 'Orders', active: tab == 1, onTap: () => onTab(1)),
      ]),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;
  const _NavItem({required this.icon, required this.label, required this.active, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: active ? AppColors.accent.withAlpha(30) : Colors.transparent,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, size: 22, color: active ? AppColors.accent : AppColors.text3),
          AnimatedSize(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOut,
            child: active
                ? Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: Text(label,
                        style: const TextStyle(color: AppColors.accent, fontWeight: FontWeight.w800, fontSize: 13)),
                  )
                : const SizedBox.shrink(),
          ),
        ]),
      ),
    );
  }
}

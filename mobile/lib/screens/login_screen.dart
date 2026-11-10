import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../theme.dart';
import '../widgets/common.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _bg =
      AnimationController(vsync: this, duration: const Duration(seconds: 14))..repeat();
  final _email = TextEditingController();
  final _pass = TextEditingController();
  bool _busy = false;
  bool _obscure = true;
  String? _error;

  @override
  void dispose() {
    _bg.dispose();
    _email.dispose();
    _pass.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    final e = _email.text.trim();
    final p = _pass.text;
    if (e.isEmpty || p.isEmpty) {
      setState(() => _error = 'Enter your email and password.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await Supabase.instance.client.auth.signInWithPassword(email: e, password: p);
    } on AuthException {
      if (mounted) setState(() => _error = 'Invalid email or password.');
    } catch (_) {
      if (mounted) setState(() => _error = 'Network problem. Please try again.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _blob(double phase, Color c, double size) => Positioned.fill(
        child: AnimatedBuilder(
          animation: _bg,
          builder: (_, __) {
            final t = _bg.value * 2 * math.pi + phase;
            return Align(
              alignment: Alignment(math.sin(t) * .9, math.cos(t * .8) * .9),
              child: Container(
                width: size,
                height: size,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(colors: [c.withAlpha(120), c.withAlpha(0)]),
                ),
              ),
            );
          },
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(children: [
        _blob(0, AppColors.accent, 380),
        _blob(2.1, AppColors.blue, 320),
        _blob(4.2, AppColors.purple, 300),
        SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Container(
                  width: 78,
                  height: 78,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(colors: [Color(0xFF0F6B4F), AppColors.accent]),
                    boxShadow: [BoxShadow(color: AppColors.accent.withAlpha(90), blurRadius: 30)],
                  ),
                  child: const Icon(Icons.eco_rounded, size: 42, color: Colors.white),
                )
                    .animate(onPlay: (c) => c.repeat(reverse: true))
                    .scale(begin: const Offset(1, 1), end: const Offset(1.07, 1.07), duration: 1800.ms, curve: Curves.easeInOut),
                const SizedBox(height: 18),
                Text('AF Herbals',
                    style: GoogleFonts.inter(fontSize: 28, fontWeight: FontWeight.w900, letterSpacing: -.5))
                    .animate().fadeIn(delay: 150.ms).slideY(begin: .3, end: 0),
                const Text('Courier & Delivery CRM', style: TextStyle(color: AppColors.text2))
                    .animate().fadeIn(delay: 250.ms),
                const SizedBox(height: 28),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.bg2.withAlpha(225),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(children: [
                    TextField(
                      controller: _email,
                      keyboardType: TextInputType.emailAddress,
                      autofillHints: const [AutofillHints.email],
                      decoration: fieldDeco('Email', icon: Icons.mail_outline_rounded),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: _pass,
                      obscureText: _obscure,
                      onSubmitted: (_) => _login(),
                      decoration: fieldDeco('Password', icon: Icons.lock_outline_rounded).copyWith(
                        suffixIcon: IconButton(
                          onPressed: () => setState(() => _obscure = !_obscure),
                          icon: Icon(_obscure ? Icons.visibility_off_rounded : Icons.visibility_rounded,
                              size: 20, color: AppColors.text3),
                        ),
                      ),
                    ),
                    AnimatedSize(
                      duration: const Duration(milliseconds: 250),
                      child: _error == null
                          ? const SizedBox(width: double.infinity)
                          : Padding(
                              padding: const EdgeInsets.only(top: 12),
                              child: Text(_error!, style: const TextStyle(color: AppColors.red, fontSize: 13))
                                  .animate().shake(duration: 400.ms),
                            ),
                    ),
                    const SizedBox(height: 18),
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: FilledButton(
                        onPressed: _busy ? null : _login,
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.accent,
                          foregroundColor: Colors.black,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 200),
                          child: _busy
                              ? const SizedBox(
                                  key: ValueKey('l'),
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.black),
                                )
                              : const Text('Sign In',
                                  key: ValueKey('t'), style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                        ),
                      ),
                    ),
                  ]),
                ).animate().fadeIn(delay: 350.ms, duration: 500.ms).slideY(begin: .12, end: 0, curve: Curves.easeOut),
                const SizedBox(height: 18),
                const Text('Secured by Supabase Auth', style: TextStyle(color: AppColors.text3, fontSize: 11))
                    .animate().fadeIn(delay: 600.ms),
              ]),
            ),
          ),
        ),
      ]),
    );
  }
}

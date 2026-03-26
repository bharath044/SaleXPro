import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_theme.dart';

// ── Dummy customer accounts store ────────────────────────────
class _CustomerAccount {
  final String name;
  final String phone;
  final String email;
  final String password;
  const _CustomerAccount(
      {required this.name,
      required this.phone,
      required this.email,
      required this.password});
}

// In-memory store for demo
final List<_CustomerAccount> _registeredAccounts = [
  const _CustomerAccount(
    name: 'Ravi Kumar',
    phone: '9876543210',
    email: 'ravi@gmail.com',
    password: 'ravi123',
  ),
];

class CustomerLoginScreen extends ConsumerStatefulWidget {
  const CustomerLoginScreen({super.key});

  @override
  ConsumerState<CustomerLoginScreen> createState() =>
      _CustomerLoginScreenState();
}

class _CustomerLoginScreenState extends ConsumerState<CustomerLoginScreen>
    with TickerProviderStateMixin {
  late TabController _tabCtrl;
  late AnimationController _slideCtrl;
  late Animation<Offset> _slideAnim;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 2, vsync: this);
    _slideCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 600));
    _slideAnim =
        Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero).animate(
            CurvedAnimation(parent: _slideCtrl, curve: Curves.easeOutCubic));
    _fadeAnim =
        CurvedAnimation(parent: _slideCtrl, curve: Curves.easeOut);
    _slideCtrl.forward();
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    _slideCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: Stack(
        children: [
          // Gradient background
          Container(
              decoration:
                  const BoxDecoration(gradient: AppGradients.primary)),
          // Blobs
          Positioned(
            top: -60, right: -60,
            child: Container(
              width: 220, height: 220,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.06),
              ),
            ),
          ),
          Positioned(
            bottom: 200, left: -80,
            child: Container(
              width: 260, height: 260,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.04),
              ),
            ),
          ),
          // Header branding
          Positioned(
            top: MediaQuery.of(context).padding.top + 20,
            left: 0, right: 0,
            child: Column(
              children: [
                Container(
                  width: 64, height: 64,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Icon(Icons.headset_mic_rounded,
                      color: Colors.white, size: 34),
                ),
                const SizedBox(height: 14),
                Text('Customer Support',
                    style: GoogleFonts.manrope(
                        color: Colors.white,
                        fontSize: 26,
                        fontWeight: FontWeight.w800)),
                const SizedBox(height: 6),
                Text('Raise & track your complaints',
                    style: GoogleFonts.inter(
                        color: Colors.white.withOpacity(0.7),
                        fontSize: 14)),
              ],
            ),
          ),
          // White bottom sheet
          Align(
            alignment: Alignment.bottomCenter,
            child: SlideTransition(
              position: _slideAnim,
              child: FadeTransition(
                opacity: _fadeAnim,
                child: Container(
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius:
                        BorderRadius.vertical(top: Radius.circular(32)),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Handle bar
                      Container(
                        width: 40, height: 4,
                        margin: const EdgeInsets.only(top: 14, bottom: 8),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceHigh,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      // Tab bar
                      Container(
                        margin: const EdgeInsets.symmetric(
                            horizontal: 24, vertical: 8),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceLow,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: TabBar(
                          controller: _tabCtrl,
                          indicator: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [
                                Color(0xFF000666),
                                Color(0xFF1A237E)
                              ],
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          indicatorSize: TabBarIndicatorSize.tab,
                          dividerColor: Colors.transparent,
                          labelColor: Colors.white,
                          unselectedLabelColor: AppColors.textSecondary,
                          labelStyle: GoogleFonts.manrope(
                              fontWeight: FontWeight.w700,
                              fontSize: 13),
                          unselectedLabelStyle: GoogleFonts.manrope(
                              fontWeight: FontWeight.w600,
                              fontSize: 13),
                          padding: const EdgeInsets.all(4),
                          tabs: const [
                            Tab(text: 'Login'),
                            Tab(text: 'Create Account'),
                          ],
                        ),
                      ),
                      // Tab content
                      SizedBox(
                        height: 400,
                        child: TabBarView(
                          controller: _tabCtrl,
                          children: [
                            _LoginTab(onSwitchToRegister: () => _tabCtrl.animateTo(1)),
                            _RegisterTab(onSwitchToLogin: () => _tabCtrl.animateTo(0)),
                          ],
                        ),
                      ),
                      SizedBox(
                          height: MediaQuery.of(context).viewInsets.bottom +
                              MediaQuery.of(context).padding.bottom),
                    ],
                  ),
                ),
              ),
            ),
          ),
          // Back to staff login
          Positioned(
            bottom: MediaQuery.of(context).padding.bottom + 460,
            left: 0, right: 0,
            child: Center(
              child: TextButton.icon(
                onPressed: () => context.go('/login'),
                icon: const Icon(Icons.arrow_back_rounded,
                    size: 14, color: Colors.white70),
                label: Text('Staff Login',
                    style: GoogleFonts.inter(
                        color: Colors.white70, fontSize: 12)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── LOGIN TAB ────────────────────────────────────────────────
class _LoginTab extends StatefulWidget {
  final VoidCallback onSwitchToRegister;
  const _LoginTab({required this.onSwitchToRegister});

  @override
  State<_LoginTab> createState() => _LoginTabState();
}

class _LoginTabState extends State<_LoginTab> {
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _obscure = true;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  void _login() {
    final email = _emailCtrl.text.trim();
    final pass = _passCtrl.text;
    if (email.isEmpty || pass.isEmpty) {
      setState(() => _error = 'Please fill all fields');
      return;
    }
    setState(() { _loading = true; _error = null; });
    Future.delayed(const Duration(milliseconds: 1200), () {
      if (!mounted) return;
      // Check against registered accounts
      final account = _registeredAccounts.where((a) =>
          (a.email == email || a.phone == email) && a.password == pass).firstOrNull;
      if (account != null) {
        setState(() => _loading = false);
        context.go('/customer/home');
      } else {
        setState(() {
          _loading = false;
          _error = 'Invalid email/phone or password';
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _FieldLabel('EMAIL OR MOBILE'),
          const SizedBox(height: 8),
          _InputField(
            controller: _emailCtrl,
            hint: 'email@gmail.com or 9876543210',
            icon: Icons.person_outline_rounded,
            keyboardType: TextInputType.emailAddress,
          ),
          const SizedBox(height: 14),
          _FieldLabel('PASSWORD'),
          const SizedBox(height: 8),
          _InputField(
            controller: _passCtrl,
            hint: '••••••••',
            icon: Icons.lock_outline_rounded,
            obscure: _obscure,
            suffixIcon: IconButton(
              icon: Icon(
                _obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                color: AppColors.textMuted, size: 20,
              ),
              onPressed: () => setState(() => _obscure = !_obscure),
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: 10),
            _ErrorBox(message: _error!),
          ],
          const SizedBox(height: 20),
          // Login button
          _PrimaryButton(
            label: 'Login',
            icon: Icons.login_rounded,
            loading: _loading,
            onTap: _loading ? null : _login,
          ),
          const SizedBox(height: 16),
          Center(
            child: GestureDetector(
              onTap: widget.onSwitchToRegister,
              child: RichText(
                text: TextSpan(
                  text: "New user?  ",
                  style: GoogleFonts.inter(
                      fontSize: 13, color: AppColors.textMuted),
                  children: [
                    TextSpan(
                      text: 'Create Account',
                      style: GoogleFonts.inter(
                          fontSize: 13,
                          color: AppColors.primary,
                          fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── REGISTER TAB ─────────────────────────────────────────────
class _RegisterTab extends StatefulWidget {
  final VoidCallback onSwitchToLogin;
  const _RegisterTab({required this.onSwitchToLogin});

  @override
  State<_RegisterTab> createState() => _RegisterTabState();
}

class _RegisterTabState extends State<_RegisterTab> {
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  bool _obscurePass = true;
  bool _obscureConfirm = true;
  bool _loading = false;
  String? _error;
  String? _success;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  void _register() {
    final name = _nameCtrl.text.trim();
    final phone = _phoneCtrl.text.trim();
    final email = _emailCtrl.text.trim();
    final pass = _passCtrl.text;
    final confirm = _confirmCtrl.text;

    if (name.isEmpty || phone.isEmpty || email.isEmpty || pass.isEmpty) {
      setState(() => _error = 'Please fill all fields');
      return;
    }
    if (phone.length < 10) {
      setState(() => _error = 'Enter valid 10-digit mobile number');
      return;
    }
    if (!email.contains('@')) {
      setState(() => _error = 'Enter valid email address');
      return;
    }
    if (pass.length < 6) {
      setState(() => _error = 'Password must be at least 6 characters');
      return;
    }
    if (pass != confirm) {
      setState(() => _error = 'Passwords do not match');
      return;
    }
    // Check duplicate
    final exists = _registeredAccounts
        .any((a) => a.email == email || a.phone == phone);
    if (exists) {
      setState(() =>
          _error = 'Account already exists with this email or phone');
      return;
    }

    setState(() { _loading = true; _error = null; _success = null; });
    Future.delayed(const Duration(milliseconds: 1500), () {
      if (!mounted) return;
      // Register the account
      _registeredAccounts.add(_CustomerAccount(
        name: name, phone: phone, email: email, password: pass));
      setState(() {
        _loading = false;
        _success = 'Account created! You can now login.';
      });
      // Auto switch to login tab after 1.5s
      Future.delayed(const Duration(milliseconds: 1500), () {
        if (!mounted) return;
        widget.onSwitchToLogin();
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 10, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _FieldLabel('FULL NAME'),
          const SizedBox(height: 6),
          _InputField(
            controller: _nameCtrl,
            hint: 'Enter your full name',
            icon: Icons.badge_outlined,
          ),
          const SizedBox(height: 10),
          _FieldLabel('MOBILE NUMBER'),
          const SizedBox(height: 6),
          _InputField(
            controller: _phoneCtrl,
            hint: '9876543210',
            icon: Icons.phone_outlined,
            keyboardType: TextInputType.phone,
            maxLength: 10,
          ),
          const SizedBox(height: 10),
          _FieldLabel('EMAIL ADDRESS'),
          const SizedBox(height: 6),
          _InputField(
            controller: _emailCtrl,
            hint: 'email@gmail.com',
            icon: Icons.email_outlined,
            keyboardType: TextInputType.emailAddress,
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _FieldLabel('PASSWORD'),
                    const SizedBox(height: 6),
                    _InputField(
                      controller: _passCtrl,
                      hint: 'Min 6 chars',
                      icon: Icons.lock_outline_rounded,
                      obscure: _obscurePass,
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscurePass
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                          color: AppColors.textMuted, size: 18,
                        ),
                        onPressed: () =>
                            setState(() => _obscurePass = !_obscurePass),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _FieldLabel('CONFIRM'),
                    const SizedBox(height: 6),
                    _InputField(
                      controller: _confirmCtrl,
                      hint: 'Re-enter',
                      icon: Icons.lock_outline_rounded,
                      obscure: _obscureConfirm,
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscureConfirm
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                          color: AppColors.textMuted, size: 18,
                        ),
                        onPressed: () => setState(
                            () => _obscureConfirm = !_obscureConfirm),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (_error != null) ...[
            const SizedBox(height: 10),
            _ErrorBox(message: _error!),
          ],
          if (_success != null) ...[
            const SizedBox(height: 10),
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.success.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  const Icon(Icons.check_circle_outline,
                      color: AppColors.success, size: 16),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(_success!,
                        style: GoogleFonts.inter(
                            color: AppColors.success, fontSize: 12,
                            fontWeight: FontWeight.w600)),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 16),
          _PrimaryButton(
            label: 'Create Account',
            icon: Icons.person_add_rounded,
            loading: _loading,
            onTap: _loading ? null : _register,
          ),
          const SizedBox(height: 12),
          Center(
            child: GestureDetector(
              onTap: widget.onSwitchToLogin,
              child: RichText(
                text: TextSpan(
                  text: 'Already have an account?  ',
                  style: GoogleFonts.inter(
                      fontSize: 13, color: AppColors.textMuted),
                  children: [
                    TextSpan(
                      text: 'Login',
                      style: GoogleFonts.inter(
                          fontSize: 13,
                          color: AppColors.primary,
                          fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Shared widgets ────────────────────────────────────────────

class _FieldLabel extends StatelessWidget {
  final String text;
  const _FieldLabel(this.text);

  @override
  Widget build(BuildContext context) => Text(
        text,
        style: GoogleFonts.inter(
            fontSize: 10,
            fontWeight: FontWeight.w700,
            color: AppColors.textMuted,
            letterSpacing: 1.0),
      );
}

class _InputField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final IconData icon;
  final bool obscure;
  final Widget? suffixIcon;
  final TextInputType? keyboardType;
  final int? maxLength;

  const _InputField({
    required this.controller,
    required this.hint,
    required this.icon,
    this.obscure = false,
    this.suffixIcon,
    this.keyboardType,
    this.maxLength,
  });

  @override
  Widget build(BuildContext context) => TextFormField(
        controller: controller,
        obscureText: obscure,
        keyboardType: keyboardType,
        maxLength: maxLength,
        style: GoogleFonts.inter(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary),
        decoration: InputDecoration(
          counterText: '',
          hintText: hint,
          hintStyle:
              GoogleFonts.inter(color: AppColors.textMuted, fontSize: 13),
          prefixIcon:
              Icon(icon, color: AppColors.primary.withOpacity(0.7), size: 19),
          suffixIcon: suffixIcon,
          filled: true,
          fillColor: AppColors.surfaceLow,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(13),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(13),
            borderSide:
                const BorderSide(color: AppColors.primary, width: 2),
          ),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        ),
      );
}

class _ErrorBox extends StatelessWidget {
  final String message;
  const _ErrorBox({required this.message});

  @override
  Widget build(BuildContext context) => Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.error.withOpacity(0.08),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            const Icon(Icons.error_outline,
                color: AppColors.error, size: 16),
            const SizedBox(width: 8),
            Expanded(
              child: Text(message,
                  style: GoogleFonts.inter(
                      color: AppColors.error, fontSize: 12)),
            ),
          ],
        ),
      );
}

class _PrimaryButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool loading;
  final VoidCallback? onTap;

  const _PrimaryButton({
    required this.label,
    required this.icon,
    required this.loading,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => SizedBox(
        width: double.infinity,
        height: 52,
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: onTap != null
                ? const LinearGradient(
                    colors: [Color(0xFF000666), Color(0xFF1A237E)])
                : null,
            color: onTap == null ? AppColors.surfaceHigh : null,
            borderRadius: BorderRadius.circular(9999),
            boxShadow: onTap != null
                ? [
                    BoxShadow(
                      color: const Color(0xFF000666).withOpacity(0.3),
                      offset: const Offset(0, 6),
                      blurRadius: 18,
                    ),
                  ]
                : null,
          ),
          child: ElevatedButton.icon(
            onPressed: onTap,
            icon: loading
                ? const SizedBox(
                    width: 18, height: 18,
                    child: CircularProgressIndicator(
                        color: Colors.white, strokeWidth: 2))
                : Icon(icon, color: Colors.white, size: 18),
            label: Text(loading ? 'Please wait...' : label,
                style: GoogleFonts.manrope(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w700)),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.transparent,
              shadowColor: Colors.transparent,
              shape: const StadiumBorder(),
            ),
          ),
        ),
      );
}

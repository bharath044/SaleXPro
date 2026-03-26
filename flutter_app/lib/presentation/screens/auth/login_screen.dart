import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_theme.dart';
import '../../providers/auth_provider.dart';
import 'package:go_router/go_router.dart';

// ── Customer account store (demo) ────────────────────────────
class _CustAccount {
  final String name;
  final String phone;
  final String email;
  final String password;
  const _CustAccount(
      {required this.name,
      required this.phone,
      required this.email,
      required this.password});
}

final List<_CustAccount> _customerAccounts = [
  const _CustAccount(
      name: 'Ravi Kumar',
      phone: '9876543210',
      email: 'ravi@gmail.com',
      password: 'ravi123'),
];

// ── Login Screen ──────────────────────────────────────────────
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen>
    with SingleTickerProviderStateMixin {
  final _emailCtrl    = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _formKey      = GlobalKey<FormState>();
  bool _obscure       = true;

  late AnimationController _animCtrl;
  late Animation<double>   _fadeAnim;
  late Animation<Offset>   _slideAnim;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 700));
    _fadeAnim =
        CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut);
    _slideAnim =
        Tween<Offset>(begin: const Offset(0, 0.14), end: Offset.zero)
            .animate(CurvedAnimation(
                parent: _animCtrl, curve: Curves.easeOutCubic));
    _animCtrl.forward();
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    final email = _emailCtrl.text.trim();
    final pass  = _passwordCtrl.text.trim();

    // Check customer accounts first
    final cust = _customerAccounts
        .where((a) =>
            (a.email == email || a.phone == email) && a.password == pass)
        .firstOrNull;
    if (cust != null) {
      if (!mounted) return;
      context.go('/customer/home');
      return;
    }

    // Staff API login
    await ref.read(authProvider.notifier).login(email, pass);
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);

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
            top: -80, right: -60,
            child: Container(
              width: 240, height: 240,
              decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(0.05)),
            ),
          ),
          Positioned(
            top: 70, right: 40,
            child: Container(
              width: 90, height: 90,
              decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.primaryAccent.withOpacity(0.12)),
            ),
          ),
          Positioned(
            bottom: 320, left: -50,
            child: Container(
              width: 150, height: 150,
              decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(0.04)),
            ),
          ),

          SafeArea(
            child: Column(
              children: [
                // ── Brand Header ─────────────────────────────
                Expanded(
                  flex: 3,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(32, 24, 32, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 50, height: 50,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(Icons.bolt_rounded,
                              color: Colors.white, size: 28),
                        ),
                        const Spacer(),
                        Text('SaleXPro',
                            style: GoogleFonts.manrope(
                                fontSize: 38,
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                                letterSpacing: -0.5)),
                        const SizedBox(height: 5),
                        Text('Sales & Service Management',
                            style: GoogleFonts.inter(
                                fontSize: 13,
                                color: Colors.white.withOpacity(0.6),
                                letterSpacing: 0.2)),
                        const SizedBox(height: 28),
                      ],
                    ),
                  ),
                ),

                // ── White card ───────────────────────────────
                Expanded(
                  flex: 7,
                  child: FadeTransition(
                    opacity: _fadeAnim,
                    child: SlideTransition(
                      position: _slideAnim,
                      child: Container(
                        width: double.infinity,
                        decoration: const BoxDecoration(
                          color: AppColors.background,
                          borderRadius: BorderRadius.vertical(
                              top: Radius.circular(32)),
                        ),
                        padding:
                            const EdgeInsets.fromLTRB(28, 10, 28, 20),
                        child: SingleChildScrollView(
                          child: Form(
                            key: _formKey,
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                // Handle bar
                                Center(
                                  child: Container(
                                    width: 40, height: 4,
                                    margin: const EdgeInsets.symmetric(
                                        vertical: 14),
                                    decoration: BoxDecoration(
                                        color: AppColors.surfaceHighest,
                                        borderRadius:
                                            BorderRadius.circular(2)),
                                  ),
                                ),

                                Text('Welcome back 👋',
                                    style: GoogleFonts.manrope(
                                        fontSize: 24,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.textPrimary)),
                                const SizedBox(height: 4),
                                Text('Sign in to continue',
                                    style: GoogleFonts.inter(
                                        fontSize: 13,
                                        color: AppColors.textMuted)),
                                const SizedBox(height: 28),

                                // Email field
                                _label('EMAIL OR MOBILE NUMBER'),
                                const SizedBox(height: 8),
                                TextFormField(
                                  controller: _emailCtrl,
                                  keyboardType:
                                      TextInputType.emailAddress,
                                  style: GoogleFonts.inter(
                                      fontSize: 15,
                                      color: AppColors.textPrimary),
                                  decoration: const InputDecoration(
                                    hintText:
                                        'email@company.com or 9876543210',
                                    prefixIcon: Icon(
                                        Icons.person_outline_rounded,
                                        color: AppColors.textMuted,
                                        size: 20),
                                  ),
                                  validator: (v) => v == null || v.isEmpty
                                      ? 'Enter email or mobile'
                                      : null,
                                ),
                                const SizedBox(height: 18),

                                // Password field
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    _label('PASSWORD'),
                                    Text('Forgot password?',
                                        style: GoogleFonts.inter(
                                            fontSize: 12,
                                            color: AppColors.primary,
                                            fontWeight:
                                                FontWeight.w600)),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                TextFormField(
                                  controller: _passwordCtrl,
                                  obscureText: _obscure,
                                  style: GoogleFonts.inter(
                                      fontSize: 15,
                                      color: AppColors.textPrimary),
                                  decoration: InputDecoration(
                                    hintText: '••••••••',
                                    prefixIcon: const Icon(
                                        Icons.lock_outline_rounded,
                                        color: AppColors.textMuted,
                                        size: 20),
                                    suffixIcon: IconButton(
                                      icon: Icon(
                                        _obscure
                                            ? Icons
                                                .visibility_off_outlined
                                            : Icons.visibility_outlined,
                                        color: AppColors.textMuted,
                                        size: 20,
                                      ),
                                      onPressed: () => setState(
                                          () => _obscure = !_obscure),
                                    ),
                                  ),
                                  validator: (v) =>
                                      v == null || v.isEmpty
                                          ? 'Enter password'
                                          : null,
                                ),

                                // Error banner
                                if (authState.error != null) ...[
                                  const SizedBox(height: 14),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 14, vertical: 11),
                                    decoration: BoxDecoration(
                                      color: AppColors.error
                                          .withOpacity(0.08),
                                      borderRadius:
                                          BorderRadius.circular(12),
                                    ),
                                    child: Row(children: [
                                      const Icon(
                                          Icons.error_outline_rounded,
                                          color: AppColors.error,
                                          size: 16),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(authState.error!,
                                            style: GoogleFonts.inter(
                                                fontSize: 12,
                                                color: AppColors.error)),
                                      ),
                                    ]),
                                  ),
                                ],

                                const SizedBox(height: 28),

                                // Sign In button
                                GestureDetector(
                                  onTap: authState.isLoading
                                      ? null
                                      : _login,
                                  child: AnimatedContainer(
                                    duration: const Duration(
                                        milliseconds: 200),
                                    width: double.infinity,
                                    height: 56,
                                    decoration: BoxDecoration(
                                      gradient: !authState.isLoading
                                          ? const LinearGradient(
                                              colors: [
                                                Color(0xFF000666),
                                                Color(0xFF343D96),
                                              ],
                                              begin:
                                                  Alignment.centerLeft,
                                              end: Alignment.centerRight,
                                            )
                                          : null,
                                      color: authState.isLoading
                                          ? AppColors.surfaceHighest
                                          : null,
                                      borderRadius:
                                          BorderRadius.circular(9999),
                                      boxShadow: !authState.isLoading
                                          ? [
                                              BoxShadow(
                                                color: const Color(
                                                        0xFF000666)
                                                    .withOpacity(0.32),
                                                offset:
                                                    const Offset(0, 8),
                                                blurRadius: 20,
                                              )
                                            ]
                                          : null,
                                    ),
                                    child: Center(
                                      child: authState.isLoading
                                          ? const SizedBox(
                                              width: 22, height: 22,
                                              child:
                                                  CircularProgressIndicator(
                                                      color: Colors.white,
                                                      strokeWidth: 2.5))
                                          : Row(
                                              mainAxisSize:
                                                  MainAxisSize.min,
                                              children: [
                                                const Icon(
                                                    Icons.login_rounded,
                                                    color: Colors.white,
                                                    size: 18),
                                                const SizedBox(width: 8),
                                                Text('Sign In',
                                                    style:
                                                        GoogleFonts.manrope(
                                                            fontSize: 16,
                                                            fontWeight:
                                                                FontWeight
                                                                    .w700,
                                                            color: Colors
                                                                .white)),
                                              ],
                                            ),
                                    ),
                                  ),
                                ),

                                const SizedBox(height: 20),

                                // Create Account link
                                Center(
                                  child: GestureDetector(
                                    onTap: () =>
                                        _showRegisterSheet(context),
                                    child: RichText(
                                      text: TextSpan(
                                        text: 'New here?  ',
                                        style: GoogleFonts.inter(
                                            fontSize: 13,
                                            color: AppColors.textMuted),
                                        children: [
                                          TextSpan(
                                            text: 'Create Account',
                                            style: GoogleFonts.inter(
                                                fontSize: 13,
                                                color: AppColors.primary,
                                                fontWeight:
                                                    FontWeight.w700),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),

                                const SizedBox(height: 20),
                                Center(
                                  child: Text(
                                    'PRIVACY POLICY  •  TERMS OF SERVICE',
                                    style: GoogleFonts.inter(
                                        fontSize: 10,
                                        color: AppColors.textMuted,
                                        letterSpacing: 0.5),
                                  ),
                                ),
                                SizedBox(
                                    height: MediaQuery.of(context)
                                        .viewInsets
                                        .bottom),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showRegisterSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const _RegisterSheet(),
    );
  }

  Widget _label(String text) => Text(
        text,
        style: GoogleFonts.inter(
            fontSize: 10,
            fontWeight: FontWeight.w700,
            color: AppColors.textMuted,
            letterSpacing: 1.0),
      );
}

// ══════════════════════════════════════════════════════════════
// REGISTER BOTTOM SHEET
// ══════════════════════════════════════════════════════════════
class _RegisterSheet extends StatefulWidget {
  const _RegisterSheet();

  @override
  State<_RegisterSheet> createState() => _RegisterSheetState();
}

class _RegisterSheetState extends State<_RegisterSheet> {
  final _nameCtrl    = TextEditingController();
  final _phoneCtrl   = TextEditingController();
  final _emailCtrl   = TextEditingController();
  final _passCtrl    = TextEditingController();
  final _confirmCtrl = TextEditingController();
  bool _obscurePass    = true;
  bool _obscureConfirm = true;
  bool _loading = false;
  bool _done    = false;
  String? _error;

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
    final name    = _nameCtrl.text.trim();
    final phone   = _phoneCtrl.text.trim();
    final email   = _emailCtrl.text.trim();
    final pass    = _passCtrl.text;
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
    final exists = _customerAccounts
        .any((a) => a.email == email || a.phone == phone);
    if (exists) {
      setState(() => _error = 'Account already exists');
      return;
    }

    setState(() { _loading = true; _error = null; });
    Future.delayed(const Duration(milliseconds: 1500), () {
      if (!mounted) return;
      _customerAccounts.add(_CustAccount(
          name: name, phone: phone, email: email, password: pass));
      setState(() { _loading = false; _done = true; });
      Future.delayed(const Duration(milliseconds: 1600), () {
        if (!mounted) return;
        Navigator.pop(context); // close sheet → back to login
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: EdgeInsets.fromLTRB(
          24, 16, 24, MediaQuery.of(context).viewInsets.bottom + 28),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Handle
            Center(
              child: Container(
                width: 40, height: 4,
                margin: const EdgeInsets.only(bottom: 20),
                decoration: BoxDecoration(
                    color: AppColors.surfaceHighest,
                    borderRadius: BorderRadius.circular(2)),
              ),
            ),
            // Header
            Row(
              children: [
                Container(
                  width: 40, height: 40,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                        colors: [Color(0xFF000666), Color(0xFF1A237E)]),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.person_add_rounded,
                      color: Colors.white, size: 20),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Create Account',
                        style: GoogleFonts.manrope(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary)),
                    Text('Fill in your details',
                        style: GoogleFonts.inter(
                            fontSize: 12, color: AppColors.textMuted)),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Fields
            _sheetField(_nameCtrl,  'FULL NAME',       'Enter your full name',        Icons.badge_outlined),
            const SizedBox(height: 14),
            _sheetField(_phoneCtrl, 'MOBILE NUMBER',   '9876543210',                  Icons.phone_outlined,
                keyboardType: TextInputType.phone, maxLength: 10),
            const SizedBox(height: 14),
            _sheetField(_emailCtrl, 'EMAIL ADDRESS',   'email@gmail.com',             Icons.email_outlined,
                keyboardType: TextInputType.emailAddress),
            const SizedBox(height: 14),

            Row(children: [
              Expanded(child: _sheetField(_passCtrl, 'PASSWORD', 'Min 6 chars',
                  Icons.lock_outline_rounded,
                  obscure: _obscurePass,
                  suffix: IconButton(
                    icon: Icon(_obscurePass
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                        color: AppColors.textMuted, size: 18),
                    onPressed: () =>
                        setState(() => _obscurePass = !_obscurePass),
                  ))),
              const SizedBox(width: 12),
              Expanded(child: _sheetField(_confirmCtrl, 'CONFIRM', 'Re-enter',
                  Icons.lock_outline_rounded,
                  obscure: _obscureConfirm,
                  suffix: IconButton(
                    icon: Icon(_obscureConfirm
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                        color: AppColors.textMuted, size: 18),
                    onPressed: () =>
                        setState(() => _obscureConfirm = !_obscureConfirm),
                  ))),
            ]),

            if (_error != null) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                    color: AppColors.error.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(10)),
                child: Row(children: [
                  const Icon(Icons.error_outline, color: AppColors.error, size: 16),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(_error!,
                        style: GoogleFonts.inter(
                            color: AppColors.error, fontSize: 12)),
                  ),
                ]),
              ),
            ],
            if (_done) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                    color: AppColors.success.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10)),
                child: Row(children: [
                  const Icon(Icons.check_circle_rounded,
                      color: AppColors.success, size: 18),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text('Account created! You can now login.',
                        style: GoogleFonts.inter(
                            color: AppColors.success,
                            fontSize: 13,
                            fontWeight: FontWeight.w600)),
                  ),
                ]),
              ),
            ],

            const SizedBox(height: 22),

            // Button
            GestureDetector(
              onTap: _loading || _done ? null : _register,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: double.infinity,
                height: 54,
                decoration: BoxDecoration(
                  gradient: (!_loading && !_done)
                      ? const LinearGradient(
                          colors: [Color(0xFF000666), Color(0xFF343D96)],
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight)
                      : null,
                  color: (_loading || _done) ? AppColors.surfaceHighest : null,
                  borderRadius: BorderRadius.circular(9999),
                  boxShadow: (!_loading && !_done)
                      ? [BoxShadow(
                          color: const Color(0xFF000666).withOpacity(0.28),
                          offset: const Offset(0, 8),
                          blurRadius: 18)]
                      : null,
                ),
                child: Center(
                  child: _loading
                      ? const SizedBox(
                          width: 22, height: 22,
                          child: CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 2.5))
                      : Row(mainAxisSize: MainAxisSize.min, children: [
                          Icon(
                            _done
                                ? Icons.check_rounded
                                : Icons.person_add_rounded,
                            color: Colors.white, size: 18),
                          const SizedBox(width: 8),
                          Text(
                            _done ? 'Account Created!' : 'Create Account',
                            style: GoogleFonts.manrope(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: Colors.white)),
                        ]),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sheetField(
    TextEditingController ctrl,
    String label,
    String hint,
    IconData icon, {
    bool obscure = false,
    Widget? suffix,
    TextInputType? keyboardType,
    int? maxLength,
  }) =>
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: GoogleFonts.inter(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textMuted,
                  letterSpacing: 1.0)),
          const SizedBox(height: 6),
          TextFormField(
            controller: ctrl,
            obscureText: obscure,
            keyboardType: keyboardType,
            maxLength: maxLength,
            style: GoogleFonts.inter(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppColors.textPrimary),
            decoration: InputDecoration(
              counterText: '',
              hintText: hint,
              hintStyle:
                  GoogleFonts.inter(color: AppColors.textMuted, fontSize: 13),
              prefixIcon: Icon(icon,
                  color: AppColors.primary.withOpacity(0.7), size: 19),
              suffixIcon: suffix,
              filled: true,
              fillColor: AppColors.surfaceLow,
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none),
              focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide:
                      const BorderSide(color: AppColors.primary, width: 2)),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            ),
          ),
        ],
      );
}

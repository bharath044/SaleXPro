import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_theme.dart';
import '../../providers/auth_provider.dart';

class AdminDashboardScreen extends ConsumerWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          // ── Gradient Header ──────────────────────────────────
          SliverToBoxAdapter(
            child: Container(
              decoration: const BoxDecoration(gradient: AppGradients.primary),
              padding: EdgeInsets.fromLTRB(
                  24, MediaQuery.of(context).padding.top + 16, 24, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      // Brand logo
                      Container(
                        width: 36, height: 36,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.bolt_rounded,
                            color: Colors.white, size: 20),
                      ),
                      const SizedBox(width: 10),
                      Text('Executive Precision',
                          style: GoogleFonts.manrope(
                              fontSize: 14, fontWeight: FontWeight.w600,
                              color: Colors.white.withOpacity(0.9))),
                      const Spacer(),
                      // Notifications
                      _HeaderBtn(
                          icon: Icons.notifications_outlined,
                          badge: '3',
                          onTap: () {}),
                      const SizedBox(width: 8),
                      // Profile
                      GestureDetector(
                        onTap: () => context.go('/profile'),
                        child: Container(
                          width: 36, height: 36,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.15),
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(
                              (user?.name ?? 'A').substring(0, 1).toUpperCase(),
                              style: GoogleFonts.manrope(
                                  fontSize: 14, fontWeight: FontWeight.w700,
                                  color: Colors.white),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  Text(
                    'Welcome back,\n${user?.name?.split(' ').first ?? 'Admin'}',
                    style: GoogleFonts.manrope(
                        fontSize: 26, fontWeight: FontWeight.w800,
                        color: Colors.white, height: 1.2),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.success.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      Container(
                        width: 6, height: 6,
                        decoration: const BoxDecoration(
                            color: AppColors.success, shape: BoxShape.circle),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Your regional performance is up by 12% this week',
                        style: GoogleFonts.inter(
                            fontSize: 11, color: AppColors.success,
                            fontWeight: FontWeight.w500),
                      ),
                    ]),
                  ),
                  const SizedBox(height: 20),

                  // Quick action buttons
                  Row(children: [
                    _HeroBtn(
                        label: 'Generate\nReport',
                        icon: Icons.bar_chart_rounded,
                        onTap: () {}),
                    const SizedBox(width: 10),
                    _HeroBtn(
                        label: 'View\nRoadmap',
                        icon: Icons.map_outlined,
                        onTap: () {}),
                  ]),
                ],
              ),
            ),
          ),

          // ── Overlapping stat cards ───────────────────────────
          SliverToBoxAdapter(
            child: Transform.translate(
              offset: const Offset(0, -20),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: [
                    // Row 1
                    Row(children: [
                      Expanded(child: _StatCard(
                        label: 'TOTAL SALES',
                        value: '₹4,28,500',
                        sub: '+9.5%',
                        subPositive: true,
                        icon: Icons.trending_up_rounded,
                        iconColor: AppColors.success,
                      )),
                      const SizedBox(width: 12),
                      Expanded(child: _StatCard(
                        label: 'ACTIVE TICKETS',
                        value: '24',
                        sub: 'High priority',
                        subPositive: false,
                        icon: Icons.build_circle_rounded,
                        iconColor: AppColors.warning,
                      )),
                    ]),
                    const SizedBox(height: 12),
                    // Row 2
                    Row(children: [
                      Expanded(child: _StatCard(
                        label: 'PENDING INVOICES',
                        value: '12',
                        sub: '₹2,45,000 due',
                        subPositive: false,
                        icon: Icons.receipt_long_rounded,
                        iconColor: AppColors.error,
                      )),
                      const SizedBox(width: 12),
                      Expanded(child: _StatCard(
                        label: 'ATTENDANCE',
                        value: '98%',
                        sub: 'On Time',
                        subPositive: true,
                        icon: Icons.check_circle_rounded,
                        iconColor: AppColors.success,
                      )),
                    ]),
                  ],
                ),
              ),
            ),
          ),

          // ── Quick Actions ────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _SectionTitle('Quick actions'),
                  const SizedBox(height: 12),
                  GridView.count(
                    crossAxisCount: 4,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    childAspectRatio: 0.82,
                    mainAxisSpacing: 10, crossAxisSpacing: 10,
                    children: [
                      _QuickAction(icon: Icons.access_time_rounded,
                          label: 'Main\nAttendance', color: AppColors.primary,
                          onTap: () => context.go('/attendance')),
                      _QuickAction(icon: Icons.build_circle_rounded,
                          label: 'Raise\nTicket', color: AppColors.warning,
                          onTap: () => context.go('/service/tickets')),
                      _QuickAction(icon: Icons.add_shopping_cart_rounded,
                          label: 'New\nSale', color: AppColors.success,
                          onTap: () => context.go('/sales/entry')),
                      _QuickAction(icon: Icons.star_rounded,
                          label: 'Feedback', color: const Color(0xFF8E44AD),
                          onTap: () => context.go('/feedback')),
                      _QuickAction(icon: Icons.people_rounded,
                          label: 'Customers', color: AppColors.info,
                          onTap: () => context.go('/customers')),
                      _QuickAction(icon: Icons.manage_accounts_rounded,
                          label: 'Employees', color: const Color(0xFF8E44AD),
                          onTap: () => context.go('/employees')),
                      _QuickAction(icon: Icons.account_tree_rounded,
                          label: 'Branch', color: AppColors.primaryLighter,
                          onTap: () => context.go('/dashboard/branch')),
                      _QuickAction(icon: Icons.flag_rounded,
                          label: 'Targets', color: AppColors.warning,
                          onTap: () => context.go('/targets')),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // ── Revenue Trend ─────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _SectionTitle('Revenue Trends'),
                      Text('Last 7 Days',
                          style: GoogleFonts.inter(
                              fontSize: 12, color: AppColors.primary,
                              fontWeight: FontWeight.w600)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _RevenueChart(),
                ],
              ),
            ),
          ),

          // ── Service Activity ──────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _SectionTitle('Service Activity'),
                      GestureDetector(
                        onTap: () => context.go('/service/tickets'),
                        child: Text('VIEW ALL ACTIVITY',
                            style: GoogleFonts.inter(
                                fontSize: 10, color: AppColors.primary,
                                fontWeight: FontWeight.w700, letterSpacing: 0.5)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ..._activities.map((a) => _ActivityRow(activity: a)),
                ],
              ),
            ),
          ),

          // ── Client Satisfaction ───────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: AppGradients.soft,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Row(children: [
                  Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('CLIENT SATISFACTION',
                        style: GoogleFonts.inter(
                            fontSize: 10, color: Colors.white.withOpacity(0.7),
                            letterSpacing: 0.8, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 6),
                    Text('4.8',
                        style: GoogleFonts.manrope(
                            fontSize: 40, fontWeight: FontWeight.w800,
                            color: Colors.white, height: 1)),
                    const SizedBox(height: 4),
                    Row(children: List.generate(5, (i) => Icon(
                          i < 4 ? Icons.star_rounded : Icons.star_half_rounded,
                          color: const Color(0xFFFBBC04), size: 14))),
                    const SizedBox(height: 4),
                    Text('Based on 1,281 responses this month',
                        style: GoogleFonts.inter(
                            fontSize: 10,
                            color: Colors.white.withOpacity(0.65))),
                  ]),
                  const Spacer(),
                  Icon(Icons.sentiment_very_satisfied_rounded,
                      color: Colors.white.withOpacity(0.25), size: 72),
                ]),
              ),
            ),
          ),
        ],
      ),
    );
  }

  static final _activities = [
    {'icon': Icons.check_circle_rounded, 'color': AppColors.success,
     'title': 'Technician: Dana Smith', 'sub': 'Ticket #AG219 Resolved — 2 hrs ago'},
    {'icon': Icons.upgrade_rounded, 'color': AppColors.primary,
     'title': 'Fiber Line Upgrade', 'sub': 'Client: Alex CORP — 3 hrs ago'},
    {'icon': Icons.warning_rounded, 'color': AppColors.error,
     'title': 'Outage Reported', 'sub': 'Location: Sector 4 & 5 — 5 hrs ago'},
  ];
}

// ── Sub-widgets ──────────────────────────────────────────────────

class _HeaderBtn extends StatelessWidget {
  final IconData icon;
  final String? badge;
  final VoidCallback onTap;
  const _HeaderBtn({required this.icon, this.badge, required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Stack(children: [
          Container(
            width: 36, height: 36,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: Colors.white, size: 18),
          ),
          if (badge != null)
            Positioned(
              top: 0, right: 0,
              child: Container(
                width: 16, height: 16,
                decoration: const BoxDecoration(
                    color: AppColors.warning, shape: BoxShape.circle),
                child: Center(
                  child: Text(badge!,
                      style: GoogleFonts.inter(
                          fontSize: 8, color: Colors.white,
                          fontWeight: FontWeight.w700)),
                ),
              ),
            ),
        ]),
      );
}

class _HeroBtn extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  const _HeroBtn({required this.label, required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) => Expanded(
        child: GestureDetector(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.12),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white.withOpacity(0.2)),
            ),
            child: Row(children: [
              Icon(icon, color: Colors.white, size: 18),
              const SizedBox(width: 8),
              Text(label,
                  style: GoogleFonts.manrope(
                      fontSize: 12, fontWeight: FontWeight.w600,
                      color: Colors.white, height: 1.3)),
            ]),
          ),
        ),
      );
}

class _StatCard extends StatelessWidget {
  final String label, value, sub;
  final bool subPositive;
  final IconData icon;
  final Color iconColor;
  const _StatCard({
    required this.label, required this.value, required this.sub,
    required this.subPositive, required this.icon, required this.iconColor,
  });

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: AppShadows.card,
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text(label,
                style: GoogleFonts.inter(
                    fontSize: 9, fontWeight: FontWeight.w600,
                    color: AppColors.textMuted, letterSpacing: 0.5)),
            Container(
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                color: iconColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: iconColor, size: 14),
            ),
          ]),
          const SizedBox(height: 10),
          Text(value,
              style: GoogleFonts.manrope(
                  fontSize: 22, fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary, height: 1)),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
            decoration: BoxDecoration(
              color: (subPositive ? AppColors.success : AppColors.error)
                  .withOpacity(0.1),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(sub,
                style: GoogleFonts.inter(
                    fontSize: 10, fontWeight: FontWeight.w600,
                    color: subPositive ? AppColors.success : AppColors.warning)),
          ),
        ]),
      );
}

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) => Text(text,
      style: GoogleFonts.manrope(
          fontSize: 16, fontWeight: FontWeight.w700,
          color: AppColors.textPrimary));
}

class _QuickAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _QuickAction(
      {required this.icon, required this.label, required this.color,
       required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: AppShadows.card,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 38, height: 38,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(height: 6),
              Text(label,
                  style: GoogleFonts.inter(
                      fontSize: 10, fontWeight: FontWeight.w500,
                      color: AppColors.textSecondary, height: 1.3),
                  textAlign: TextAlign.center),
            ],
          ),
        ),
      );
}

class _RevenueChart extends StatelessWidget {
  const _RevenueChart();
  static const _data = [42, 58, 35, 65, 48, 72, 88];
  static const _labels = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  @override
  Widget build(BuildContext context) {
    final max = _data.reduce((a, b) => a > b ? a : b).toDouble();
    return Container(
      height: 140,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: AppShadows.card,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: List.generate(_data.length, (i) {
          final h = (_data[i] / max);
          final isToday = i == _data.length - 1;
          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Expanded(
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: FractionallySizedBox(
                        heightFactor: h,
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: isToday
                                ? AppGradients.soft
                                : null,
                            color: isToday
                                ? null
                                : AppColors.primaryFixed,
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(_labels[i],
                      style: GoogleFonts.inter(
                          fontSize: 9,
                          color: isToday
                              ? AppColors.primary
                              : AppColors.textMuted,
                          fontWeight: isToday
                              ? FontWeight.w700
                              : FontWeight.w400)),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}

class _ActivityRow extends StatelessWidget {
  final Map<String, dynamic> activity;
  const _ActivityRow({required this.activity});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: AppShadows.card,
          ),
          child: Row(children: [
            Container(
              width: 36, height: 36,
              decoration: BoxDecoration(
                color: (activity['color'] as Color).withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(activity['icon'] as IconData,
                  color: activity['color'] as Color, size: 18),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(activity['title'] as String,
                      style: GoogleFonts.manrope(
                          fontSize: 13, fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary)),
                  const SizedBox(height: 2),
                  Text(activity['sub'] as String,
                      style: GoogleFonts.inter(
                          fontSize: 11, color: AppColors.textSecondary)),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded,
                color: AppColors.textMuted, size: 16),
          ]),
        ),
      );
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_theme.dart';
import '../providers/auth_provider.dart';

// ─── Nav item model ───────────────────────────────────────────
class _NavItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final String path;
  const _NavItem({required this.icon, required this.activeIcon, required this.label, required this.path});
}

// ─── Role → Nav config ────────────────────────────────────────
List<_NavItem> _navForRole(String role) {
  switch (role) {
    case 'super_admin':
      return const [
        _NavItem(icon: Icons.dashboard_outlined, activeIcon: Icons.dashboard_rounded, label: 'Dashboard', path: '/dashboard/admin'),
        _NavItem(icon: Icons.people_outline, activeIcon: Icons.people_alt_rounded, label: 'Customers', path: '/customers'),
        _NavItem(icon: Icons.build_outlined, activeIcon: Icons.build_circle_rounded, label: 'Tickets', path: '/service/tickets'),
        _NavItem(icon: Icons.bar_chart_outlined, activeIcon: Icons.bar_chart_rounded, label: 'Sales', path: '/sales/leads'),
        _NavItem(icon: Icons.menu_rounded, activeIcon: Icons.menu_rounded, label: 'More', path: ''),
      ];
    case 'branch_manager':
      return const [
        _NavItem(icon: Icons.account_tree_outlined, activeIcon: Icons.account_tree_rounded, label: 'Branch', path: '/dashboard/branch'),
        _NavItem(icon: Icons.people_outline, activeIcon: Icons.people_alt_rounded, label: 'Customers', path: '/customers'),
        _NavItem(icon: Icons.build_outlined, activeIcon: Icons.build_circle_rounded, label: 'Tickets', path: '/service/tickets'),
        _NavItem(icon: Icons.flag_outlined, activeIcon: Icons.flag_rounded, label: 'Targets', path: '/targets'),
        _NavItem(icon: Icons.menu_rounded, activeIcon: Icons.menu_rounded, label: 'More', path: ''),
      ];
    case 'sales_head':
      return const [
        _NavItem(icon: Icons.dashboard_outlined, activeIcon: Icons.dashboard_rounded, label: 'Dashboard', path: '/dashboard/sales'),
        _NavItem(icon: Icons.trending_up_outlined, activeIcon: Icons.trending_up_rounded, label: 'Leads', path: '/sales/leads'),
        _NavItem(icon: Icons.people_outline, activeIcon: Icons.people_alt_rounded, label: 'Customers', path: '/customers'),
        _NavItem(icon: Icons.flag_outlined, activeIcon: Icons.flag_rounded, label: 'Targets', path: '/targets'),
        _NavItem(icon: Icons.menu_rounded, activeIcon: Icons.menu_rounded, label: 'More', path: ''),
      ];
    case 'sales_person':
      return const [
        _NavItem(icon: Icons.dashboard_outlined, activeIcon: Icons.dashboard_rounded, label: 'Dashboard', path: '/dashboard/sales'),
        _NavItem(icon: Icons.trending_up_outlined, activeIcon: Icons.trending_up_rounded, label: 'Leads', path: '/sales/leads'),
        _NavItem(icon: Icons.people_outline, activeIcon: Icons.people_alt_rounded, label: 'Customers', path: '/customers'),
        _NavItem(icon: Icons.access_time_outlined, activeIcon: Icons.access_time_rounded, label: 'Attendance', path: '/attendance'),
        _NavItem(icon: Icons.menu_rounded, activeIcon: Icons.menu_rounded, label: 'More', path: ''),
      ];
    case 'service_head':
      return const [
        _NavItem(icon: Icons.dashboard_outlined, activeIcon: Icons.dashboard_rounded, label: 'Dashboard', path: '/dashboard/service'),
        _NavItem(icon: Icons.build_outlined, activeIcon: Icons.build_circle_rounded, label: 'Tickets', path: '/service/tickets'),
        _NavItem(icon: Icons.people_outline, activeIcon: Icons.people_alt_rounded, label: 'Customers', path: '/customers'),
        _NavItem(icon: Icons.flag_outlined, activeIcon: Icons.flag_rounded, label: 'Targets', path: '/targets'),
        _NavItem(icon: Icons.menu_rounded, activeIcon: Icons.menu_rounded, label: 'More', path: ''),
      ];
    case 'engineer':
      return const [
        _NavItem(icon: Icons.build_outlined, activeIcon: Icons.build_circle_rounded, label: 'My Tickets', path: '/service/tickets'),
        _NavItem(icon: Icons.access_time_outlined, activeIcon: Icons.access_time_rounded, label: 'Attendance', path: '/attendance'),
        _NavItem(icon: Icons.location_on_outlined, activeIcon: Icons.location_on_rounded, label: 'Tracking', path: '/tracking'),
        _NavItem(icon: Icons.star_outline_rounded, activeIcon: Icons.star_rounded, label: 'Feedback', path: '/feedback'),
        _NavItem(icon: Icons.menu_rounded, activeIcon: Icons.menu_rounded, label: 'More', path: ''),
      ];
    case 'accounts':
      return const [
        _NavItem(icon: Icons.receipt_long_outlined, activeIcon: Icons.receipt_long_rounded, label: 'Billing', path: '/billing'),
        _NavItem(icon: Icons.people_outline, activeIcon: Icons.people_alt_rounded, label: 'Customers', path: '/customers'),
        _NavItem(icon: Icons.flag_outlined, activeIcon: Icons.flag_rounded, label: 'Targets', path: '/targets'),
        _NavItem(icon: Icons.access_time_outlined, activeIcon: Icons.access_time_rounded, label: 'Attendance', path: '/attendance'),
        _NavItem(icon: Icons.menu_rounded, activeIcon: Icons.menu_rounded, label: 'More', path: ''),
      ];
    case 'telecaller':
      return const [
        _NavItem(icon: Icons.trending_up_outlined, activeIcon: Icons.trending_up_rounded, label: 'Leads', path: '/sales/leads'),
        _NavItem(icon: Icons.people_outline, activeIcon: Icons.people_alt_rounded, label: 'Customers', path: '/customers'),
        _NavItem(icon: Icons.access_time_outlined, activeIcon: Icons.access_time_rounded, label: 'Attendance', path: '/attendance'),
        _NavItem(icon: Icons.star_outline_rounded, activeIcon: Icons.star_rounded, label: 'Feedback', path: '/feedback'),
        _NavItem(icon: Icons.menu_rounded, activeIcon: Icons.menu_rounded, label: 'More', path: ''),
      ];
    default:
      return const [
        _NavItem(icon: Icons.dashboard_outlined, activeIcon: Icons.dashboard_rounded, label: 'Dashboard', path: '/dashboard/admin'),
        _NavItem(icon: Icons.people_outline, activeIcon: Icons.people_alt_rounded, label: 'Customers', path: '/customers'),
        _NavItem(icon: Icons.build_outlined, activeIcon: Icons.build_circle_rounded, label: 'Tickets', path: '/service/tickets'),
        _NavItem(icon: Icons.bar_chart_outlined, activeIcon: Icons.bar_chart_rounded, label: 'Sales', path: '/sales/leads'),
        _NavItem(icon: Icons.menu_rounded, activeIcon: Icons.menu_rounded, label: 'More', path: ''),
      ];
  }
}

// ─── Role → More menu items ────────────────────────────────────
List<Map<String, dynamic>> _moreItemsForRole(String role) {
  final all = <Map<String, dynamic>>[
    {'icon': Icons.access_time_rounded,       'label': 'Attendance', 'path': '/attendance',       'color': Colors.blue},
    {'icon': Icons.receipt_long_rounded,      'label': 'Billing',    'path': '/billing',           'color': Colors.green},
    {'icon': Icons.flag_rounded,              'label': 'Targets',    'path': '/targets',           'color': Colors.orange},
    {'icon': Icons.star_rounded,              'label': 'Feedback',   'path': '/feedback',          'color': Colors.purple},
    {'icon': Icons.location_on_rounded,       'label': 'Tracking',   'path': '/tracking',          'color': Colors.red},
    {'icon': Icons.add_shopping_cart_rounded, 'label': 'New Sale',   'path': '/sales/entry',       'color': Colors.teal},
    {'icon': Icons.account_tree_rounded,      'label': 'Branch',     'path': '/dashboard/branch',  'color': Colors.indigo},
    {'icon': Icons.build_circle_rounded,      'label': 'Tickets',    'path': '/service/tickets',   'color': Colors.brown},
    {'icon': Icons.trending_up_rounded,       'label': 'Leads',      'path': '/sales/leads',       'color': Colors.cyan},
    {'icon': Icons.dashboard_rounded,         'label': 'Dashboard',  'path': '/dashboard/admin',   'color': Colors.blueGrey},
    {'icon': Icons.manage_accounts_rounded,   'label': 'Employees',  'path': '/employees',         'color': Color(0xFF8E44AD)},
  ];

  switch (role) {
    case 'super_admin':
      return all; // Super Admin sees everything including Employees
    case 'branch_manager':
      return all.where((i) => ['/attendance', '/billing', '/targets', '/feedback', '/tracking', '/sales/entry', '/employees'].contains(i['path'])).toList();
    case 'sales_head':
    case 'sales_person':
      return all.where((i) => ['/attendance', '/sales/entry', '/feedback', '/tracking'].contains(i['path'])).toList();
    case 'service_head':
    case 'engineer':
      return all.where((i) => ['/attendance', '/feedback', '/tracking', '/service/tickets'].contains(i['path'])).toList();
    case 'accounts':
      return all.where((i) => ['/billing', '/attendance', '/targets'].contains(i['path'])).toList();
    case 'telecaller':
      return all.where((i) => ['/attendance', '/feedback', '/sales/leads'].contains(i['path'])).toList();
    default:
      return all.take(6).toList();
  }
}

// ─── Main Shell ───────────────────────────────────────────────
class MainShell extends ConsumerStatefulWidget {
  final Widget child;
  const MainShell({super.key, required this.child});

  @override
  ConsumerState<MainShell> createState() => _MainShellState();
}

class _MainShellState extends ConsumerState<MainShell> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);
    final role = user?.role ?? 'super_admin';
    final navItems = _navForRole(role);

    return Scaffold(
      body: widget.child,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppColors.white,
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF1A1C1C).withOpacity(0.06),
              offset: const Offset(0, -8),
              blurRadius: 24,
            )
          ],
        ),
        child: SafeArea(
          child: SizedBox(
            height: 60,
            child: Row(
              children: List.generate(navItems.length, (i) {
                final item = navItems[i];
                final selected = i == _selectedIndex;
                return Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () {
                      if (item.path.isEmpty) {
                        _openMore(role);
                        return;
                      }
                      setState(() => _selectedIndex = i);
                      context.go(item.path);
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      curve: Curves.easeOutCubic,
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // Active pill indicator
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            width: selected ? 36 : 24,
                            height: selected ? 28 : 24,
                            decoration: BoxDecoration(
                              color: selected
                                  ? AppColors.primary.withOpacity(0.1)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(9999),
                            ),
                            child: Center(
                              child: Icon(
                                selected ? item.activeIcon : item.icon,
                                size: 20,
                                color: selected
                                    ? AppColors.primary
                                    : AppColors.textMuted,
                              ),
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            item.label,
                            style: GoogleFonts.inter(
                              fontSize: 10,
                              fontWeight: selected
                                  ? FontWeight.w700
                                  : FontWeight.w400,
                              color: selected
                                  ? AppColors.primary
                                  : AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }

  void _openMore(String role) {
    final user = ref.read(currentUserProvider);
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => _MoreMenu(
        user: user,
        moreItems: _moreItemsForRole(role),
        onNavigate: (path) {
          Navigator.pop(context);
          context.go(path);
        },
        onLogout: () {
          Navigator.pop(context);
          _confirmLogout();
        },
      ),
    );
  }

  void _confirmLogout() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () { Navigator.pop(context); ref.read(authProvider.notifier).logout(); },
            child: const Text('Logout', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}

// ─── More Menu ────────────────────────────────────────────────
class _MoreMenu extends StatelessWidget {
  final dynamic user;
  final List<Map<String, dynamic>> moreItems;
  final void Function(String path) onNavigate;
  final VoidCallback onLogout;
  const _MoreMenu({required this.user, required this.moreItems, required this.onNavigate, required this.onLogout});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2))),
            const SizedBox(height: 16),
            // Profile header
            Row(children: [
              Container(
                width: 52, height: 52,
                decoration: const BoxDecoration(
                  gradient: AppGradients.primary,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    (user?.name ?? 'U').substring(0, 1).toUpperCase(),
                    style: GoogleFonts.manrope(
                        color: Colors.white, fontSize: 20,
                        fontWeight: FontWeight.w800),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(user?.name ?? 'User',
                        style: GoogleFonts.manrope(
                            fontWeight: FontWeight.w700, fontSize: 16,
                            color: AppColors.textPrimary)),
                    const SizedBox(height: 2),
                    Text(_roleLabel(user?.role ?? ''),
                        style: GoogleFonts.inter(
                            color: AppColors.primary, fontSize: 12,
                            fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
              GestureDetector(
                onTap: () => onNavigate('/profile'),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceHigh,
                    borderRadius: BorderRadius.circular(9999),
                  ),
                  child: Text('Profile',
                      style: GoogleFonts.inter(
                          fontSize: 12, fontWeight: FontWeight.w600,
                          color: AppColors.primary)),
                ),
              ),
            ]),
            const Divider(),
            // Menu items grid
            if (moreItems.isNotEmpty) ...[
              const SizedBox(height: 8),
              GridView.count(
                crossAxisCount: 4, shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                childAspectRatio: 0.85, mainAxisSpacing: 8, crossAxisSpacing: 8,
                children: moreItems.map((item) {
                  final color = item['color'] as Color;
                  return InkWell(
                    onTap: () => onNavigate(item['path'] as String),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppColors.surfaceLow,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 40, height: 40,
                            decoration: BoxDecoration(
                              color: color.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(item['icon'] as IconData, color: color, size: 22),
                          ),
                          const SizedBox(height: 6),
                          Text(item['label'] as String,
                            style: GoogleFonts.inter(
                                fontSize: 10, color: AppColors.textSecondary,
                                fontWeight: FontWeight.w600),
                            textAlign: TextAlign.center, maxLines: 2),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 8),
            ],
            const Divider(),
            // Logout
            GestureDetector(
              onTap: onLogout,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: AppColors.error.withOpacity(0.06),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.error.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.logout_rounded, color: AppColors.error, size: 18),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('Logout',
                          style: GoogleFonts.manrope(
                              color: AppColors.error, fontWeight: FontWeight.w700,
                              fontSize: 14)),
                      Text(user?.email ?? '',
                          style: GoogleFonts.inter(
                              color: AppColors.textMuted, fontSize: 11)),
                    ]),
                  ),
                  const Icon(Icons.chevron_right_rounded,
                      color: AppColors.error, size: 18),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _roleLabel(String role) {
    const map = {
      'super_admin': 'Super Admin', 'branch_manager': 'Branch Manager',
      'sales_head': 'Sales Head', 'sales_person': 'Sales Person',
      'service_head': 'Service Head', 'engineer': 'Engineer',
      'accounts': 'Accounts', 'telecaller': 'Telecaller',
    };
    return map[role] ?? role;
  }
}

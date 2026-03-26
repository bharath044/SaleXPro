import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_theme.dart';

// ── Dummy complaint data ──────────────────────────────────────
class _Complaint {
  final String caseId;
  final String type;
  final String district;
  final String assignedTo;
  final String status;
  final String date;
  final String description;
  final int rating;

  const _Complaint({
    required this.caseId,
    required this.type,
    required this.district,
    required this.assignedTo,
    required this.status,
    required this.date,
    required this.description,
    this.rating = 0,
  });
}

const _demoComplaints = [
  _Complaint(
    caseId: 'SRV2026031-4521',
    type: 'Network / Internet Problem',
    district: 'Chennai Central',
    assignedTo: 'Rajesh Kumar',
    status: 'In Progress',
    date: '25 Mar 2026',
    description: 'Internet connection dropping every 2 hours.',
  ),
  _Complaint(
    caseId: 'SRV2026028-3310',
    type: 'Product Not Working',
    district: 'Chennai Central',
    assignedTo: 'Priya Nair',
    status: 'Resolved',
    date: '20 Mar 2026',
    description: 'RO water purifier stopped working suddenly.',
    rating: 4,
  ),
  _Complaint(
    caseId: 'SRV2026015-2201',
    type: 'Installation Issue',
    district: 'Chennai Central',
    assignedTo: 'Rajesh Kumar',
    status: 'Closed',
    date: '10 Mar 2026',
    description: 'CCTV camera installation pending for 2nd floor.',
    rating: 5,
  ),
];

Color _statusColor(String status) {
  switch (status) {
    case 'In Progress': return const Color(0xFFF39C12);
    case 'Resolved':    return const Color(0xFF48AB4D);
    case 'Closed':      return AppColors.textMuted;
    case 'Open':        return AppColors.error;
    default:            return AppColors.primary;
  }
}

IconData _statusIcon(String status) {
  switch (status) {
    case 'In Progress': return Icons.autorenew_rounded;
    case 'Resolved':    return Icons.check_circle_rounded;
    case 'Closed':      return Icons.lock_rounded;
    case 'Open':        return Icons.error_rounded;
    default:            return Icons.circle_outlined;
  }
}

class CustomerHomeScreen extends ConsumerStatefulWidget {
  const CustomerHomeScreen({super.key});

  @override
  ConsumerState<CustomerHomeScreen> createState() => _CustomerHomeScreenState();
}

class _CustomerHomeScreenState extends ConsumerState<CustomerHomeScreen> {
  String _filterStatus = 'All';
  final _filters = ['All', 'Open', 'In Progress', 'Resolved', 'Closed'];

  List<_Complaint> get _filtered => _filterStatus == 'All'
      ? _demoComplaints
      : _demoComplaints.where((c) => c.status == _filterStatus).toList();

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Logout?', style: GoogleFonts.manrope(fontWeight: FontWeight.w800)),
        content: Text('Are you sure you want to logout?',
            style: GoogleFonts.inter(color: AppColors.textSecondary)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Cancel', style: GoogleFonts.inter(color: AppColors.textMuted)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              context.go('/login');
            },
            child: Text('Logout',
                style: GoogleFonts.inter(
                    color: AppColors.error, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final open = _demoComplaints.where((c) => c.status == 'Open' || c.status == 'In Progress').length;
    final resolved = _demoComplaints.where((c) => c.status == 'Resolved' || c.status == 'Closed').length;

    return Scaffold(
      backgroundColor: AppColors.background,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.go('/customer/raise'),
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: Text('Raise Complaint',
            style: GoogleFonts.manrope(
                color: Colors.white, fontWeight: FontWeight.w700)),
        shape: const StadiumBorder(),
      ),
      body: Column(
        children: [
          // Header
          Container(
            decoration: const BoxDecoration(gradient: AppGradients.primary),
            padding: EdgeInsets.fromLTRB(
                20, MediaQuery.of(context).padding.top + 16, 20, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 46, height: 46,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(Icons.headset_mic_rounded,
                          color: Colors.white, size: 24),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Customer Portal',
                              style: GoogleFonts.manrope(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800)),
                          Text('Track your complaints',
                              style: GoogleFonts.inter(
                                  color: Colors.white.withOpacity(0.7),
                                  fontSize: 12)),
                        ],
                      ),
                    ),
                    GestureDetector(
                      onTap: _showLogoutDialog,
                      child: Container(
                        width: 40, height: 40,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.logout_rounded,
                            color: Colors.white, size: 18),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                // Stat chips
                Row(
                  children: [
                    _StatChip(
                      label: 'Total',
                      value: '${_demoComplaints.length}',
                      icon: Icons.list_alt_rounded,
                    ),
                    const SizedBox(width: 10),
                    _StatChip(
                      label: 'Active',
                      value: '$open',
                      icon: Icons.autorenew_rounded,
                      color: const Color(0xFFF39C12),
                    ),
                    const SizedBox(width: 10),
                    _StatChip(
                      label: 'Resolved',
                      value: '$resolved',
                      icon: Icons.check_circle_rounded,
                      color: const Color(0xFF48AB4D),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Filter chips
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _filters
                    .map((f) => GestureDetector(
                          onTap: () => setState(() => _filterStatus = f),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            margin: const EdgeInsets.only(right: 8),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 8),
                            decoration: BoxDecoration(
                              color: _filterStatus == f
                                  ? AppColors.primary
                                  : AppColors.surfaceLow,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(f,
                                style: GoogleFonts.inter(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: _filterStatus == f
                                        ? Colors.white
                                        : AppColors.textSecondary)),
                          ),
                        ))
                    .toList(),
              ),
            ),
          ),

          // List
          Expanded(
            child: _filtered.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.inbox_rounded,
                            size: 64, color: AppColors.surfaceHigh),
                        const SizedBox(height: 16),
                        Text('No complaints found',
                            style: GoogleFonts.manrope(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textMuted)),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding:
                        const EdgeInsets.fromLTRB(16, 16, 16, 100),
                    itemCount: _filtered.length,
                    itemBuilder: (context, i) =>
                        _ComplaintCard(complaint: _filtered[i]),
                  ),
          ),
        ],
      ),
    );
  }
}

// ── Stat chip widget ──────────────────────────────────────────
class _StatChip extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _StatChip({
    required this.label,
    required this.value,
    required this.icon,
    this.color = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.12),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 18),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(value,
                    style: GoogleFonts.manrope(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w800)),
                Text(label,
                    style: GoogleFonts.inter(
                        color: Colors.white.withOpacity(0.7),
                        fontSize: 10)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ── Complaint card ──────────────────────────────────────────
class _ComplaintCard extends StatelessWidget {
  final _Complaint complaint;
  const _ComplaintCard({required this.complaint});

  @override
  Widget build(BuildContext context) {
    final statusColor = _statusColor(complaint.status);
    final statusIcon = _statusIcon(complaint.status);

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: AppShadows.card,
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header row
            Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(complaint.caseId,
                      style: GoogleFonts.manrope(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                          letterSpacing: 0.5)),
                ),
                const Spacer(),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(statusIcon, color: statusColor, size: 12),
                      const SizedBox(width: 4),
                      Text(complaint.status,
                          style: GoogleFonts.inter(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: statusColor)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Type
            Text(complaint.type,
                style: GoogleFonts.manrope(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary)),
            const SizedBox(height: 4),
            Text(complaint.description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.inter(
                    fontSize: 12, color: AppColors.textMuted)),

            const SizedBox(height: 14),
            const Divider(height: 1),
            const SizedBox(height: 12),

            // Info row
            Row(
              children: [
                _MiniInfo(
                    icon: Icons.map_outlined,
                    text: complaint.district),
                const SizedBox(width: 16),
                _MiniInfo(
                    icon: Icons.person_outline_rounded,
                    text: complaint.assignedTo),
                const Spacer(),
                _MiniInfo(
                    icon: Icons.calendar_today_outlined,
                    text: complaint.date),
              ],
            ),

            // Rating (if resolved/closed)
            if (complaint.rating > 0) ...[
              const SizedBox(height: 12),
              const Divider(height: 1),
              const SizedBox(height: 10),
              Row(
                children: [
                  Text('Your Rating: ',
                      style: GoogleFonts.inter(
                          fontSize: 12, color: AppColors.textMuted)),
                  ...List.generate(
                    5,
                    (i) => Icon(
                      i < complaint.rating
                          ? Icons.star_rounded
                          : Icons.star_outline_rounded,
                      color: const Color(0xFFF39C12),
                      size: 16,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _MiniInfo extends StatelessWidget {
  final IconData icon;
  final String text;
  const _MiniInfo({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: AppColors.textMuted),
        const SizedBox(width: 4),
        Text(text,
            style: GoogleFonts.inter(
                fontSize: 11,
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w600)),
      ],
    );
  }
}

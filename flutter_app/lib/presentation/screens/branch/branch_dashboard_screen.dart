import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_theme.dart';

class BranchDashboardScreen extends ConsumerStatefulWidget {
  const BranchDashboardScreen({super.key});

  @override
  ConsumerState<BranchDashboardScreen> createState() =>
      _BranchDashboardScreenState();
}

class _BranchDashboardScreenState extends ConsumerState<BranchDashboardScreen> {
  final Map<String, bool> _expandedBranches = {};

  final List<Map<String, dynamic>> _branches = [
    {
      'name': 'HQ Chennai',
      'city': 'Chennai',
      'manager': 'Sanjay Kumar',
      'revenue': 500000,
      'tickets': 125,
      'employees': 15,
      'location': 'MG Road, Chennai',
      'phone': '9876543210',
      'status': 'Active'
    },
    {
      'name': 'Madurai',
      'city': 'Madurai',
      'manager': 'Priya Singh',
      'revenue': 300000,
      'tickets': 75,
      'employees': 8,
      'location': 'High Road, Madurai',
      'phone': '9876543211',
      'status': 'Active'
    },
    {
      'name': 'Coimbatore',
      'city': 'Coimbatore',
      'manager': 'Vikram Patel',
      'revenue': 250000,
      'tickets': 60,
      'employees': 7,
      'location': 'Cross Cut Road, Coimbatore',
      'phone': '9876543212',
      'status': 'Active'
    },
    {
      'name': 'Trichy',
      'city': 'Trichy',
      'manager': 'Karan Singh',
      'revenue': 200000,
      'tickets': 50,
      'employees': 6,
      'location': 'Fort Road, Trichy',
      'phone': '9876543213',
      'status': 'Active'
    },
  ];

  @override
  void initState() {
    super.initState();
    for (var branch in _branches) {
      _expandedBranches[branch['name']] = false;
    }
  }

  double get _totalRevenue {
    return _branches.fold<double>(0, (sum, branch) => sum + (branch['revenue'] as int));
  }

  int get _totalCustomers {
    return _branches.fold<int>(0, (sum, branch) => sum + ((branch['tickets'] as int) * 2));
  }

  int get _totalTickets {
    return _branches.fold<int>(0, (sum, branch) => sum + (branch['tickets'] as int));
  }

  int get _totalEmployees {
    return _branches.fold<int>(0, (sum, branch) => sum + (branch['employees'] as int));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: null,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Gradient Header
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.primary, AppColors.primaryLight],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              padding: const EdgeInsets.fromLTRB(24, 40, 24, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Branch Dashboard',
                    style: GoogleFonts.manrope(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Multi-location Operations',
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      color: Colors.white70,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 32, 24, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Summary Stats Row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _summaryMetric('Branches', '${_branches.length}'),
                      _summaryMetric('Staff', '$_totalEmployees'),
                      _summaryMetric('Active', '${_branches.length}'),
                    ],
                  ),
                  const SizedBox(height: 32),

                  // Branches List
                  Text(
                    'All Branches',
                    style: GoogleFonts.manrope(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ...List.generate(_branches.length, (index) {
                    final branch = _branches[index];
                    final isExpanded = _expandedBranches[branch['name']] ?? false;

                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          _expandedBranches[branch['name']] = !isExpanded;
                        });
                      },
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 16),
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: AppShadows.card,
                        ),
                        child: Column(
                          children: [
                            Padding(
                              padding: const EdgeInsets.all(20),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            branch['name'],
                                            style: GoogleFonts.manrope(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w700,
                                              color: AppColors.primary,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            branch['city'],
                                            style: GoogleFonts.inter(
                                              fontSize: 12,
                                              color: AppColors.textSecondary,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ],
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 5,
                                        ),
                                        decoration: BoxDecoration(
                                          color:
                                              AppColors.success.withOpacity(0.1),
                                          borderRadius:
                                              BorderRadius.circular(6),
                                        ),
                                        child: Text(
                                          branch['status'],
                                          style: GoogleFonts.inter(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.success,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 16),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      _branchStat(
                                        'Revenue',
                                        '₹${(branch['revenue'] / 100000).toStringAsFixed(1)}L',
                                      ),
                                      _branchStat(
                                        'Tickets',
                                        '${branch['tickets']}',
                                      ),
                                      _branchStat(
                                        'Staff',
                                        '${branch['employees']}',
                                      ),
                                    ],
                                  ),
                                  if (isExpanded) ...[
                                    const SizedBox(height: 16),
                                    Container(
                                      height: 1,
                                      color: AppColors.surfaceHigh,
                                    ),
                                    const SizedBox(height: 16),
                                    _detailRow(Icons.person, 'Manager',
                                        branch['manager']),
                                    const SizedBox(height: 12),
                                    _detailRow(Icons.location_on, 'Location',
                                        branch['location']),
                                    const SizedBox(height: 12),
                                    _detailRow(Icons.phone, 'Phone',
                                        branch['phone']),
                                  ],
                                  const SizedBox(height: 8),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      Icon(
                                        isExpanded
                                            ? Icons.expand_less
                                            : Icons.expand_more,
                                        color: AppColors.textSecondary,
                                        size: 20,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _summaryMetric(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: GoogleFonts.manrope(
            fontSize: 28,
            fontWeight: FontWeight.w700,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 12,
            color: AppColors.textSecondary,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _branchStat(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: GoogleFonts.manrope(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 11,
            color: AppColors.textSecondary,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _detailRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, color: AppColors.primary, size: 18),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: GoogleFonts.inter(
                fontSize: 11,
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              value,
              style: GoogleFonts.inter(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

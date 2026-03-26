import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_theme.dart';

class TargetsScreen extends ConsumerWidget {
  const TargetsScreen({super.key});

  final List<Map<String, dynamic>> dummyTargets = const [
    {
      'type': 'Revenue',
      'period': 'March 2026',
      'target': 500000,
      'achieved': 420000,
      'category': 'Chennai Branch'
    },
    {
      'type': 'Service Tickets',
      'period': 'March 2026',
      'target': 200,
      'achieved': 185,
      'category': 'Chennai Branch'
    },
    {
      'type': 'Orders',
      'period': 'March 2026',
      'target': 150,
      'achieved': 125,
      'category': 'Sales Team'
    },
    {
      'type': 'Revenue',
      'period': 'March 2026',
      'target': 300000,
      'achieved': 250000,
      'category': 'Madurai Branch'
    },
  ];

  final List<Map<String, dynamic>> dummyLeaderboard = const [
    {
      'rank': 1,
      'name': 'Arun Nair',
      'achievement': '95%',
      'role': 'Service Engineer',
      'city': 'Chennai'
    },
    {
      'rank': 2,
      'name': 'Divya Singh',
      'achievement': '92%',
      'role': 'Sales Executive',
      'city': 'Madurai'
    },
    {
      'rank': 3,
      'name': 'Sanjay Kumar',
      'achievement': '88%',
      'role': 'Sales Executive',
      'city': 'Coimbatore'
    },
    {
      'rank': 4,
      'name': 'Vikram Patel',
      'achievement': '85%',
      'role': 'Service Engineer',
      'city': 'Trichy'
    },
    {
      'rank': 5,
      'name': 'Priya Singh',
      'achievement': '82%',
      'role': 'Sales Manager',
      'city': 'Chennai'
    },
  ];

  Color _getProgressColor(double percentage) {
    if (percentage >= 80) return AppColors.success;
    if (percentage >= 50) return AppColors.warning;
    return AppColors.error;
  }

  double _getPercentage(int achieved, int target) {
    return (achieved / target) * 100;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
              child: Text(
                'Performance Dashboard',
                style: GoogleFonts.manrope(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 32, 24, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // KPI Progress Section
                  Text(
                    'Target Progress',
                    style: GoogleFonts.manrope(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ...dummyTargets.map((target) {
                    final percentage =
                        _getPercentage(target['achieved'], target['target']);
                    final color = _getProgressColor(percentage);

                    return Container(
                      margin: const EdgeInsets.only(bottom: 16),
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: AppShadows.card,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    target['type'],
                                    style: GoogleFonts.manrope(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    target['category'],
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
                                  color: color.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  '${percentage.toStringAsFixed(0)}%',
                                  style: GoogleFonts.manrope(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: color,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              minHeight: 6,
                              value: (percentage / 100).clamp(0.0, 1.0),
                              backgroundColor: AppColors.surfaceHigh,
                              valueColor: AlwaysStoppedAnimation<Color>(color),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                '${target['achieved']} / ${target['target']}',
                                style: GoogleFonts.inter(
                                  fontSize: 12,
                                  color: AppColors.textSecondary,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              Text(
                                target['period'],
                                style: GoogleFonts.inter(
                                  fontSize: 12,
                                  color: AppColors.textSecondary,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                  const SizedBox(height: 32),

                  // Leaderboard Section
                  Text(
                    'Top Performers',
                    style: GoogleFonts.manrope(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ...dummyLeaderboard.map((performer) {
                    final isBronze = performer['rank'] == 3;
                    final isSilver = performer['rank'] == 2;
                    final isGold = performer['rank'] == 1;

                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: AppShadows.card,
                        border: isGold
                            ? Border.all(
                                color: const Color(0xFFFFD700),
                                width: 2,
                              )
                            : null,
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: isGold
                                  ? const Color(0xFFFFD700).withOpacity(0.2)
                                  : isSilver
                                      ? const Color(0xFFC0C0C0)
                                          .withOpacity(0.2)
                                      : isBronze
                                          ? const Color(0xFFCD7F32)
                                              .withOpacity(0.2)
                                          : AppColors.primaryFixed,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Center(
                              child: Text(
                                '${performer['rank']}',
                                style: GoogleFonts.manrope(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: isGold
                                      ? const Color(0xFFFFD700)
                                      : isSilver
                                          ? const Color(0xFFC0C0C0)
                                          : isBronze
                                              ? const Color(0xFFCD7F32)
                                              : AppColors.primary,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  performer['name'],
                                  style: GoogleFonts.manrope(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${performer['role']} • ${performer['city']}',
                                  style: GoogleFonts.inter(
                                    fontSize: 11,
                                    color: AppColors.textSecondary,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.success.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              performer['achievement'],
                              style: GoogleFonts.manrope(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppColors.success,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_theme.dart';

class CustomersListScreen extends ConsumerStatefulWidget {
  const CustomersListScreen({super.key});
  @override
  ConsumerState<CustomersListScreen> createState() => _State();
}

class _State extends ConsumerState<CustomersListScreen> {
  String _search = '';
  String _filter = 'All';

  final _customers = [
    {
      'id': 1,
      'name': 'Ravi Kumar',
      'phone': '9876543210',
      'email': 'ravi@example.com',
      'city': 'Chennai',
      'type': 'Retail',
      'status': 'Active',
      'orders': 3
    },
    {
      'id': 2,
      'name': 'Priya Sharma',
      'phone': '9845671234',
      'email': 'priya@example.com',
      'city': 'Madurai',
      'type': 'Wholesale',
      'status': 'Active',
      'orders': 7
    },
    {
      'id': 3,
      'name': 'Arun Raj',
      'phone': '9765432109',
      'email': 'arun@example.com',
      'city': 'Coimbatore',
      'type': 'ISP',
      'status': 'Active',
      'orders': 1
    },
    {
      'id': 4,
      'name': 'Meena Devi',
      'phone': '9654321098',
      'email': 'meena@example.com',
      'city': 'Chennai',
      'type': 'Retail',
      'status': 'Inactive',
      'orders': 0
    },
    {
      'id': 5,
      'name': 'Suresh Babu',
      'phone': '9543210987',
      'email': 'suresh@example.com',
      'city': 'Trichy',
      'type': 'Corporate',
      'status': 'Active',
      'orders': 12
    },
    {
      'id': 6,
      'name': 'Kavitha M',
      'phone': '9432109876',
      'email': 'kavitha@example.com',
      'city': 'Madurai',
      'type': 'Retail',
      'status': 'Active',
      'orders': 2
    },
  ];

  final _typeColors = <String, Color>{
    'Retail': const Color(0xFF4C56AF),
    'Wholesale': const Color(0xFF48AB4D),
    'Corporate': const Color(0xFF8690EE),
    'ISP': const Color(0xFFF39C12),
  };

  @override
  Widget build(BuildContext context) {
    final filtered = _customers.where((c) {
      final matchS = (c['name'] as String)
              .toLowerCase()
              .contains(_search.toLowerCase()) ||
          (c['phone'] as String).contains(_search);
      final matchF = _filter == 'All' || c['type'] == _filter;
      return matchS && matchF;
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: null,
      floatingActionButton: FloatingActionButton(
        onPressed: () {},
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: Column(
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
            padding: const EdgeInsets.fromLTRB(24, 40, 24, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Customer Intelligence',
                  style: GoogleFonts.manrope(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Manage & track customer relationships',
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    color: Colors.white70,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                const SizedBox(height: 16),
                // Search bar
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: TextField(
                    onChanged: (v) => setState(() => _search = v),
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      color: AppColors.textPrimary,
                    ),
                    decoration: InputDecoration(
                      hintText: 'Search name or phone...',
                      hintStyle: GoogleFonts.inter(
                        fontSize: 14,
                        color: AppColors.textMuted,
                      ),
                      prefixIcon: Icon(
                        Icons.search,
                        color: AppColors.textSecondary,
                        size: 20,
                      ),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Filter Chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: Row(
              children: ['All', 'Retail', 'Wholesale', 'Corporate', 'ISP']
                  .map((f) {
                final sel = _filter == f;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(f),
                    selected: sel,
                    onSelected: (_) => setState(() => _filter = f),
                    backgroundColor: AppColors.white,
                    selectedColor: AppColors.primaryFixed,
                    side: BorderSide(
                      color: sel ? AppColors.primary : AppColors.surfaceHigh,
                      width: 1,
                    ),
                    labelStyle: GoogleFonts.inter(
                      fontSize: 12,
                      color: sel ? AppColors.primary : AppColors.textSecondary,
                      fontWeight: sel ? FontWeight.w600 : FontWeight.w500,
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Text(
              '${filtered.length} customers',
              style: GoogleFonts.inter(
                fontSize: 12,
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              itemCount: filtered.length,
              itemBuilder: (_, i) {
                final c = filtered[i];
                final tc = _typeColors[c['type']] ?? AppColors.textSecondary;
                final isActive = c['status'] == 'Active';
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: AppShadows.card,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 24,
                          backgroundColor: tc.withOpacity(0.15),
                          child: Text(
                            (c['name'] as String)[0],
                            style: GoogleFonts.manrope(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: tc,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                c['name'] as String,
                                style: GoogleFonts.inter(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: tc.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  c['type'] as String,
                                  style: GoogleFonts.inter(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                    color: tc,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  Icon(
                                    Icons.phone_rounded,
                                    size: 12,
                                    color: AppColors.textMuted,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    c['phone'] as String,
                                    style: GoogleFonts.inter(
                                      fontSize: 11,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Icon(
                                    Icons.email_rounded,
                                    size: 12,
                                    color: AppColors.textMuted,
                                  ),
                                  const SizedBox(width: 4),
                                  Expanded(
                                    child: Text(
                                      c['email'] as String,
                                      style: GoogleFonts.inter(
                                        fontSize: 11,
                                        color: AppColors.textSecondary,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Icon(
                              Icons.phone_in_talk_rounded,
                              size: 18,
                              color: AppColors.primary,
                            ),
                            const SizedBox(height: 8),
                            Icon(
                              Icons.mail_outline_rounded,
                              size: 18,
                              color: AppColors.primary,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

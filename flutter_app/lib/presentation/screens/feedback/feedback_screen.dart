import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_theme.dart';

class FeedbackScreen extends ConsumerStatefulWidget {
  const FeedbackScreen({super.key});

  @override
  ConsumerState<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends ConsumerState<FeedbackScreen> {
  String _selectedRating = 'All';
  final TextEditingController _commentsController = TextEditingController();

  final List<Map<String, dynamic>> _dummyFeedbacks = [
    {
      'customer': 'Raj Kumar',
      'rating': 5,
      'comment': 'Excellent service! Very professional and timely.',
      'serviceType': 'AC Installation',
      'date': '2 days ago',
      'engineer': 'Arun Nair'
    },
    {
      'customer': 'Priya Singh',
      'rating': 4,
      'comment': 'Good work. Could have been faster.',
      'serviceType': 'Plumbing',
      'date': '3 days ago',
      'engineer': 'Vikram Patel'
    },
    {
      'customer': 'Ananya Desai',
      'rating': 5,
      'comment': 'Outstanding! Problem solved immediately.',
      'serviceType': 'Electrical',
      'date': '5 days ago',
      'engineer': 'Arun Nair'
    },
    {
      'customer': 'Sanjay Mehta',
      'rating': 3,
      'comment': 'Average service. Need improvement.',
      'serviceType': 'Maintenance',
      'date': '1 week ago',
      'engineer': 'Karan Singh'
    },
    {
      'customer': 'Neha Gupta',
      'rating': 4,
      'comment': 'Good quality work and friendly staff.',
      'serviceType': 'Repair',
      'date': '1 week ago',
      'engineer': 'Vikram Patel'
    },
  ];

  List<Map<String, dynamic>> get _filteredFeedbacks {
    if (_selectedRating == 'All') return _dummyFeedbacks;
    if (_selectedRating == 'Low') {
      return _dummyFeedbacks.where((f) => f['rating'] <= 2).toList();
    }
    int rating = int.parse(_selectedRating[0]);
    return _dummyFeedbacks.where((f) => f['rating'] == rating).toList();
  }

  double get _averageRating {
    if (_dummyFeedbacks.isEmpty) return 0;
    double sum =
        _dummyFeedbacks.fold(0, (prev, feedback) => prev + feedback['rating']);
    return sum / _dummyFeedbacks.length;
  }

  @override
  void dispose() {
    _commentsController.dispose();
    super.dispose();
  }

  Widget _buildStarRating(int rating, {double size = 20}) {
    return Row(
      children: List.generate(
        5,
        (i) => Icon(
          Icons.star,
          color: i < rating ? Colors.amber : Colors.grey[300],
          size: size,
        ),
      ),
    );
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
            // Gradient Header with Rating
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
                    'Service Feedback',
                    style: GoogleFonts.manrope(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Overall Rating',
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              color: Colors.white70,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            _averageRating.toStringAsFixed(1),
                            style: GoogleFonts.manrope(
                              fontSize: 48,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          _buildStarRating(
                              _averageRating.toInt(),
                              size: 24),
                          const SizedBox(height: 8),
                          Text(
                            '${_dummyFeedbacks.length} ratings',
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              color: Colors.white70,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 32, 24, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Filter Chips
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: ['All', '5', '4', '3', 'Low']
                          .map((filter) {
                        final sel = _selectedRating == filter;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: FilterChip(
                            label: Text(filter == 'Low' ? '≤2★' : '$filter★'),
                            selected: sel,
                            onSelected: (selected) {
                              setState(() => _selectedRating = filter);
                            },
                            backgroundColor: AppColors.white,
                            selectedColor: AppColors.primaryFixed,
                            side: BorderSide(
                              color: sel ? AppColors.primary : AppColors.surfaceHigh,
                              width: 1,
                            ),
                            labelStyle: GoogleFonts.inter(
                              fontSize: 12,
                              color: sel
                                  ? AppColors.primary
                                  : AppColors.textSecondary,
                              fontWeight:
                                  sel ? FontWeight.w600 : FontWeight.w500,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Feedback List
                  ..._filteredFeedbacks.map((feedback) {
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
                              Text(
                                feedback['customer'],
                                style: GoogleFonts.manrope(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.primary,
                                ),
                              ),
                              _buildStarRating(feedback['rating'],
                                  size: 18),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(
                            feedback['comment'],
                            style: GoogleFonts.inter(
                              fontSize: 13,
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Container(
                            height: 1,
                            color: AppColors.surfaceHigh,
                          ),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    feedback['serviceType'],
                                    style: GoogleFonts.inter(
                                      fontSize: 11,
                                      color: AppColors.textSecondary,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'By ${feedback['engineer']}',
                                    style: GoogleFonts.inter(
                                      fontSize: 11,
                                      color: AppColors.textSecondary,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                              Text(
                                feedback['date'],
                                style: GoogleFonts.inter(
                                  fontSize: 11,
                                  color: AppColors.textMuted,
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

                  // Feedback Form
                  Text(
                    'Share Your Feedback',
                    style: GoogleFonts.manrope(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: AppShadows.card,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TextField(
                          controller: _commentsController,
                          minLines: 4,
                          maxLines: 6,
                          style: GoogleFonts.inter(
                            fontSize: 13,
                            color: AppColors.textPrimary,
                          ),
                          decoration: InputDecoration(
                            hintText: 'Share your experience...',
                            hintStyle: GoogleFonts.inter(
                              fontSize: 13,
                              color: AppColors.textMuted,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                color: AppColors.surfaceHigh,
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                color: AppColors.surfaceHigh,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                color: AppColors.primary,
                                width: 2,
                              ),
                            ),
                            filled: true,
                            fillColor: AppColors.background,
                          ),
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 24,
                              vertical: 14,
                            ),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  AppColors.primary,
                                  AppColors.primaryLight,
                                ],
                              ),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Center(
                              child: Text(
                                'Submit Feedback',
                                style: GoogleFonts.inter(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

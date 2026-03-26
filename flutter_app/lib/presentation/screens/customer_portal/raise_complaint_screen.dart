import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_theme.dart';

// ── Dummy district/branch data ────────────────────────────────
class _District {
  final String id;
  final String name;
  final List<_ServicePerson> persons;
  const _District(this.id, this.name, this.persons);
}

class _ServicePerson {
  final String id;
  final String name;
  final String role;
  final String phone;
  const _ServicePerson(this.id, this.name, this.role, this.phone);
}

const _districts = [
  _District('D001', 'Chennai Central', [
    _ServicePerson('E001', 'Rajesh Kumar', 'Service Engineer', '98765 43210'),
    _ServicePerson('E002', 'Priya Nair', 'Service Head', '98765 11111'),
  ]),
  _District('D002', 'Chennai South', [
    _ServicePerson('E003', 'Arun Selvam', 'Service Engineer', '98765 22222'),
    _ServicePerson('E004', 'Deepa Rajan', 'Service Head', '98765 33333'),
  ]),
  _District('D003', 'Coimbatore', [
    _ServicePerson('E005', 'Karthik Raj', 'Service Engineer', '98765 44444'),
    _ServicePerson('E006', 'Muthu Vel', 'Branch Manager', '98765 55555'),
  ]),
  _District('D004', 'Madurai', [
    _ServicePerson('E007', 'Senthil Kumar', 'Service Engineer', '98765 66666'),
    _ServicePerson('E008', 'Anbu Selvi', 'Service Head', '98765 77777'),
  ]),
  _District('D005', 'Salem', [
    _ServicePerson('E009', 'Vijay Anand', 'Service Engineer', '98765 88888'),
    _ServicePerson('E010', 'Kavitha Devi', 'Branch Manager', '98765 99999'),
  ]),
  _District('D006', 'Trichy', [
    _ServicePerson('E011', 'Bala Murali', 'Service Engineer', '98765 00001'),
    _ServicePerson('E012', 'Sathya Moorthy', 'Service Head', '98765 00002'),
  ]),
];

const _complaintTypes = [
  'Product Not Working',
  'Installation Issue',
  'Network / Internet Problem',
  'Billing Dispute',
  'Service Delay',
  'Engineer Behaviour',
  'Product Damage',
  'Warranty Claim',
  'AMC Service',
  'Other',
];

const _priorityOptions = ['Low', 'Medium', 'High', 'Urgent'];
const _priorityColors = [
  Color(0xFF48AB4D),
  Color(0xFFF39C12),
  Color(0xFFE74C3C),
  Color(0xFF9B59B6),
];

class RaiseComplaintScreen extends ConsumerStatefulWidget {
  const RaiseComplaintScreen({super.key});

  @override
  ConsumerState<RaiseComplaintScreen> createState() =>
      _RaiseComplaintScreenState();
}

class _RaiseComplaintScreenState extends ConsumerState<RaiseComplaintScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _descCtrl = TextEditingController();

  _District? _selectedDistrict;
  _ServicePerson? _selectedPerson;
  String? _selectedType;
  String _selectedPriority = 'Medium';
  bool _submitting = false;
  bool _submitted = false;
  String _caseId = '';

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _addressCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  String _generateCaseId() {
    final now = DateTime.now();
    return 'SRV${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}-${(1000 + now.millisecond % 9000).toString()}';
  }

  void _submitComplaint() {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedDistrict == null) {
      _showSnack('Please select your district');
      return;
    }
    if (_selectedPerson == null) {
      _showSnack('Please select whom to assign');
      return;
    }
    if (_selectedType == null) {
      _showSnack('Please select complaint type');
      return;
    }

    setState(() => _submitting = true);
    Future.delayed(const Duration(seconds: 2), () {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _submitted = true;
        _caseId = _generateCaseId();
      });
    });
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, style: GoogleFonts.inter()),
        backgroundColor: AppColors.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_submitted) return _SuccessScreen(caseId: _caseId, district: _selectedDistrict!, person: _selectedPerson!);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          // Gradient header
          Container(
            decoration: const BoxDecoration(gradient: AppGradients.primary),
            padding: EdgeInsets.fromLTRB(
                20, MediaQuery.of(context).padding.top + 16, 20, 24),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () => context.go('/customer/home'),
                  child: Container(
                    width: 40, height: 40,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.arrow_back_rounded,
                        color: Colors.white, size: 20),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Raise Complaint',
                          style: GoogleFonts.manrope(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.w800)),
                      Text('We\'ll route it to the right team',
                          style: GoogleFonts.inter(
                              color: Colors.white.withOpacity(0.7),
                              fontSize: 12)),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.support_agent_rounded,
                          color: Colors.white, size: 14),
                      const SizedBox(width: 4),
                      Text('24/7 Support',
                          style: GoogleFonts.inter(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Form
          Expanded(
            child: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  // Section: Your Details
                  _SectionHeader(title: 'Your Details', icon: Icons.person_rounded),
                  const SizedBox(height: 14),
                  _buildInput(
                    controller: _nameCtrl,
                    label: 'FULL NAME',
                    hint: 'Enter your full name',
                    icon: Icons.badge_outlined,
                    validator: (v) => v!.isEmpty ? 'Required' : null,
                  ),
                  const SizedBox(height: 14),
                  _buildInput(
                    controller: _phoneCtrl,
                    label: 'MOBILE NUMBER',
                    hint: '9876543210',
                    icon: Icons.phone_outlined,
                    keyboardType: TextInputType.phone,
                    validator: (v) =>
                        v!.length < 10 ? 'Enter valid number' : null,
                  ),
                  const SizedBox(height: 14),
                  _buildInput(
                    controller: _addressCtrl,
                    label: 'ADDRESS',
                    hint: 'Door No, Street, City',
                    icon: Icons.location_on_outlined,
                    maxLines: 2,
                  ),

                  const SizedBox(height: 24),

                  // Section: Route To (District + Person)
                  _SectionHeader(
                      title: 'Route Complaint To',
                      icon: Icons.route_rounded),
                  const SizedBox(height: 14),

                  // District picker
                  _buildLabel('SELECT DISTRICT / BRANCH'),
                  const SizedBox(height: 8),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: AppShadows.card,
                    ),
                    child: DropdownButtonFormField<_District>(
                      value: _selectedDistrict,
                      hint: Text('Choose your district',
                          style: GoogleFonts.inter(
                              color: AppColors.textMuted, fontSize: 14)),
                      icon: const Icon(Icons.keyboard_arrow_down_rounded,
                          color: AppColors.textMuted),
                      decoration: InputDecoration(
                        prefixIcon: const Icon(Icons.map_outlined,
                            color: AppColors.primary, size: 20),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none,
                        ),
                        filled: true,
                        fillColor: Colors.white,
                      ),
                      items: _districts
                          .map((d) => DropdownMenuItem(
                                value: d,
                                child: Text(d.name,
                                    style: GoogleFonts.inter(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.textPrimary)),
                              ))
                          .toList(),
                      onChanged: (d) => setState(() {
                        _selectedDistrict = d;
                        _selectedPerson = null;
                      }),
                    ),
                  ),

                  // Person picker (shows after district selected)
                  if (_selectedDistrict != null) ...[
                    const SizedBox(height: 16),
                    _buildLabel('ASSIGN TO'),
                    const SizedBox(height: 8),
                    ...(_selectedDistrict!.persons.map((p) => GestureDetector(
                          onTap: () => setState(() => _selectedPerson = p),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            margin: const EdgeInsets.only(bottom: 10),
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: _selectedPerson?.id == p.id
                                  ? AppColors.primary.withOpacity(0.06)
                                  : Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: _selectedPerson?.id == p.id
                                    ? AppColors.primary
                                    : Colors.transparent,
                                width: 2,
                              ),
                              boxShadow: AppShadows.card,
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 44, height: 44,
                                  decoration: BoxDecoration(
                                    gradient: _selectedPerson?.id == p.id
                                        ? const LinearGradient(
                                            colors: [Color(0xFF000666), Color(0xFF1A237E)])
                                        : LinearGradient(colors: [
                                            AppColors.surfaceLow,
                                            AppColors.surface,
                                          ]),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Center(
                                    child: Text(
                                      p.name.split(' ').map((w) => w[0]).take(2).join(),
                                      style: GoogleFonts.manrope(
                                          color: _selectedPerson?.id == p.id
                                              ? Colors.white
                                              : AppColors.textSecondary,
                                          fontWeight: FontWeight.w800,
                                          fontSize: 14),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(p.name,
                                          style: GoogleFonts.manrope(
                                              fontWeight: FontWeight.w700,
                                              fontSize: 14,
                                              color: AppColors.textPrimary)),
                                      const SizedBox(height: 2),
                                      Text(p.role,
                                          style: GoogleFonts.inter(
                                              fontSize: 12,
                                              color: AppColors.textMuted)),
                                    ],
                                  ),
                                ),
                                if (_selectedPerson?.id == p.id)
                                  Container(
                                    width: 24, height: 24,
                                    decoration: BoxDecoration(
                                      color: AppColors.primary,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(Icons.check_rounded,
                                        color: Colors.white, size: 14),
                                  ),
                              ],
                            ),
                          ),
                        ))),
                  ],

                  const SizedBox(height: 24),

                  // Section: Complaint Details
                  _SectionHeader(
                      title: 'Complaint Details',
                      icon: Icons.report_problem_rounded),
                  const SizedBox(height: 14),

                  // Complaint type chips
                  _buildLabel('COMPLAINT TYPE'),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _complaintTypes
                        .map((t) => GestureDetector(
                              onTap: () =>
                                  setState(() => _selectedType = t),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 180),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 9),
                                decoration: BoxDecoration(
                                  color: _selectedType == t
                                      ? AppColors.primary
                                      : Colors.white,
                                  borderRadius: BorderRadius.circular(20),
                                  boxShadow: AppShadows.card,
                                ),
                                child: Text(t,
                                    style: GoogleFonts.inter(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: _selectedType == t
                                            ? Colors.white
                                            : AppColors.textSecondary)),
                              ),
                            ))
                        .toList(),
                  ),

                  const SizedBox(height: 16),

                  // Priority
                  _buildLabel('PRIORITY'),
                  const SizedBox(height: 10),
                  Row(
                    children: List.generate(
                      _priorityOptions.length,
                      (i) => Expanded(
                        child: GestureDetector(
                          onTap: () => setState(
                              () => _selectedPriority = _priorityOptions[i]),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            margin: EdgeInsets.only(
                                right: i < _priorityOptions.length - 1 ? 8 : 0),
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            decoration: BoxDecoration(
                              color: _selectedPriority == _priorityOptions[i]
                                  ? _priorityColors[i]
                                  : Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: AppShadows.card,
                            ),
                            child: Text(_priorityOptions[i],
                                textAlign: TextAlign.center,
                                style: GoogleFonts.inter(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color:
                                        _selectedPriority == _priorityOptions[i]
                                            ? Colors.white
                                            : AppColors.textMuted)),
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  _buildInput(
                    controller: _descCtrl,
                    label: 'DESCRIBE YOUR ISSUE',
                    hint: 'Explain your problem in detail...',
                    icon: Icons.description_outlined,
                    maxLines: 4,
                    validator: (v) =>
                        v!.isEmpty ? 'Please describe the issue' : null,
                  ),

                  const SizedBox(height: 32),

                  // Submit button
                  SizedBox(
                    width: double.infinity,
                    height: 58,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                            colors: [Color(0xFF000666), Color(0xFF1A237E)]),
                        borderRadius: BorderRadius.circular(9999),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF000666).withOpacity(0.35),
                            offset: const Offset(0, 8),
                            blurRadius: 24,
                          ),
                        ],
                      ),
                      child: ElevatedButton.icon(
                        onPressed: _submitting ? null : _submitComplaint,
                        icon: _submitting
                            ? const SizedBox(
                                width: 20, height: 20,
                                child: CircularProgressIndicator(
                                    color: Colors.white, strokeWidth: 2))
                            : const Icon(Icons.send_rounded,
                                color: Colors.white),
                        label: Text(
                            _submitting ? 'Submitting...' : 'Submit Complaint',
                            style: GoogleFonts.manrope(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w700)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          shape: const StadiumBorder(),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLabel(String label) => Text(
        label,
        style: GoogleFonts.inter(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: AppColors.textMuted,
            letterSpacing: 1.0),
      );

  Widget _buildInput({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    String? Function(String?)? validator,
    TextInputType? keyboardType,
    int maxLines = 1,
  }) =>
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildLabel(label),
          const SizedBox(height: 8),
          TextFormField(
            controller: controller,
            validator: validator,
            keyboardType: keyboardType,
            maxLines: maxLines,
            style: GoogleFonts.inter(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle:
                  GoogleFonts.inter(color: AppColors.textMuted, fontSize: 14),
              prefixIcon: Icon(icon,
                  color: AppColors.primary.withOpacity(0.7), size: 20),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide:
                    const BorderSide(color: AppColors.primary, width: 2),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide:
                    const BorderSide(color: AppColors.error, width: 1.5),
              ),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            ),
          ),
        ],
      );
}

// ── Section header widget ────────────────────────────────────
class _SectionHeader extends StatelessWidget {
  final String title;
  final IconData icon;
  const _SectionHeader({required this.title, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 36, height: 36,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
                colors: [Color(0xFF000666), Color(0xFF1A237E)]),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: Colors.white, size: 18),
        ),
        const SizedBox(width: 12),
        Text(title,
            style: GoogleFonts.manrope(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary)),
        const SizedBox(width: 12),
        Expanded(child: Divider(color: AppColors.surfaceHigh)),
      ],
    );
  }
}

// ── Success screen ──────────────────────────────────────────
class _SuccessScreen extends StatelessWidget {
  final String caseId;
  final _District district;
  final _ServicePerson person;
  const _SuccessScreen(
      {required this.caseId, required this.district, required this.person});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Success icon
              Container(
                width: 100, height: 100,
                decoration: BoxDecoration(
                  gradient: AppGradients.success,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF48AB4D).withOpacity(0.3),
                      blurRadius: 30,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: const Icon(Icons.check_rounded,
                    color: Colors.white, size: 52),
              ),
              const SizedBox(height: 28),
              Text('Complaint Submitted!',
                  style: GoogleFonts.manrope(
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary)),
              const SizedBox(height: 10),
              Text('Your complaint has been routed to the right team.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.inter(
                      fontSize: 14, color: AppColors.textMuted)),
              const SizedBox(height: 32),

              // Case ID card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: AppShadows.card,
                ),
                child: Column(
                  children: [
                    Text('Case ID',
                        style: GoogleFonts.inter(
                            fontSize: 12,
                            color: AppColors.textMuted,
                            fontWeight: FontWeight.w600)),
                    const SizedBox(height: 6),
                    Text(caseId,
                        style: GoogleFonts.manrope(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: AppColors.primary,
                            letterSpacing: 1.5)),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 16),
                      child: Divider(),
                    ),
                    _InfoRow(
                      icon: Icons.map_outlined,
                      label: 'District',
                      value: district.name,
                    ),
                    const SizedBox(height: 10),
                    _InfoRow(
                      icon: Icons.person_outline_rounded,
                      label: 'Assigned To',
                      value: person.name,
                    ),
                    const SizedBox(height: 10),
                    _InfoRow(
                      icon: Icons.work_outline_rounded,
                      label: 'Role',
                      value: person.role,
                    ),
                    const SizedBox(height: 10),
                    _InfoRow(
                      icon: Icons.phone_outlined,
                      label: 'Contact',
                      value: person.phone,
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 16),
                      child: Divider(),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: const Color(0xFF48AB4D).withOpacity(0.08),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.timer_outlined,
                              color: Color(0xFF48AB4D), size: 16),
                          const SizedBox(width: 8),
                          Text('Expected response within 24 hours',
                              style: GoogleFonts.inter(
                                  color: const Color(0xFF48AB4D),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              // Buttons
              SizedBox(
                width: double.infinity,
                height: 54,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                        colors: [Color(0xFF000666), Color(0xFF1A237E)]),
                    borderRadius: BorderRadius.circular(9999),
                  ),
                  child: ElevatedButton(
                    onPressed: () => context.go('/customer/home'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      shape: const StadiumBorder(),
                    ),
                    child: Text('View My Complaints',
                        style: GoogleFonts.manrope(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w700)),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () => context.go('/customer/raise'),
                child: Text('Raise Another Complaint',
                    style: GoogleFonts.inter(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _InfoRow(
      {required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppColors.primary.withOpacity(0.7)),
        const SizedBox(width: 10),
        Text('$label:',
            style: GoogleFonts.inter(
                fontSize: 12,
                color: AppColors.textMuted,
                fontWeight: FontWeight.w600)),
        const SizedBox(width: 6),
        Expanded(
          child: Text(value,
              textAlign: TextAlign.right,
              style: GoogleFonts.inter(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary)),
        ),
      ],
    );
  }
}

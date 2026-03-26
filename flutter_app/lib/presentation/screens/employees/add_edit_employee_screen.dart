import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../providers/auth_provider.dart';

class AddEditEmployeeScreen extends ConsumerStatefulWidget {
  final String? employeeId; // null = Add mode, value = Edit mode

  const AddEditEmployeeScreen({super.key, this.employeeId});

  @override
  ConsumerState<AddEditEmployeeScreen> createState() =>
      _AddEditEmployeeScreenState();
}

class _AddEditEmployeeScreenState
    extends ConsumerState<AddEditEmployeeScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _obscureConfirm = true;

  // Form controllers
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _empCodeCtrl = TextEditingController();
  final _deptCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();

  String _selectedRole = 'sales_person';
  String _selectedBranch = '1';
  String _selectedStatus = 'active';

  bool get _isEditMode => widget.employeeId != null;

  final List<Map<String, String>> _branches = [
    {'id': '1', 'name': 'HQ - Chennai'},
    {'id': '2', 'name': 'Madurai Branch'},
    {'id': '3', 'name': 'Coimbatore Branch'},
    {'id': '4', 'name': 'Trichy Branch'},
  ];

  final List<Map<String, String>> _roles = [
    {'value': 'branch_manager', 'label': 'Branch Manager'},
    {'value': 'sales_head',     'label': 'Sales Head'},
    {'value': 'sales_person',   'label': 'Sales Person'},
    {'value': 'service_head',   'label': 'Service Head'},
    {'value': 'engineer',       'label': 'Engineer'},
    {'value': 'accounts',       'label': 'Accounts'},
    {'value': 'telecaller',     'label': 'Telecaller'},
  ];

  @override
  void initState() {
    super.initState();
    final user = ref.read(currentUserProvider);
    // Branch Manager: pre-select their own branch and lock it
    if (user?.role == 'branch_manager') {
      _selectedBranch = user!.branchId?.toString() ?? '1';
    }
    // Populate form if editing
    if (_isEditMode) _loadEmployee();
  }

  void _loadEmployee() {
    // In real app, fetch from API using widget.employeeId
    // Using dummy data for now
    const dummyEdit = {
      'name': 'Sales Raj', 'email': 'sales1@salesapp.com',
      'phone': '9000000006', 'employee_code': 'EMP006',
      'role': 'sales_person', 'branch_id': '1',
      'department': 'Sales', 'status': 'active',
    };
    _nameCtrl.text = dummyEdit['name']!;
    _emailCtrl.text = dummyEdit['email']!;
    _phoneCtrl.text = dummyEdit['phone']!;
    _empCodeCtrl.text = dummyEdit['employee_code']!;
    _deptCtrl.text = dummyEdit['department']!;
    _selectedRole = dummyEdit['role']!;
    _selectedBranch = dummyEdit['branch_id']!;
    _selectedStatus = dummyEdit['status']!;
  }

  @override
  void dispose() {
    _nameCtrl.dispose(); _emailCtrl.dispose(); _phoneCtrl.dispose();
    _empCodeCtrl.dispose(); _deptCtrl.dispose();
    _passwordCtrl.dispose(); _confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    // Simulate API call
    await Future.delayed(const Duration(seconds: 1));

    if (mounted) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(_isEditMode
            ? '${_nameCtrl.text} updated successfully!'
            : '${_nameCtrl.text} added successfully!'),
        backgroundColor: AppColors.success,
      ));
      context.go('/employees');
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);
    final isSuperAdmin = user?.role == 'super_admin';
    final isBranchManager = user?.role == 'branch_manager';

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => context.go('/employees'),
        ),
        title: Text(
          _isEditMode ? 'Edit Employee' : 'Add New Employee',
          style: const TextStyle(
              color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Section: Basic Info ──────────────────────────
              _sectionHeader('Basic Information', Icons.person_rounded),
              const SizedBox(height: 12),

              _formField(
                controller: _nameCtrl,
                label: 'Full Name',
                icon: Icons.badge_rounded,
                validator: (v) =>
                    v == null || v.isEmpty ? 'Name is required' : null,
              ),
              const SizedBox(height: 12),

              Row(children: [
                Expanded(
                  child: _formField(
                    controller: _empCodeCtrl,
                    label: 'Employee Code',
                    icon: Icons.tag_rounded,
                    hint: 'EMP014',
                    validator: (v) =>
                        v == null || v.isEmpty ? 'Required' : null,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _formField(
                    controller: _deptCtrl,
                    label: 'Department',
                    icon: Icons.domain_rounded,
                    hint: 'Sales',
                  ),
                ),
              ]),
              const SizedBox(height: 12),

              _formField(
                controller: _phoneCtrl,
                label: 'Phone Number',
                icon: Icons.phone_rounded,
                keyboardType: TextInputType.phone,
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Phone is required';
                  if (v.length < 10) return 'Enter valid phone';
                  return null;
                },
              ),

              const SizedBox(height: 20),

              // ── Section: Role & Branch ───────────────────────
              _sectionHeader('Role & Branch', Icons.work_rounded),
              const SizedBox(height: 12),

              // Role dropdown
              _dropdownField(
                label: 'Role',
                icon: Icons.admin_panel_settings_rounded,
                value: _selectedRole,
                items: _roles.map((r) => DropdownMenuItem(
                  value: r['value']!,
                  child: Text(r['label']!),
                )).toList(),
                onChanged: (v) => setState(() => _selectedRole = v!),
              ),
              const SizedBox(height: 12),

              // Branch dropdown (locked for Branch Manager)
              _dropdownField(
                label: 'Branch',
                icon: Icons.business_rounded,
                value: _selectedBranch,
                items: _branches
                    .where((b) => isSuperAdmin ||
                        b['id'] == user?.branchId?.toString())
                    .map((b) => DropdownMenuItem(
                          value: b['id']!,
                          child: Text(b['name']!),
                        ))
                    .toList(),
                onChanged: isSuperAdmin
                    ? (v) => setState(() => _selectedBranch = v!)
                    : null, // locked for branch manager
                hint: !isSuperAdmin
                    ? _branches.firstWhere(
                        (b) => b['id'] == _selectedBranch,
                        orElse: () => {'name': 'My Branch'},
                      )['name']
                    : null,
              ),

              if (_isEditMode) ...[
                const SizedBox(height: 12),
                // Status (only in edit mode)
                _dropdownField(
                  label: 'Status',
                  icon: Icons.toggle_on_rounded,
                  value: _selectedStatus,
                  items: const [
                    DropdownMenuItem(value: 'active', child: Text('Active')),
                    DropdownMenuItem(
                        value: 'inactive', child: Text('Inactive')),
                  ],
                  onChanged: (v) => setState(() => _selectedStatus = v!),
                ),
              ],

              const SizedBox(height: 20),

              // ── Section: Login Credentials ───────────────────
              _sectionHeader(
                _isEditMode ? 'Login Credentials' : 'Login Credentials',
                Icons.lock_rounded,
              ),
              if (_isEditMode)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    'Leave blank to keep existing password',
                    style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                        fontStyle: FontStyle.italic),
                  ),
                ),
              const SizedBox(height: 12),

              _formField(
                controller: _emailCtrl,
                label: 'Email Address',
                icon: Icons.email_rounded,
                keyboardType: TextInputType.emailAddress,
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Email is required';
                  if (!v.contains('@')) return 'Enter valid email';
                  return null;
                },
              ),
              const SizedBox(height: 12),

              // Password field
              TextFormField(
                controller: _passwordCtrl,
                obscureText: _obscurePassword,
                decoration: InputDecoration(
                  labelText:
                      _isEditMode ? 'New Password (optional)' : 'Password',
                  prefixIcon:
                      const Icon(Icons.lock_rounded, color: AppColors.primary),
                  suffixIcon: IconButton(
                    icon: Icon(_obscurePassword
                        ? Icons.visibility_off_rounded
                        : Icons.visibility_rounded),
                    onPressed: () =>
                        setState(() => _obscurePassword = !_obscurePassword),
                  ),
                  hintText: 'Min 8 chars, 1 uppercase, 1 number',
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.divider),
                  ),
                ),
                validator: (v) {
                  if (!_isEditMode && (v == null || v.isEmpty)) {
                    return 'Password is required';
                  }
                  if (v != null && v.isNotEmpty && v.length < 8) {
                    return 'Min 8 characters';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),

              // Confirm password
              TextFormField(
                controller: _confirmCtrl,
                obscureText: _obscureConfirm,
                decoration: InputDecoration(
                  labelText: 'Confirm Password',
                  prefixIcon: const Icon(Icons.lock_outline_rounded,
                      color: AppColors.primary),
                  suffixIcon: IconButton(
                    icon: Icon(_obscureConfirm
                        ? Icons.visibility_off_rounded
                        : Icons.visibility_rounded),
                    onPressed: () =>
                        setState(() => _obscureConfirm = !_obscureConfirm),
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.divider),
                  ),
                ),
                validator: (v) {
                  if (!_isEditMode && _passwordCtrl.text.isNotEmpty) {
                    if (v == null || v.isEmpty) return 'Please confirm password';
                    if (v != _passwordCtrl.text) return 'Passwords do not match';
                  }
                  if (_isEditMode && _passwordCtrl.text.isNotEmpty) {
                    if (v != _passwordCtrl.text) return 'Passwords do not match';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 12),

              // Password Strength Hint
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.info.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(10),
                  border:
                      Border.all(color: AppColors.info.withOpacity(0.2)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.info_outline_rounded,
                            size: 14, color: AppColors.info),
                        SizedBox(width: 4),
                        Text('Password Requirements',
                            style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppColors.info)),
                      ],
                    ),
                    const SizedBox(height: 6),
                    ...[
                      'Minimum 8 characters',
                      'At least 1 uppercase letter (A-Z)',
                      'At least 1 number (0-9)',
                      'Special character recommended (!@#\$)',
                    ].map((hint) => Padding(
                          padding: const EdgeInsets.only(top: 3),
                          child: Row(
                            children: [
                              const Icon(Icons.circle,
                                  size: 5, color: AppColors.info),
                              const SizedBox(width: 6),
                              Text(hint,
                                  style: const TextStyle(
                                      fontSize: 11,
                                      color: AppColors.textSecondary)),
                            ],
                          ),
                        )),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              // ── Submit Button ────────────────────────────────
              ElevatedButton.icon(
                onPressed: _isLoading ? null : _submit,
                icon: _isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                            color: Colors.white, strokeWidth: 2),
                      )
                    : Icon(
                        _isEditMode
                            ? Icons.save_rounded
                            : Icons.person_add_rounded,
                        color: Colors.white,
                      ),
                label: Text(
                  _isLoading
                      ? 'Saving...'
                      : _isEditMode
                          ? 'Save Changes'
                          : 'Create Login',
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w600),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  minimumSize: const Size(double.infinity, 54),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                  elevation: 4,
                ),
              ),

              const SizedBox(height: 12),

              // Cancel button
              OutlinedButton(
                onPressed: () => context.go('/employees'),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 48),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                  side: const BorderSide(color: AppColors.primary),
                ),
                child: const Text('Cancel',
                    style: TextStyle(color: AppColors.primary)),
              ),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionHeader(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.primary),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: AppColors.primary),
        ),
        const SizedBox(width: 8),
        Expanded(child: Divider(color: AppColors.primary.withOpacity(0.2))),
      ],
    );
  }

  Widget _formField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    String? hint,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon, color: AppColors.primary),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.divider),
        ),
      ),
      validator: validator,
    );
  }

  Widget _dropdownField({
    required String label,
    required IconData icon,
    required String value,
    required List<DropdownMenuItem<String>> items,
    ValueChanged<String?>? onChanged,
    String? hint,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.divider),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          Icon(icon, color: AppColors.primary, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: onChanged != null
                ? DropdownButtonFormField<String>(
                    value: value,
                    decoration: InputDecoration(
                      labelText: label,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                    ),
                    items: items,
                    onChanged: onChanged,
                  )
                : Padding(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(label,
                            style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.textSecondary)),
                        const SizedBox(height: 2),
                        Text(hint ?? value,
                            style: const TextStyle(
                                fontSize: 14,
                                color: AppColors.textPrimary)),
                      ],
                    ),
                  ),
          ),
          if (onChanged == null)
            const Icon(Icons.lock_rounded,
                size: 14, color: AppColors.textSecondary),
        ],
      ),
    );
  }
}

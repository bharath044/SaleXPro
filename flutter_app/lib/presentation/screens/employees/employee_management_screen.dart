import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../providers/auth_provider.dart';

// ── Dummy Employee Data ──────────────────────────────────────────
final List<Map<String, dynamic>> _allEmployees = [
  {
    'id': 1, 'branch_id': 1, 'branch_name': 'HQ - Chennai',
    'name': 'Super Admin', 'employee_code': 'EMP001',
    'role': 'super_admin', 'email': 'admin@salesapp.com',
    'phone': '9000000001', 'department': 'Management',
    'status': 'active', 'joining_date': '2023-01-01',
  },
  {
    'id': 2, 'branch_id': 1, 'branch_name': 'HQ - Chennai',
    'name': 'Manager HQ', 'employee_code': 'EMP002',
    'role': 'branch_manager', 'email': 'manager.hq@salesapp.com',
    'phone': '9000000002', 'department': 'Management',
    'status': 'active', 'joining_date': '2023-01-15',
  },
  {
    'id': 3, 'branch_id': 2, 'branch_name': 'Madurai Branch',
    'name': 'Manager Madurai', 'employee_code': 'EMP003',
    'role': 'branch_manager', 'email': 'manager.madurai@salesapp.com',
    'phone': '9000000003', 'department': 'Management',
    'status': 'active', 'joining_date': '2023-02-01',
  },
  {
    'id': 5, 'branch_id': 1, 'branch_name': 'HQ - Chennai',
    'name': 'Sales Head Kumar', 'employee_code': 'EMP005',
    'role': 'sales_head', 'email': 'saleshead@salesapp.com',
    'phone': '9000000005', 'department': 'Sales',
    'status': 'active', 'joining_date': '2023-03-01',
  },
  {
    'id': 6, 'branch_id': 1, 'branch_name': 'HQ - Chennai',
    'name': 'Sales Raj', 'employee_code': 'EMP006',
    'role': 'sales_person', 'email': 'sales1@salesapp.com',
    'phone': '9000000006', 'department': 'Sales',
    'status': 'active', 'joining_date': '2023-03-15',
  },
  {
    'id': 7, 'branch_id': 2, 'branch_name': 'Madurai Branch',
    'name': 'Sales Priya', 'employee_code': 'EMP007',
    'role': 'sales_person', 'email': 'sales2@salesapp.com',
    'phone': '9000000007', 'department': 'Sales',
    'status': 'active', 'joining_date': '2023-04-01',
  },
  {
    'id': 8, 'branch_id': 1, 'branch_name': 'HQ - Chennai',
    'name': 'Service Head Arjun', 'employee_code': 'EMP008',
    'role': 'service_head', 'email': 'servicehead@salesapp.com',
    'phone': '9000000008', 'department': 'Service',
    'status': 'active', 'joining_date': '2023-03-01',
  },
  {
    'id': 9, 'branch_id': 1, 'branch_name': 'HQ - Chennai',
    'name': 'Engineer Vijay', 'employee_code': 'EMP009',
    'role': 'engineer', 'email': 'engineer1@salesapp.com',
    'phone': '9000000009', 'department': 'Service',
    'status': 'active', 'joining_date': '2023-04-15',
  },
  {
    'id': 10, 'branch_id': 2, 'branch_name': 'Madurai Branch',
    'name': 'Engineer Muthu', 'employee_code': 'EMP010',
    'role': 'engineer', 'email': 'engineer2@salesapp.com',
    'phone': '9000000010', 'department': 'Service',
    'status': 'active', 'joining_date': '2023-05-01',
  },
  {
    'id': 11, 'branch_id': 1, 'branch_name': 'HQ - Chennai',
    'name': 'Accounts Deepa', 'employee_code': 'EMP011',
    'role': 'accounts', 'email': 'accounts@salesapp.com',
    'phone': '9000000011', 'department': 'Accounts',
    'status': 'active', 'joining_date': '2023-03-01',
  },
  {
    'id': 12, 'branch_id': 1, 'branch_name': 'HQ - Chennai',
    'name': 'Telecaller Kavitha', 'employee_code': 'EMP012',
    'role': 'telecaller', 'email': 'telecaller1@salesapp.com',
    'phone': '9000000012', 'department': 'Sales',
    'status': 'active', 'joining_date': '2023-05-15',
  },
  {
    'id': 13, 'branch_id': 2, 'branch_name': 'Madurai Branch',
    'name': 'Telecaller Anitha', 'employee_code': 'EMP013',
    'role': 'telecaller', 'email': 'telecaller2@salesapp.com',
    'phone': '9000000013', 'department': 'Sales',
    'status': 'inactive', 'joining_date': '2023-06-01',
  },
];

class EmployeeManagementScreen extends ConsumerStatefulWidget {
  const EmployeeManagementScreen({super.key});

  @override
  ConsumerState<EmployeeManagementScreen> createState() =>
      _EmployeeManagementScreenState();
}

class _EmployeeManagementScreenState
    extends ConsumerState<EmployeeManagementScreen> {
  String _searchQuery = '';
  String _filterRole = 'All';
  String _filterStatus = 'All';

  final List<String> _roleFilters = [
    'All', 'super_admin', 'branch_manager', 'sales_head',
    'sales_person', 'service_head', 'engineer', 'accounts', 'telecaller'
  ];

  List<Map<String, dynamic>> get _filteredEmployees {
    final user = ref.read(currentUserProvider);
    final isSuperAdmin = user?.role == 'super_admin';
    final branchId = user?.branchId;

    return _allEmployees.where((emp) {
      // Branch Manager sees only their branch
      if (!isSuperAdmin && emp['branch_id'] != branchId) return false;
      // Search
      if (_searchQuery.isNotEmpty) {
        final q = _searchQuery.toLowerCase();
        if (!emp['name'].toString().toLowerCase().contains(q) &&
            !emp['email'].toString().toLowerCase().contains(q) &&
            !emp['employee_code'].toString().toLowerCase().contains(q)) {
          return false;
        }
      }
      // Role filter
      if (_filterRole != 'All' && emp['role'] != _filterRole) return false;
      // Status filter
      if (_filterStatus != 'All' && emp['status'] != _filterStatus.toLowerCase()) return false;
      return true;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);
    final isSuperAdmin = user?.role == 'super_admin';
    final employees = _filteredEmployees;

    // Count stats
    final activeCount = _allEmployees.where((e) => e['status'] == 'active').length;
    final inactiveCount = _allEmployees.where((e) => e['status'] == 'inactive').length;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Employee Management',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: AppColors.primary,
        automaticallyImplyLeading: false,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => context.go(
            isSuperAdmin ? '/dashboard/admin' : '/dashboard/branch',
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.person_add_alt_1_rounded, color: Colors.white),
            tooltip: 'Add Employee',
            onPressed: () => context.go('/employees/add'),
          ),
        ],
      ),
      body: Column(
        children: [
          // ── Header Stats ───────────────────────────────────────
          Container(
            color: AppColors.primary,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Row(
              children: [
                _statChip(Icons.people_rounded, '${_allEmployees.length}', 'Total'),
                const SizedBox(width: 10),
                _statChip(Icons.check_circle_rounded, '$activeCount', 'Active'),
                const SizedBox(width: 10),
                _statChip(Icons.cancel_rounded, '$inactiveCount', 'Inactive'),
              ],
            ),
          ),

          // ── Search + Filter ────────────────────────────────────
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                // Search bar
                TextField(
                  onChanged: (v) => setState(() => _searchQuery = v),
                  decoration: InputDecoration(
                    hintText: 'Search name, email, code...',
                    prefixIcon: const Icon(Icons.search_rounded, color: AppColors.textSecondary),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () => setState(() => _searchQuery = ''),
                          )
                        : null,
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(vertical: 10),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none),
                  ),
                ),
                const SizedBox(height: 8),
                // Role + Status filter row
                Row(
                  children: [
                    Expanded(
                      child: _filterDropdown(
                        'Role',
                        _filterRole,
                        _roleFilters,
                        (v) => setState(() => _filterRole = v!),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _filterDropdown(
                        'Status',
                        _filterStatus,
                        ['All', 'Active', 'Inactive'],
                        (v) => setState(() => _filterStatus = v!),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // ── Results count ──────────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Text(
                  '${employees.length} employee${employees.length != 1 ? 's' : ''} found',
                  style: const TextStyle(
                      color: AppColors.textSecondary, fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),

          // ── Employee List ──────────────────────────────────────
          Expanded(
            child: employees.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.people_outline_rounded,
                            size: 60, color: Colors.grey[300]),
                        const SizedBox(height: 12),
                        const Text('No employees found',
                            style: TextStyle(
                                color: AppColors.textSecondary, fontSize: 15)),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 80),
                    itemCount: employees.length,
                    itemBuilder: (ctx, i) =>
                        _EmployeeCard(
                          employee: employees[i],
                          isSuperAdmin: isSuperAdmin,
                          onEdit: () => context.go('/employees/edit/${employees[i]['id']}'),
                          onToggleStatus: () => _toggleStatus(employees[i]),
                          onDelete: () => _confirmDelete(ctx, employees[i]),
                        ),
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.go('/employees/add'),
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.person_add_rounded, color: Colors.white),
        label: const Text('Add Staff',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
      ),
    );
  }

  void _toggleStatus(Map<String, dynamic> emp) {
    setState(() {
      final idx = _allEmployees.indexWhere((e) => e['id'] == emp['id']);
      if (idx != -1) {
        _allEmployees[idx]['status'] =
            _allEmployees[idx]['status'] == 'active' ? 'inactive' : 'active';
      }
    });
    final newStatus = emp['status'] == 'active' ? 'inactive' : 'active';
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text('${emp['name']} marked as $newStatus'),
      backgroundColor:
          newStatus == 'active' ? AppColors.success : AppColors.accentOrange,
    ));
  }

  void _confirmDelete(BuildContext ctx, Map<String, dynamic> emp) {
    showDialog(
      context: ctx,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Delete Employee',
            style: TextStyle(fontWeight: FontWeight.bold)),
        content: Text(
            'Are you sure you want to delete "${emp['name']}"?\nThis cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.error,
                foregroundColor: Colors.white),
            onPressed: () {
              Navigator.pop(ctx);
              setState(() =>
                  _allEmployees.removeWhere((e) => e['id'] == emp['id']));
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                content: Text('${emp['name']} deleted'),
                backgroundColor: AppColors.error,
              ));
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  Widget _statChip(IconData icon, String count, String label) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.15),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.white, size: 18),
            const SizedBox(width: 6),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(count,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold)),
                Text(label,
                    style: const TextStyle(
                        color: Colors.white70, fontSize: 10)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _filterDropdown(String hint, String value, List<String> items,
      ValueChanged<String?> onChanged) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: DropdownButton<String>(
        value: value,
        isExpanded: true,
        underline: const SizedBox(),
        style: const TextStyle(
            color: AppColors.textPrimary, fontSize: 13),
        items: items
            .map((r) => DropdownMenuItem(
                  value: r,
                  child: Text(r == 'All' ? '$hint: All' : _roleLabel(r)),
                ))
            .toList(),
        onChanged: onChanged,
      ),
    );
  }

  String _roleLabel(String role) {
    const map = {
      'super_admin': 'Super Admin',
      'branch_manager': 'Branch Manager',
      'sales_head': 'Sales Head',
      'sales_person': 'Sales Person',
      'service_head': 'Service Head',
      'engineer': 'Engineer',
      'accounts': 'Accounts',
      'telecaller': 'Telecaller',
    };
    return map[role] ?? role;
  }
}

// ── Employee Card Widget ─────────────────────────────────────────
class _EmployeeCard extends StatelessWidget {
  final Map<String, dynamic> employee;
  final bool isSuperAdmin;
  final VoidCallback onEdit;
  final VoidCallback onToggleStatus;
  final VoidCallback onDelete;

  const _EmployeeCard({
    required this.employee,
    required this.isSuperAdmin,
    required this.onEdit,
    required this.onToggleStatus,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final isActive = employee['status'] == 'active';
    final roleColor = _getRoleColor(employee['role']);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isActive ? Colors.grey[200]! : AppColors.error.withOpacity(0.3),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.06),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            Row(
              children: [
                // Avatar
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: roleColor.withOpacity(0.15),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      employee['name'].toString().substring(0, 1).toUpperCase(),
                      style: TextStyle(
                          color: roleColor,
                          fontSize: 20,
                          fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                // Name + Role
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              employee['name'],
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                  color: AppColors.textPrimary),
                            ),
                          ),
                          // Status badge
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: isActive
                                  ? AppColors.success.withOpacity(0.12)
                                  : AppColors.error.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              isActive ? 'Active' : 'Inactive',
                              style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  color: isActive
                                      ? AppColors.success
                                      : AppColors.error),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 7, vertical: 2),
                            decoration: BoxDecoration(
                              color: roleColor.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(5),
                            ),
                            child: Text(
                              _roleLabel(employee['role']),
                              style: TextStyle(
                                  fontSize: 10,
                                  color: roleColor,
                                  fontWeight: FontWeight.w600),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            employee['employee_code'],
                            style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            // Info row
            Row(
              children: [
                _infoItem(Icons.email_rounded, employee['email']),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                _infoItem(Icons.phone_rounded, employee['phone']),
                const SizedBox(width: 16),
                _infoItem(Icons.business_rounded, employee['branch_name']),
              ],
            ),
            const Divider(height: 16),
            // Action buttons
            Row(
              children: [
                // Edit
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: onEdit,
                    icon: const Icon(Icons.edit_rounded, size: 15),
                    label: const Text('Edit', style: TextStyle(fontSize: 12)),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      side: const BorderSide(color: AppColors.primary),
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8)),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                // Activate / Deactivate
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: onToggleStatus,
                    icon: Icon(
                      isActive ? Icons.block_rounded : Icons.check_circle_rounded,
                      size: 15,
                    ),
                    label: Text(
                      isActive ? 'Deactivate' : 'Activate',
                      style: const TextStyle(fontSize: 12),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: isActive
                          ? AppColors.accentOrange
                          : AppColors.success,
                      side: BorderSide(
                          color: isActive
                              ? AppColors.accentOrange
                              : AppColors.success),
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8)),
                    ),
                  ),
                ),
                if (isSuperAdmin) ...[
                  const SizedBox(width: 8),
                  // Delete (super admin only)
                  OutlinedButton.icon(
                    onPressed: onDelete,
                    icon: const Icon(Icons.delete_rounded, size: 15),
                    label: const Text('Delete', style: TextStyle(fontSize: 12)),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.error,
                      side: const BorderSide(color: AppColors.error),
                      padding: const EdgeInsets.symmetric(
                          vertical: 6, horizontal: 10),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8)),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoItem(IconData icon, String text) {
    return Expanded(
      child: Row(
        children: [
          Icon(icon, size: 12, color: AppColors.textSecondary),
          const SizedBox(width: 4),
          Expanded(
            child: Text(
              text,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                  fontSize: 11, color: AppColors.textSecondary),
            ),
          ),
        ],
      ),
    );
  }

  Color _getRoleColor(String role) {
    const colors = {
      'super_admin': AppColors.primary,
      'branch_manager': AppColors.info,
      'sales_head': Color(0xFF8E44AD),
      'sales_person': Color(0xFF27AE60),
      'service_head': AppColors.accentOrange,
      'engineer': Color(0xFF16A085),
      'accounts': Color(0xFFC0392B),
      'telecaller': Color(0xFF2980B9),
    };
    return colors[role] ?? AppColors.primary;
  }

  String _roleLabel(String role) {
    const map = {
      'super_admin': 'Super Admin',
      'branch_manager': 'Branch Manager',
      'sales_head': 'Sales Head',
      'sales_person': 'Sales Person',
      'service_head': 'Service Head',
      'engineer': 'Engineer',
      'accounts': 'Accounts',
      'telecaller': 'Telecaller',
    };
    return map[role] ?? role;
  }
}

class UserModel {
  final int id;
  final int? branchId;
  final String name;
  final String? employeeCode;
  final String role;
  final String? phone;
  final String email;
  final String? department;
  final String? profileImage;
  final String status;
  final String? branchName;
  final String? joiningDate;

  const UserModel({
    required this.id,
    this.branchId,
    required this.name,
    this.employeeCode,
    required this.role,
    this.phone,
    required this.email,
    this.department,
    this.profileImage,
    required this.status,
    this.branchName,
    this.joiningDate,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
        id: _parseInt(json['id']),
        branchId: json['branch_id'] != null ? _parseInt(json['branch_id']) : null,
        name: json['name'] as String? ?? '',
        employeeCode: json['employee_code'] as String?,
        role: json['role'] as String? ?? '',
        phone: json['phone'] as String?,
        email: json['email'] as String? ?? '',
        department: json['department'] as String?,
        profileImage: json['profile_image'] as String?,
        status: json['status'] as String? ?? 'active',
        branchName: json['branch_name'] as String?,
        joiningDate: json['joining_date'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'branch_id': branchId,
        'name': name,
        'employee_code': employeeCode,
        'role': role,
        'phone': phone,
        'email': email,
        'department': department,
        'profile_image': profileImage,
        'status': status,
        'branch_name': branchName,
        'joining_date': joiningDate,
      };

  static int _parseInt(dynamic v) {
    if (v is int) return v;
    if (v is double) return v.toInt();
    if (v is String) return int.tryParse(v) ?? 0;
    return 0;
  }

  bool get isSuperAdmin => role == 'super_admin';
  bool get isBranchManager => role == 'branch_manager';
  bool get isSalesPerson => role == 'sales_person' || role == 'sales_head';
  bool get isEngineer => role == 'engineer' || role == 'service_head';
}

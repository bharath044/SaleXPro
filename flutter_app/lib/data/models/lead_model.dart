class LeadModel {
  final int? id;
  final int? branchId;
  final int? employeeId;
  final int? customerId;
  final String leadSource;
  final String? productInterest;
  final String status;
  final String? notes;
  final String? followUpDate;
  final String? customerName;
  final String? customerPhone;
  final String? employeeName;
  final String? createdAt;

  const LeadModel({
    this.id,
    this.branchId,
    this.employeeId,
    this.customerId,
    this.leadSource = 'telecall',
    this.productInterest,
    this.status = 'new',
    this.notes,
    this.followUpDate,
    this.customerName,
    this.customerPhone,
    this.employeeName,
    this.createdAt,
  });

  factory LeadModel.fromJson(Map<String, dynamic> json) => LeadModel(
        id: _parseInt(json['id']),
        branchId: _parseInt(json['branch_id']),
        employeeId: _parseInt(json['employee_id']),
        customerId: _parseInt(json['customer_id']),
        leadSource: json['lead_source'] as String? ?? 'telecall',
        productInterest: json['product_interest'] as String?,
        status: json['status'] as String? ?? 'new',
        notes: json['notes'] as String?,
        followUpDate: json['follow_up_date'] as String?,
        customerName: json['customer_name'] as String?,
        customerPhone: json['customer_phone'] as String?,
        employeeName: json['employee_name'] as String?,
        createdAt: json['created_at'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'branch_id': branchId,
        'employee_id': employeeId,
        'customer_id': customerId,
        'lead_source': leadSource,
        'product_interest': productInterest,
        'status': status,
        'notes': notes,
        'follow_up_date': followUpDate,
      };

  static int? _parseInt(dynamic v) {
    if (v == null) return null;
    if (v is int) return v;
    if (v is double) return v.toInt();
    if (v is String) return int.tryParse(v);
    return null;
  }
}

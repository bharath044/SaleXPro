class ServiceTicketModel {
  final int? id;
  final String? caseId;
  final int? branchId;
  final int? customerId;
  final int? assignedEngineer;
  final int? productId;
  final String? complaintType;
  final String? description;
  final String priority;
  final String status;
  final String? assignedAt;
  final String? resolvedAt;
  final String? closedAt;
  final double? distanceTravelled;
  final int? timeSpentMinutes;
  final String? resolutionNotes;
  final String? beforePhoto;
  final String? afterPhoto;
  final String? customerName;
  final String? engineerName;
  final String? branchName;
  final String? productName;
  final String? createdAt;

  const ServiceTicketModel({
    this.id,
    this.caseId,
    this.branchId,
    this.customerId,
    this.assignedEngineer,
    this.productId,
    this.complaintType,
    this.description,
    this.priority = 'medium',
    this.status = 'open',
    this.assignedAt,
    this.resolvedAt,
    this.closedAt,
    this.distanceTravelled,
    this.timeSpentMinutes,
    this.resolutionNotes,
    this.beforePhoto,
    this.afterPhoto,
    this.customerName,
    this.engineerName,
    this.branchName,
    this.productName,
    this.createdAt,
  });

  factory ServiceTicketModel.fromJson(Map<String, dynamic> json) =>
      ServiceTicketModel(
        id: _parseInt(json['id']),
        caseId: json['case_id'] as String?,
        branchId: _parseInt(json['branch_id']),
        customerId: _parseInt(json['customer_id']),
        assignedEngineer: _parseInt(json['assigned_engineer']),
        productId: _parseInt(json['product_id']),
        complaintType: json['complaint_type'] as String?,
        description: json['description'] as String?,
        priority: json['priority'] as String? ?? 'medium',
        status: json['status'] as String? ?? 'open',
        assignedAt: json['assigned_at'] as String?,
        resolvedAt: json['resolved_at'] as String?,
        closedAt: json['closed_at'] as String?,
        distanceTravelled: _parseDouble(json['distance_travelled']),
        timeSpentMinutes: _parseInt(json['time_spent_minutes']),
        resolutionNotes: json['resolution_notes'] as String?,
        beforePhoto: json['before_photo'] as String?,
        afterPhoto: json['after_photo'] as String?,
        customerName: json['customer_name'] as String?,
        engineerName: json['engineer_name'] as String?,
        branchName: json['branch_name'] as String?,
        productName: json['product_name'] as String?,
        createdAt: json['created_at'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'case_id': caseId,
        'branch_id': branchId,
        'customer_id': customerId,
        'assigned_engineer': assignedEngineer,
        'product_id': productId,
        'complaint_type': complaintType,
        'description': description,
        'priority': priority,
        'status': status,
        'resolution_notes': resolutionNotes,
      };

  static int? _parseInt(dynamic v) {
    if (v == null) return null;
    if (v is int) return v;
    if (v is double) return v.toInt();
    if (v is String) return int.tryParse(v);
    return null;
  }

  static double? _parseDouble(dynamic v) {
    if (v == null) return null;
    if (v is double) return v;
    if (v is int) return v.toDouble();
    if (v is String) return double.tryParse(v);
    return null;
  }

  bool get isOpen => status == 'open' || status == 'assigned' || status == 'in_progress';
  bool get isClosed => status == 'closed' || status == 'resolved';
}

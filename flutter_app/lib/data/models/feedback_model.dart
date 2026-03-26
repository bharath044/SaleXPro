class FeedbackModel {
  final int? id;
  final int? branchId;
  final int? customerId;
  final int? ticketId;
  final int? employeeId;
  final int rating;
  final String? comments;
  final String feedbackType;
  final String? customerName;
  final String? employeeName;
  final String? branchName;
  final String? createdAt;

  const FeedbackModel({
    this.id,
    this.branchId,
    this.customerId,
    this.ticketId,
    this.employeeId,
    required this.rating,
    this.comments,
    this.feedbackType = 'service',
    this.customerName,
    this.employeeName,
    this.branchName,
    this.createdAt,
  });

  factory FeedbackModel.fromJson(Map<String, dynamic> json) => FeedbackModel(
        id: _parseInt(json['id']),
        branchId: _parseInt(json['branch_id']),
        customerId: _parseInt(json['customer_id']),
        ticketId: _parseInt(json['ticket_id']),
        employeeId: _parseInt(json['employee_id']),
        rating: _parseInt(json['rating']) ?? 0,
        comments: json['comments'] as String?,
        feedbackType: json['feedback_type'] as String? ?? 'service',
        customerName: json['customer_name'] as String?,
        employeeName: json['employee_name'] as String?,
        branchName: json['branch_name'] as String?,
        createdAt: json['created_at'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'branch_id': branchId,
        'customer_id': customerId,
        'ticket_id': ticketId,
        'employee_id': employeeId,
        'rating': rating,
        'comments': comments,
        'feedback_type': feedbackType,
      };

  static int? _parseInt(dynamic v) {
    if (v == null) return null;
    if (v is int) return v;
    if (v is double) return v.toInt();
    if (v is String) return int.tryParse(v);
    return null;
  }
}

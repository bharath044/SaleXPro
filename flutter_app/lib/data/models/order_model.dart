class OrderModel {
  final int? id;
  final int? branchId;
  final int? employeeId;
  final int? customerId;
  final int? productId;
  final String? orderDate;
  final double amount;
  final double discount;
  final double finalAmount;
  final int creditDays;
  final String paymentStatus;
  final String? deliveryDate;
  final int warrantyDays;
  final String? warrantyEndDate;
  final String status;
  final String? notes;
  final String? customerName;
  final String? productName;
  final String? employeeName;
  final String? branchName;
  final String? createdAt;

  const OrderModel({
    this.id,
    this.branchId,
    this.employeeId,
    this.customerId,
    this.productId,
    this.orderDate,
    this.amount = 0,
    this.discount = 0,
    this.finalAmount = 0,
    this.creditDays = 0,
    this.paymentStatus = 'pending',
    this.deliveryDate,
    this.warrantyDays = 365,
    this.warrantyEndDate,
    this.status = 'pending',
    this.notes,
    this.customerName,
    this.productName,
    this.employeeName,
    this.branchName,
    this.createdAt,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) => OrderModel(
        id: _parseInt(json['id']),
        branchId: _parseInt(json['branch_id']),
        employeeId: _parseInt(json['employee_id']),
        customerId: _parseInt(json['customer_id']),
        productId: _parseInt(json['product_id']),
        orderDate: json['order_date'] as String?,
        amount: _parseDouble(json['amount']) ?? 0,
        discount: _parseDouble(json['discount']) ?? 0,
        finalAmount: _parseDouble(json['final_amount']) ?? 0,
        creditDays: _parseInt(json['credit_days']) ?? 0,
        paymentStatus: json['payment_status'] as String? ?? 'pending',
        deliveryDate: json['delivery_date'] as String?,
        warrantyDays: _parseInt(json['warranty_days']) ?? 365,
        warrantyEndDate: json['warranty_end_date'] as String?,
        status: json['status'] as String? ?? 'pending',
        notes: json['notes'] as String?,
        customerName: json['customer_name'] as String?,
        productName: json['product_name'] as String?,
        employeeName: json['employee_name'] as String?,
        branchName: json['branch_name'] as String?,
        createdAt: json['created_at'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'branch_id': branchId,
        'employee_id': employeeId,
        'customer_id': customerId,
        'product_id': productId,
        'order_date': orderDate,
        'amount': amount,
        'discount': discount,
        'final_amount': finalAmount,
        'credit_days': creditDays,
        'payment_status': paymentStatus,
        'warranty_days': warrantyDays,
        'status': status,
        'notes': notes,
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
}

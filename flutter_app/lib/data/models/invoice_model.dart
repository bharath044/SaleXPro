class InvoiceModel {
  final int? id;
  final int? branchId;
  final int? customerId;
  final int? subscriberId;
  final String? invoiceNumber;
  final String? invoiceDate;
  final String? dueDate;
  final double amount;
  final double paidAmount;
  final String status;
  final String? paymentMethod;
  final String? paymentDate;
  final String? notes;
  final String? customerName;
  final String? customerPhone;
  final String? branchName;
  final String? createdAt;

  const InvoiceModel({
    this.id,
    this.branchId,
    this.customerId,
    this.subscriberId,
    this.invoiceNumber,
    this.invoiceDate,
    this.dueDate,
    this.amount = 0,
    this.paidAmount = 0,
    this.status = 'pending',
    this.paymentMethod,
    this.paymentDate,
    this.notes,
    this.customerName,
    this.customerPhone,
    this.branchName,
    this.createdAt,
  });

  factory InvoiceModel.fromJson(Map<String, dynamic> json) => InvoiceModel(
        id: _parseInt(json['id']),
        branchId: _parseInt(json['branch_id']),
        customerId: _parseInt(json['customer_id']),
        subscriberId: _parseInt(json['subscriber_id']),
        invoiceNumber: json['invoice_number'] as String?,
        invoiceDate: json['invoice_date'] as String?,
        dueDate: json['due_date'] as String?,
        amount: _parseDouble(json['amount']) ?? 0,
        paidAmount: _parseDouble(json['paid_amount']) ?? 0,
        status: json['status'] as String? ?? 'pending',
        paymentMethod: json['payment_method'] as String?,
        paymentDate: json['payment_date'] as String?,
        notes: json['notes'] as String?,
        customerName: json['customer_name'] as String?,
        customerPhone: json['customer_phone'] as String?,
        branchName: json['branch_name'] as String?,
        createdAt: json['created_at'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'branch_id': branchId,
        'customer_id': customerId,
        'subscriber_id': subscriberId,
        'invoice_number': invoiceNumber,
        'invoice_date': invoiceDate,
        'due_date': dueDate,
        'amount': amount,
        'paid_amount': paidAmount,
        'status': status,
        'payment_method': paymentMethod,
        'payment_date': paymentDate,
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

  double get balanceDue => amount - paidAmount;
  bool get isPaid => status == 'paid';
  bool get isOverdue => status == 'overdue';
}

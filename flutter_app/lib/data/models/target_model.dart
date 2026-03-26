class TargetModel {
  final int? id;
  final int? branchId;
  final int? employeeId;
  final String targetType;
  final String periodType;
  final String? periodValue;
  final double targetValue;
  final double achieved;
  final String? employeeName;
  final String? branchName;

  const TargetModel({
    this.id,
    this.branchId,
    this.employeeId,
    required this.targetType,
    this.periodType = 'monthly',
    this.periodValue,
    required this.targetValue,
    this.achieved = 0,
    this.employeeName,
    this.branchName,
  });

  factory TargetModel.fromJson(Map<String, dynamic> json) => TargetModel(
        id: _parseInt(json['id']),
        branchId: _parseInt(json['branch_id']),
        employeeId: _parseInt(json['employee_id']),
        targetType: json['target_type'] as String? ?? 'revenue',
        periodType: json['period_type'] as String? ?? 'monthly',
        periodValue: json['period_value'] as String?,
        targetValue: _parseDouble(json['target_value']) ?? 0,
        achieved: _parseDouble(json['achieved']) ?? 0,
        employeeName: json['employee_name'] as String?,
        branchName: json['branch_name'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'branch_id': branchId,
        'employee_id': employeeId,
        'target_type': targetType,
        'period_type': periodType,
        'period_value': periodValue,
        'target_value': targetValue,
        'achieved': achieved,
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

  double get achievedPercent =>
      targetValue > 0 ? ((achieved / targetValue) * 100).clamp(0, 100) : 0;
  double get remaining => (targetValue - achieved).clamp(0, double.infinity);
  bool get isAchieved => achieved >= targetValue;
}

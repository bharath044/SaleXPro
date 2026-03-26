class AdminDashboardModel {
  final int totalBranches;
  final double totalRevenue;
  final int totalEmployees;
  final int totalCustomers;
  final int openTickets;
  final int todayAttendance;
  final List<BranchRevenueModel> branchRevenue;
  final List<MonthlyRevenueModel> monthlyRevenue;
  final List<TicketStatusModel> ticketStatus;

  const AdminDashboardModel({
    required this.totalBranches,
    required this.totalRevenue,
    required this.totalEmployees,
    required this.totalCustomers,
    required this.openTickets,
    required this.todayAttendance,
    required this.branchRevenue,
    required this.monthlyRevenue,
    required this.ticketStatus,
  });

  factory AdminDashboardModel.fromJson(Map<String, dynamic> json) =>
      AdminDashboardModel(
        totalBranches: _parseInt(json['total_branches'] ?? json['totalBranches']) ?? 0,
        totalRevenue: _parseDouble(json['total_revenue'] ?? json['totalRevenue']) ?? 0,
        totalEmployees: _parseInt(json['total_employees'] ?? json['totalEmployees']) ?? 0,
        totalCustomers: _parseInt(json['total_customers'] ?? json['totalCustomers']) ?? 0,
        openTickets: _parseInt(json['open_tickets'] ?? json['openTickets']) ?? 0,
        todayAttendance: _parseInt(json['today_attendance'] ?? json['todayAttendance']) ?? 0,
        branchRevenue: (json['branch_revenue'] ?? json['branchRevenue'] as List? ?? [])
            .map<BranchRevenueModel>((e) => BranchRevenueModel.fromJson(e))
            .toList(),
        monthlyRevenue: (json['monthly_revenue'] ?? json['monthlyRevenue'] as List? ?? [])
            .map<MonthlyRevenueModel>((e) => MonthlyRevenueModel.fromJson(e))
            .toList(),
        ticketStatus: (json['ticket_status'] ?? json['ticketStatus'] as List? ?? [])
            .map<TicketStatusModel>((e) => TicketStatusModel.fromJson(e))
            .toList(),
      );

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

class BranchRevenueModel {
  final String branchName;
  final double revenue;
  final int ticketCount;
  final int employeeCount;

  const BranchRevenueModel({
    required this.branchName,
    required this.revenue,
    required this.ticketCount,
    required this.employeeCount,
  });

  factory BranchRevenueModel.fromJson(Map<String, dynamic> json) =>
      BranchRevenueModel(
        branchName: json['branch_name'] ?? json['branchName'] ?? '',
        revenue: _parseDouble(json['revenue']) ?? 0,
        ticketCount: _parseInt(json['ticket_count'] ?? json['ticketCount']) ?? 0,
        employeeCount: _parseInt(json['employee_count'] ?? json['employeeCount']) ?? 0,
      );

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

class MonthlyRevenueModel {
  final String month;
  final double revenue;
  final int orders;

  const MonthlyRevenueModel({
    required this.month,
    required this.revenue,
    required this.orders,
  });

  factory MonthlyRevenueModel.fromJson(Map<String, dynamic> json) =>
      MonthlyRevenueModel(
        month: json['month'] as String? ?? '',
        revenue: _parseDouble(json['revenue']) ?? 0,
        orders: _parseInt(json['orders']) ?? 0,
      );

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

class TicketStatusModel {
  final String status;
  final int count;

  const TicketStatusModel({required this.status, required this.count});

  factory TicketStatusModel.fromJson(Map<String, dynamic> json) =>
      TicketStatusModel(
        status: json['status'] as String? ?? '',
        count: _parseInt(json['count']) ?? 0,
      );

  static int? _parseInt(dynamic v) {
    if (v == null) return null;
    if (v is int) return v;
    if (v is double) return v.toInt();
    if (v is String) return int.tryParse(v);
    return null;
  }
}

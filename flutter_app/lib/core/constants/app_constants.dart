class AppConstants {
  // API
  // 10.0.2.2 = Android Emulator → Host machine localhost
  // Change to your PC's IP (e.g. 192.168.1.37) when using a real device
  static const String baseUrl = 'http://10.0.2.2:3000/api/v1';

  // Token Keys
  static const String tokenKey = 'auth_token';
  static const String userKey = 'user_data';
  static const String branchKey = 'selected_branch';

  // Roles
  static const String roleSuperAdmin = 'super_admin';
  static const String roleBranchManager = 'branch_manager';
  static const String roleSalesHead = 'sales_head';
  static const String roleSalesPerson = 'sales_person';
  static const String roleServiceHead = 'service_head';
  static const String roleEngineer = 'engineer';
  static const String roleAccounts = 'accounts';
  static const String roleTelecaller = 'telecaller';

  // Attendance
  static const double attendanceRadiusMeters = 200;

  // Pagination
  static const int defaultPageSize = 20;

  // Map
  static const double defaultMapZoom = 14.0;
}

class ApiEndpoints {
  // Auth
  static const String login = '/auth/login';
  static const String logout = '/auth/logout';
  static const String profile = '/auth/profile';

  // Branch
  static const String branches = '/branches';

  // Employees
  static const String employees = '/employees';

  // Attendance
  static const String attendanceCheckIn = '/attendance/check-in';
  static const String attendanceCheckOut = '/attendance/check-out';
  static const String attendanceHistory = '/attendance/history';

  // Customers
  static const String customers = '/customers';

  // Sales
  static const String leads = '/sales/leads';
  static const String visits = '/sales/visits';
  static const String orders = '/sales/orders';

  // Service
  static const String tickets = '/service/tickets';
  static const String ticketAssign = '/service/tickets/assign';

  // ISP
  static const String subscribers = '/isp/subscribers';
  static const String billing = '/billing';

  // Targets
  static const String targets = '/targets';
  static const String performance = '/performance';

  // Feedback
  static const String feedback = '/feedback';

  // Dashboard
  static const String adminDashboard = '/dashboard/admin';
  static const String branchDashboard = '/dashboard/branch';
  static const String salesDashboard = '/dashboard/sales';
  static const String serviceDashboard = '/dashboard/service';
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../presentation/screens/auth/login_screen.dart';
import '../../presentation/screens/main_shell.dart';
import '../../presentation/screens/dashboard/admin_dashboard_screen.dart';
import '../../presentation/screens/dashboard/sales_dashboard_screen.dart';
import '../../presentation/screens/dashboard/service_dashboard_screen.dart';
import '../../presentation/screens/branch/branch_dashboard_screen.dart';
import '../../presentation/screens/attendance/attendance_screen.dart';
import '../../presentation/screens/sales/leads_screen.dart';
import '../../presentation/screens/sales/sales_entry_screen.dart';
import '../../presentation/screens/service/tickets_screen.dart';
import '../../presentation/screens/service/ticket_detail_screen.dart';
import '../../presentation/screens/customers/customers_list_screen.dart';
import '../../presentation/screens/customers/customer_detail_screen.dart';
import '../../presentation/screens/billing/billing_screen.dart';
import '../../presentation/screens/feedback/feedback_screen.dart';
import '../../presentation/screens/targets/targets_screen.dart';
import '../../presentation/screens/profile/profile_screen.dart';
import '../../presentation/screens/tracking/live_tracking_screen.dart';
import '../../presentation/screens/employees/employee_management_screen.dart';
import '../../presentation/screens/employees/add_edit_employee_screen.dart';
import '../../presentation/screens/customer_portal/customer_home_screen.dart';
import '../../presentation/screens/customer_portal/raise_complaint_screen.dart';
import '../../presentation/providers/auth_provider.dart';

class AppRoutes {
  static const String login = '/login';
  static const String adminDashboard = '/dashboard/admin';
  static const String branchDashboard = '/dashboard/branch';
  static const String salesDashboard = '/dashboard/sales';
  static const String serviceDashboard = '/dashboard/service';
  static const String attendance = '/attendance';
  static const String leads = '/sales/leads';
  static const String salesEntry = '/sales/entry';
  static const String tickets = '/service/tickets';
  static const String ticketDetail = '/service/tickets/:id';
  static const String customers = '/customers';
  static const String customerDetail = '/customers/:id';
  static const String billing = '/billing';
  static const String feedback = '/feedback';
  static const String targets = '/targets';
  static const String profile = '/profile';
  static const String tracking = '/tracking';
  static const String employees = '/employees';
  static const String addEmployee = '/employees/add';
  static const String editEmployee = '/employees/edit/:id';

  // Customer Portal
  static const String customerHome = '/customer/home';
  static const String customerRaise = '/customer/raise';
}

class _AuthListenable extends ChangeNotifier {
  _AuthListenable(Ref ref) {
    ref.listen(authProvider, (_, __) => notifyListeners());
  }
}

final appRouterProvider = Provider<GoRouter>((ref) {
  final authListenable = _AuthListenable(ref);

  return GoRouter(
    initialLocation: AppRoutes.login,
    refreshListenable: authListenable,
    redirect: (context, state) {
      final authState = ref.read(authProvider);
      final isLoggedIn = authState.isAuthenticated;
      final location = state.matchedLocation;
      final isLoginPage = location == AppRoutes.login;

      // Customer portal routes are always open — no auth required
      if (location.startsWith('/customer')) return null;

      if (!isLoggedIn) return isLoginPage ? null : AppRoutes.login;

      if (isLoggedIn && isLoginPage) {
        final role = authState.user?.role ?? '';
        switch (role) {
          case 'super_admin':    return AppRoutes.adminDashboard;
          case 'branch_manager': return AppRoutes.branchDashboard;
          case 'sales_head':
          case 'sales_person':   return AppRoutes.salesDashboard;
          case 'service_head':
          case 'engineer':       return AppRoutes.serviceDashboard;
          case 'accounts':       return AppRoutes.billing;
          case 'telecaller':     return AppRoutes.leads;
          default:               return AppRoutes.adminDashboard;
        }
      }
      return null;
    },
    routes: [
      // Login (no shell)
      GoRoute(path: AppRoutes.login, builder: (_, __) => const LoginScreen()),

      // Customer portal (no auth guard — open to all)
      GoRoute(path: AppRoutes.customerHome, builder: (_, __) => const CustomerHomeScreen()),
      GoRoute(path: AppRoutes.customerRaise, builder: (_, __) => const RaiseComplaintScreen()),

      // Profile (no shell — full screen)
      GoRoute(path: AppRoutes.profile, builder: (_, __) => const ProfileScreen()),

      // Main Shell with Bottom Nav
      ShellRoute(
        builder: (context, state, child) => MainShell(child: child),
        routes: [
          GoRoute(path: AppRoutes.adminDashboard,   builder: (_, __) => const AdminDashboardScreen()),
          GoRoute(path: AppRoutes.branchDashboard,  builder: (_, __) => const BranchDashboardScreen()),
          GoRoute(path: AppRoutes.salesDashboard,   builder: (_, __) => const SalesDashboardScreen()),
          GoRoute(path: AppRoutes.serviceDashboard, builder: (_, __) => const ServiceDashboardScreen()),
          GoRoute(path: AppRoutes.attendance,       builder: (_, __) => const AttendanceScreen()),
          GoRoute(path: AppRoutes.leads,            builder: (_, __) => const LeadsScreen()),
          GoRoute(path: AppRoutes.salesEntry,       builder: (_, __) => const SalesEntryScreen()),
          GoRoute(path: AppRoutes.tickets,          builder: (_, __) => const TicketsScreen()),
          GoRoute(
            path: AppRoutes.ticketDetail,
            builder: (_, state) => TicketDetailScreen(ticketId: state.pathParameters['id']!),
          ),
          GoRoute(path: AppRoutes.customers,        builder: (_, __) => const CustomersListScreen()),
          GoRoute(
            path: AppRoutes.customerDetail,
            builder: (_, state) => CustomerDetailScreen(customerId: state.pathParameters['id']!),
          ),
          GoRoute(path: AppRoutes.billing,          builder: (_, __) => const BillingScreen()),
          GoRoute(path: AppRoutes.feedback,         builder: (_, __) => const FeedbackScreen()),
          GoRoute(path: AppRoutes.targets,          builder: (_, __) => const TargetsScreen()),
          GoRoute(path: AppRoutes.tracking,         builder: (_, __) => const LiveTrackingScreen()),
          GoRoute(path: AppRoutes.employees,        builder: (_, __) => const EmployeeManagementScreen()),
          GoRoute(path: AppRoutes.addEmployee,      builder: (_, __) => const AddEditEmployeeScreen()),
          GoRoute(
            path: AppRoutes.editEmployee,
            builder: (_, state) =>
                AddEditEmployeeScreen(employeeId: state.pathParameters['id']),
          ),
        ],
      ),
    ],
  );
});

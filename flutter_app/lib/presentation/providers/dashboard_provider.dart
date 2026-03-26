import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_constants.dart';
import '../../core/services/api_service.dart';
import '../../data/models/dashboard_model.dart';

class DashboardState {
  final AdminDashboardModel? adminData;
  final bool isLoading;
  final String? error;

  const DashboardState({this.adminData, this.isLoading = false, this.error});

  DashboardState copyWith({
    AdminDashboardModel? adminData,
    bool? isLoading,
    String? error,
  }) =>
      DashboardState(
        adminData: adminData ?? this.adminData,
        isLoading: isLoading ?? this.isLoading,
        error: error,
      );
}

class DashboardNotifier extends StateNotifier<DashboardState> {
  final ApiService _api = ApiService();

  DashboardNotifier() : super(const DashboardState()) {
    fetchAdminDashboard();
  }

  Future<void> fetchAdminDashboard() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final response = await _api.get(ApiEndpoints.adminDashboard);
      state = state.copyWith(
        adminData: AdminDashboardModel.fromJson(response.data),
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: 'Failed to load dashboard');
    }
  }
}

final dashboardProvider = StateNotifierProvider<DashboardNotifier, DashboardState>(
  (ref) => DashboardNotifier(),
);

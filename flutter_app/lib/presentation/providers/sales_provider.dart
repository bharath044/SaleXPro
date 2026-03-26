import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_constants.dart';
import '../../core/services/api_service.dart';
import '../../data/models/lead_model.dart';
import '../../data/models/order_model.dart';

// ── Sales State ─────────────────────────────────────────────────
class SalesState {
  final List<LeadModel> leads;
  final List<OrderModel> orders;
  final bool isLoading;
  final String? error;
  final String? successMessage;

  const SalesState({
    this.leads = const [],
    this.orders = const [],
    this.isLoading = false,
    this.error,
    this.successMessage,
  });

  SalesState copyWith({
    List<LeadModel>? leads,
    List<OrderModel>? orders,
    bool? isLoading,
    String? error,
    String? successMessage,
  }) =>
      SalesState(
        leads: leads ?? this.leads,
        orders: orders ?? this.orders,
        isLoading: isLoading ?? this.isLoading,
        error: error,
        successMessage: successMessage,
      );

  List<LeadModel> get newLeads => leads.where((l) => l.status == 'new').toList();
  List<LeadModel> get hotLeads =>
      leads.where((l) => l.status == 'interested' || l.status == 'negotiation').toList();
}

// ── Sales Notifier ──────────────────────────────────────────────
class SalesNotifier extends StateNotifier<SalesState> {
  final ApiService _api = ApiService();

  SalesNotifier() : super(const SalesState()) {
    fetchLeads();
  }

  Future<void> fetchLeads({String? status}) async {
    state = state.copyWith(isLoading: true);
    try {
      final response = await _api.get(
        ApiEndpoints.leads,
        params: {if (status != null) 'status': status},
      );
      final list = (response.data as List).map((e) => LeadModel.fromJson(e)).toList();
      state = state.copyWith(leads: list, isLoading: false);
    } catch (_) {
      state = state.copyWith(isLoading: false, error: 'Failed to load leads');
    }
  }

  Future<void> fetchOrders() async {
    state = state.copyWith(isLoading: true);
    try {
      final response = await _api.get(ApiEndpoints.orders);
      final list = (response.data as List).map((e) => OrderModel.fromJson(e)).toList();
      state = state.copyWith(orders: list, isLoading: false);
    } catch (_) {
      state = state.copyWith(isLoading: false);
    }
  }

  Future<bool> createLead(Map<String, dynamic> data) async {
    state = state.copyWith(isLoading: true);
    try {
      await _api.post(ApiEndpoints.leads, data: data);
      await fetchLeads();
      state = state.copyWith(isLoading: false, successMessage: 'Lead added!');
      return true;
    } catch (_) {
      state = state.copyWith(isLoading: false, error: 'Failed to create lead');
      return false;
    }
  }

  Future<bool> updateLeadStatus(int leadId, String status) async {
    try {
      await _api.put('${ApiEndpoints.leads}/$leadId', data: {'status': status});
      await fetchLeads();
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> createOrder(Map<String, dynamic> data) async {
    state = state.copyWith(isLoading: true);
    try {
      await _api.post(ApiEndpoints.orders, data: data);
      await fetchOrders();
      state = state.copyWith(isLoading: false, successMessage: 'Order created!');
      return true;
    } catch (_) {
      state = state.copyWith(isLoading: false, error: 'Failed to create order');
      return false;
    }
  }
}

final salesProvider = StateNotifierProvider<SalesNotifier, SalesState>(
  (ref) => SalesNotifier(),
);

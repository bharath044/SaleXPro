import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_constants.dart';
import '../../core/services/api_service.dart';
import '../../data/models/service_ticket_model.dart';

class ServiceState {
  final List<ServiceTicketModel> tickets;
  final List<ServiceTicketModel> myTickets;
  final bool isLoading;
  final String? error;
  final String? successMessage;

  const ServiceState({
    this.tickets = const [],
    this.myTickets = const [],
    this.isLoading = false,
    this.error,
    this.successMessage,
  });

  ServiceState copyWith({
    List<ServiceTicketModel>? tickets,
    List<ServiceTicketModel>? myTickets,
    bool? isLoading,
    String? error,
    String? successMessage,
  }) =>
      ServiceState(
        tickets: tickets ?? this.tickets,
        myTickets: myTickets ?? this.myTickets,
        isLoading: isLoading ?? this.isLoading,
        error: error,
        successMessage: successMessage,
      );

  List<ServiceTicketModel> get openTickets =>
      tickets.where((t) => t.isOpen).toList();
  List<ServiceTicketModel> get closedTickets =>
      tickets.where((t) => t.isClosed).toList();
}

class ServiceNotifier extends StateNotifier<ServiceState> {
  final ApiService _api = ApiService();

  ServiceNotifier() : super(const ServiceState()) {
    fetchTickets();
  }

  Future<void> fetchTickets({String? status}) async {
    state = state.copyWith(isLoading: true);
    try {
      final response = await _api.get(
        ApiEndpoints.tickets,
        params: {if (status != null) 'status': status},
      );
      final list = (response.data as List)
          .map((e) => ServiceTicketModel.fromJson(e))
          .toList();
      state = state.copyWith(tickets: list, isLoading: false);
    } catch (_) {
      state = state.copyWith(isLoading: false, error: 'Failed to load tickets');
    }
  }

  Future<bool> createTicket(Map<String, dynamic> data) async {
    state = state.copyWith(isLoading: true);
    try {
      await _api.post(ApiEndpoints.tickets, data: data);
      await fetchTickets();
      state = state.copyWith(
          isLoading: false, successMessage: 'Ticket created successfully!');
      return true;
    } catch (_) {
      state = state.copyWith(isLoading: false, error: 'Failed to create ticket');
      return false;
    }
  }

  Future<bool> assignEngineer(int ticketId, int engineerId) async {
    try {
      await _api.post('${ApiEndpoints.tickets}/$ticketId/assign',
          data: {'engineer_id': engineerId});
      await fetchTickets();
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> closeTicket(int ticketId, String resolutionNotes) async {
    try {
      await _api.post('${ApiEndpoints.tickets}/$ticketId/close',
          data: {'resolution_notes': resolutionNotes});
      await fetchTickets();
      return true;
    } catch (_) {
      return false;
    }
  }
}

final serviceProvider = StateNotifierProvider<ServiceNotifier, ServiceState>(
  (ref) => ServiceNotifier(),
);

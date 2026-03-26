import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import '../../core/constants/app_constants.dart';
import '../../core/services/api_service.dart';
import '../../data/models/attendance_model.dart';

// ── Attendance State ─────────────────────────────────────────────
class AttendanceState {
  final AttendanceModel? todayRecord;
  final List<AttendanceModel> history;
  final bool isLoading;
  final String? error;
  final String? successMessage;

  const AttendanceState({
    this.todayRecord,
    this.history = const [],
    this.isLoading = false,
    this.error,
    this.successMessage,
  });

  bool get isCheckedIn =>
      todayRecord != null && todayRecord!.checkInTime != null;
  bool get isCheckedOut =>
      todayRecord != null && todayRecord!.checkOutTime != null;

  AttendanceState copyWith({
    AttendanceModel? todayRecord,
    List<AttendanceModel>? history,
    bool? isLoading,
    String? error,
    String? successMessage,
  }) =>
      AttendanceState(
        todayRecord: todayRecord ?? this.todayRecord,
        history: history ?? this.history,
        isLoading: isLoading ?? this.isLoading,
        error: error,
        successMessage: successMessage,
      );
}

// ── Attendance Notifier ──────────────────────────────────────────
class AttendanceNotifier extends StateNotifier<AttendanceState> {
  final ApiService _api = ApiService();

  AttendanceNotifier() : super(const AttendanceState()) {
    fetchTodayStatus();
  }

  Future<void> fetchTodayStatus() async {
    try {
      final response = await _api.get(ApiEndpoints.attendanceCheckIn.replaceAll('check-in', 'today'));
      if (response.data != null && response.data['checked_in'] != false) {
        state = state.copyWith(
          todayRecord: AttendanceModel.fromJson(response.data),
        );
      }
    } catch (_) {}
  }

  Future<bool> checkIn({
    required double lat,
    required double lng,
    required String imagePath,
    String? deviceInfo,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final formData = FormData.fromMap({
        'lat': lat.toString(),
        'lng': lng.toString(),
        'device_info': deviceInfo ?? '',
        'selfie': await MultipartFile.fromFile(imagePath, filename: 'selfie.jpg'),
      });
      final response = await _api.uploadFile(ApiEndpoints.attendanceCheckIn, formData);
      await fetchTodayStatus();
      state = state.copyWith(
        isLoading: false,
        successMessage: 'Checked in successfully!',
      );
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: 'Check-in failed. Try again.');
      return false;
    }
  }

  Future<bool> checkOut({
    required double lat,
    required double lng,
    required String imagePath,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final formData = FormData.fromMap({
        'lat': lat.toString(),
        'lng': lng.toString(),
        'selfie': await MultipartFile.fromFile(imagePath, filename: 'checkout.jpg'),
      });
      await _api.uploadFile(ApiEndpoints.attendanceCheckOut, formData);
      await fetchTodayStatus();
      state = state.copyWith(
        isLoading: false,
        successMessage: 'Checked out successfully!',
      );
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: 'Check-out failed. Try again.');
      return false;
    }
  }

  Future<void> fetchHistory({String? fromDate, String? toDate}) async {
    state = state.copyWith(isLoading: true);
    try {
      final response = await _api.get(
        ApiEndpoints.attendanceHistory,
        params: {
          if (fromDate != null) 'from_date': fromDate,
          if (toDate != null) 'to_date': toDate,
        },
      );
      final list = (response.data as List)
          .map((e) => AttendanceModel.fromJson(e))
          .toList();
      state = state.copyWith(history: list, isLoading: false);
    } catch (_) {
      state = state.copyWith(isLoading: false);
    }
  }
}

// ── Providers ────────────────────────────────────────────────────
final attendanceProvider =
    StateNotifierProvider<AttendanceNotifier, AttendanceState>(
  (ref) => AttendanceNotifier(),
);

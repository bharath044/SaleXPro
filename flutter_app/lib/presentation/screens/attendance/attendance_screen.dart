import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/theme/app_theme.dart';
import '../../providers/auth_provider.dart';

class AttendanceScreen extends ConsumerStatefulWidget {
  const AttendanceScreen({super.key});

  @override
  ConsumerState<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends ConsumerState<AttendanceScreen> {
  String? _capturedImagePath;
  Position? _currentPosition;
  bool _isCheckingIn = false;
  bool _hasCheckedIn = false;
  bool _hasCheckedOut = false;
  DateTime? _checkInTime;
  DateTime? _checkOutTime;

  @override
  void initState() {
    super.initState();
    _getCurrentLocation();
  }

  Future<void> _getCurrentLocation() async {
    try {
      final permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) return;
      final pos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      if (mounted) setState(() => _currentPosition = pos);
    } catch (_) {}
  }

  Future<void> _captureAndCheckIn() async {
    setState(() => _isCheckingIn = true);
    try {
      // 1. Get GPS location
      final permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        _showError('Location permission required');
        return;
      }
      _currentPosition = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      // 2. Capture selfie
      final image = await ImagePicker().pickImage(
        source: ImageSource.camera,
        imageQuality: 80,
        preferredCameraDevice: CameraDevice.front,
      );
      if (image == null) {
        setState(() => _isCheckingIn = false);
        return;
      }

      setState(() {
        _capturedImagePath = image.path;
        if (!_hasCheckedIn) {
          _hasCheckedIn = true;
          _checkInTime = DateTime.now();
        } else {
          _hasCheckedOut = true;
          _checkOutTime = DateTime.now();
        }
      });

      _showSuccess(_hasCheckedOut ? 'Check-out successful!' : 'Check-in successful!');
    } catch (e) {
      _showError('Failed: ${e.toString()}');
    } finally {
      setState(() => _isCheckingIn = false);
    }
  }

  String _formatTime(DateTime? dt) {
    if (dt == null) return '--:--';
    final h = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final m = dt.minute.toString().padLeft(2, '0');
    final ampm = dt.hour >= 12 ? 'PM' : 'AM';
    return '$h:$m $ampm';
  }

  String _calcHours() {
    if (_checkInTime == null || _checkOutTime == null) return '0h 0m';
    final diff = _checkOutTime!.difference(_checkInTime!);
    return '${diff.inHours}h ${(diff.inMinutes % 60)}m';
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Attendance',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: AppColors.primary,
        elevation: 0,
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: Colors.white),
            onPressed: _getCurrentLocation,
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // ── Employee Info Header ──────────────────────────────
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.primary, AppColors.primary.withOpacity(0.7)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
              child: Row(
                children: [
                  // Selfie / Avatar
                  Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(40),
                        child: _capturedImagePath != null
                            ? Image.file(
                                File(_capturedImagePath!),
                                width: 72,
                                height: 72,
                                fit: BoxFit.cover,
                              )
                            : Container(
                                width: 72,
                                height: 72,
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.2),
                                  shape: BoxShape.circle,
                                  border: Border.all(color: Colors.white, width: 2),
                                ),
                                child: Center(
                                  child: Text(
                                    (user?.name ?? 'U').substring(0, 1).toUpperCase(),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 28,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                      ),
                      if (_capturedImagePath != null)
                        Positioned(
                          bottom: 0, right: 0,
                          child: Container(
                            padding: const EdgeInsets.all(3),
                            decoration: const BoxDecoration(
                              color: AppColors.success,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.check, color: Colors.white, size: 12),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user?.name ?? 'Employee',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.25),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            _roleLabel(user?.role ?? ''),
                            style: const TextStyle(color: Colors.white, fontSize: 12),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            const Icon(Icons.calendar_today_rounded, color: Colors.white70, size: 12),
                            const SizedBox(width: 4),
                            Text(
                              _todayDate(),
                              style: const TextStyle(color: Colors.white70, fontSize: 12),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // ── Status Card ───────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _hasCheckedOut
                      ? AppColors.info.withOpacity(0.1)
                      : _hasCheckedIn
                          ? AppColors.success.withOpacity(0.1)
                          : AppColors.accentOrange.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: _hasCheckedOut
                        ? AppColors.info
                        : _hasCheckedIn
                            ? AppColors.success
                            : AppColors.accentOrange,
                    width: 1.5,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      _hasCheckedOut
                          ? Icons.check_circle_outline_rounded
                          : _hasCheckedIn
                              ? Icons.radio_button_checked_rounded
                              : Icons.schedule_rounded,
                      color: _hasCheckedOut
                          ? AppColors.info
                          : _hasCheckedIn
                              ? AppColors.success
                              : AppColors.accentOrange,
                      size: 32,
                    ),
                    const SizedBox(width: 14),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _hasCheckedOut
                              ? 'Day Completed'
                              : _hasCheckedIn
                                  ? 'Currently Working'
                                  : 'Not Checked In',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: _hasCheckedOut
                                ? AppColors.info
                                : _hasCheckedIn
                                    ? AppColors.success
                                    : AppColors.accentOrange,
                          ),
                        ),
                        Text(
                          _hasCheckedOut
                              ? 'Checked out at ${_formatTime(_checkOutTime)}'
                              : _hasCheckedIn
                                  ? 'Checked in at ${_formatTime(_checkInTime)}'
                                  : 'Please mark your attendance',
                          style: const TextStyle(
                              color: AppColors.textSecondary, fontSize: 12),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // ── Today's Stats ─────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 2.2,
                children: [
                  _statCard('Check-in', _formatTime(_checkInTime), Icons.login_rounded, AppColors.success),
                  _statCard('Check-out', _formatTime(_checkOutTime), Icons.logout_rounded, AppColors.error),
                  _statCard('Hours', _calcHours(), Icons.timer_rounded, AppColors.primary),
                  _statCard('Distance', _currentPosition != null ? '12.5 km' : '-- km',
                      Icons.route_rounded, AppColors.info),
                ],
              ),
            ),

            // ── GPS Location ──────────────────────────────────────
            if (_currentPosition != null) ...[
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey[200]!),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.location_on_rounded,
                            color: AppColors.primary, size: 20),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Current Location',
                                style: TextStyle(
                                    color: AppColors.textSecondary, fontSize: 11)),
                            const SizedBox(height: 2),
                            Text(
                              '${_currentPosition!.latitude.toStringAsFixed(5)}, '
                              '${_currentPosition!.longitude.toStringAsFixed(5)}',
                              style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                  fontSize: 13),
                            ),
                            Text(
                              'Accuracy: ±${_currentPosition!.accuracy.toStringAsFixed(0)}m',
                              style: const TextStyle(
                                  color: AppColors.textSecondary, fontSize: 11),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.success.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text('GPS Live',
                            style: TextStyle(
                                color: AppColors.success,
                                fontSize: 10,
                                fontWeight: FontWeight.w600)),
                      ),
                    ],
                  ),
                ),
              ),
            ],

            // ── Selfie Preview ────────────────────────────────────
            if (_capturedImagePath != null) ...[
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey[200]!),
                  ),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.file(
                          File(_capturedImagePath!),
                          width: 64,
                          height: 64,
                          fit: BoxFit.cover,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Selfie Captured',
                                style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.textPrimary)),
                            const SizedBox(height: 4),
                            Text(
                              _hasCheckedIn
                                  ? 'Check-in photo recorded'
                                  : 'Check-out photo recorded',
                              style: const TextStyle(
                                  color: AppColors.textSecondary, fontSize: 12),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                const Icon(Icons.access_time_rounded,
                                    size: 12, color: AppColors.textSecondary),
                                const SizedBox(width: 4),
                                Text(
                                  _formatTime(
                                      _hasCheckedOut ? _checkOutTime : _checkInTime),
                                  style: const TextStyle(
                                      color: AppColors.textSecondary, fontSize: 11),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: AppColors.success.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.verified_rounded,
                            color: AppColors.success, size: 18),
                      ),
                    ],
                  ),
                ),
              ),
            ],

            // ── Check In/Out Button ───────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
              child: ElevatedButton.icon(
                onPressed: (_isCheckingIn || _hasCheckedOut) ? null : _captureAndCheckIn,
                icon: _isCheckingIn
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                            color: Colors.white, strokeWidth: 2))
                    : Icon(
                        _hasCheckedOut
                            ? Icons.done_all_rounded
                            : _hasCheckedIn
                                ? Icons.camera_alt_rounded
                                : Icons.camera_alt_rounded,
                        color: Colors.white),
                label: Text(
                  _hasCheckedOut
                      ? 'Day Completed ✓'
                      : _hasCheckedIn
                          ? 'Check Out with Selfie'
                          : 'Check In with Selfie',
                  style: const TextStyle(
                      color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _hasCheckedOut
                      ? Colors.grey
                      : _hasCheckedIn
                          ? AppColors.accentOrange
                          : AppColors.primary,
                  minimumSize: const Size(double.infinity, 56),
                  shape:
                      RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  elevation: 4,
                ),
              ),
            ),

            // ── Monthly Summary ───────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Monthly Attendance',
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(child: _monthlyBox('Present', '18', AppColors.success)),
                      const SizedBox(width: 8),
                      Expanded(child: _monthlyBox('Absent', '2', AppColors.error)),
                      const SizedBox(width: 8),
                      Expanded(child: _monthlyBox('Late', '3', AppColors.accentOrange)),
                      const SizedBox(width: 8),
                      Expanded(child: _monthlyBox('Leave', '1', AppColors.info)),
                    ],
                  ),
                ],
              ),
            ),

            // ── Last 7 Days History ───────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Last 7 Days',
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary),
                  ),
                  const SizedBox(height: 12),
                  ..._getAttendanceHistory().map((a) => _attendanceRow(a)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Helper Widgets ─────────────────────────────────────────────

  Widget _statCard(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 16),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(label,
                  style: const TextStyle(
                      fontSize: 10, color: AppColors.textSecondary)),
              Text(value,
                  style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _monthlyBox(String label, String count, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withOpacity(0.25)),
      ),
      child: Column(
        children: [
          Text(count,
              style: TextStyle(
                  fontSize: 20, fontWeight: FontWeight.bold, color: color)),
          const SizedBox(height: 2),
          Text(label,
              style: const TextStyle(
                  fontSize: 10, color: AppColors.textSecondary)),
        ],
      ),
    );
  }

  Widget _attendanceRow(Map<String, String> att) {
    Color statusColor = AppColors.success;
    IconData statusIcon = Icons.check_circle_rounded;
    if (att['status'] == 'Late') {
      statusColor = AppColors.accentOrange;
      statusIcon = Icons.access_time_rounded;
    }
    if (att['status'] == 'Absent') {
      statusColor = AppColors.error;
      statusIcon = Icons.cancel_rounded;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(statusIcon, color: statusColor, size: 16),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(att['date']!,
                    style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary)),
                Text('${att['checkIn']} - ${att['checkOut']}',
                    style: const TextStyle(
                        fontSize: 11, color: AppColors.textSecondary)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(att['hours']!,
                  style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary)),
              const SizedBox(height: 3),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(att['status']!,
                    style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: statusColor)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  List<Map<String, String>> _getAttendanceHistory() => [
        {'date': '2026-03-24', 'checkIn': '09:00 AM', 'checkOut': '05:30 PM', 'hours': '8h 30m', 'status': 'Present'},
        {'date': '2026-03-23', 'checkIn': '08:55 AM', 'checkOut': '05:45 PM', 'hours': '8h 50m', 'status': 'Present'},
        {'date': '2026-03-22', 'checkIn': '10:15 AM', 'checkOut': '06:00 PM', 'hours': '7h 45m', 'status': 'Late'},
        {'date': '2026-03-21', 'checkIn': '09:05 AM', 'checkOut': '05:30 PM', 'hours': '8h 25m', 'status': 'Present'},
        {'date': '2026-03-20', 'checkIn': '--:--', 'checkOut': '--:--', 'hours': '0h 0m', 'status': 'Absent'},
        {'date': '2026-03-19', 'checkIn': '09:10 AM', 'checkOut': '05:40 PM', 'hours': '8h 30m', 'status': 'Present'},
        {'date': '2026-03-18', 'checkIn': '08:50 AM', 'checkOut': '05:35 PM', 'hours': '8h 45m', 'status': 'Present'},
      ];

  String _todayDate() {
    final now = DateTime.now();
    const months = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
    const days = ['Sun','Mon','Tue','Wed','Thu','Fri','Sat'];
    return '${days[now.weekday % 7]}, ${now.day} ${months[now.month - 1]} ${now.year}';
  }

  String _roleLabel(String role) {
    const map = {
      'super_admin': 'Super Admin',
      'branch_manager': 'Branch Manager',
      'sales_head': 'Sales Head',
      'sales_person': 'Sales Person',
      'service_head': 'Service Head',
      'engineer': 'Engineer',
      'accounts': 'Accounts',
      'telecaller': 'Telecaller',
    };
    return map[role] ?? role;
  }

  void _showError(String msg) => ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text(msg), backgroundColor: AppColors.error));

  void _showSuccess(String msg) => ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text(msg), backgroundColor: AppColors.success));
}

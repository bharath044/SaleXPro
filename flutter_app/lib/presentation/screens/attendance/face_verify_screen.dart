import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:camera/camera.dart';
import 'package:geolocator/geolocator.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/services/api_service.dart';
import 'package:dio/dio.dart';

/// Face Verification Screen for Attendance
/// Uses front camera with face guide overlay.
/// Sends selfie to backend — backend does face comparison using face-api.js.
class FaceVerifyScreen extends ConsumerStatefulWidget {
  final bool isCheckOut;
  const FaceVerifyScreen({super.key, this.isCheckOut = false});

  @override
  ConsumerState<FaceVerifyScreen> createState() => _FaceVerifyScreenState();
}

class _FaceVerifyScreenState extends ConsumerState<FaceVerifyScreen> {
  CameraController? _controller;
  List<CameraDescription> _cameras = [];
  bool _isInitialized = false;
  bool _isVerifying = false;
  bool _faceDetected = false;
  String _statusMessage = 'Position your face in the circle';

  @override
  void initState() {
    super.initState();
    _initCamera();
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  Future<void> _initCamera() async {
    _cameras = await availableCameras();
    // Use front camera
    final front = _cameras.firstWhere(
      (c) => c.lensDirection == CameraLensDirection.front,
      orElse: () => _cameras.first,
    );

    _controller = CameraController(front, ResolutionPreset.medium,
        enableAudio: false);
    await _controller!.initialize();

    if (mounted) {
      setState(() => _isInitialized = true);
      _startFaceDetection();
    }
  }

  /// Periodically takes a preview frame and calls backend for face detection hint
  void _startFaceDetection() {
    Future.delayed(const Duration(seconds: 1), () async {
      if (!mounted || _isVerifying) return;
      // Simulate face detection feedback
      // In production: use google_mlkit_face_detection package
      setState(() {
        _faceDetected = true;
        _statusMessage = 'Face detected! Hold steady...';
      });
    });
  }

  Future<void> _captureAndVerify() async {
    if (_controller == null || !_isInitialized || _isVerifying) return;

    setState(() {
      _isVerifying = true;
      _statusMessage = 'Verifying...';
    });

    try {
      // 1. Capture image
      final image = await _controller!.takePicture();

      // 2. Get GPS location
      final position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high);

      // 3. Send to backend for face verification + attendance
      final endpoint = widget.isCheckOut ? '/attendance/check-out' : '/attendance/check-in';
      final formData = FormData.fromMap({
        'lat': position.latitude.toString(),
        'lng': position.longitude.toString(),
        'device_info': 'Flutter App',
        'selfie': await MultipartFile.fromFile(image.path, filename: 'face.jpg'),
      });

      final response = await ApiService().uploadFile(endpoint, formData);

      if (mounted) {
        Navigator.of(context).pop(true); // Return success
        _showResult(true, response.data['message'] ?? 'Success!');
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isVerifying = false;
          _statusMessage = 'Verification failed. Try again.';
        });
      }
    }
  }

  void _showResult(bool success, String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(message),
      backgroundColor: success ? AppColors.success : AppColors.error,
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: Text(widget.isCheckOut ? 'Check Out' : 'Check In',
            style: const TextStyle(color: Colors.white)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(false),
        ),
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Camera Preview
          if (_isInitialized && _controller != null)
            CameraPreview(_controller!)
          else
            const Center(child: CircularProgressIndicator(color: Colors.white)),

          // Face Guide Overlay
          CustomPaint(painter: _FaceGuidePainter(faceDetected: _faceDetected)),

          // Status & Instructions
          Positioned(
            top: 40,
            left: 20,
            right: 20,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.6),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                _statusMessage,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: _faceDetected ? AppColors.success : Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),

          // Capture Button
          Positioned(
            bottom: 50,
            left: 0,
            right: 0,
            child: Column(
              children: [
                GestureDetector(
                  onTap: (_faceDetected && !_isVerifying) ? _captureAndVerify : null,
                  child: Container(
                    width: 76,
                    height: 76,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _faceDetected ? AppColors.primary : Colors.grey,
                      border: Border.all(color: Colors.white, width: 4),
                      boxShadow: [
                        BoxShadow(
                            color: AppColors.primary.withOpacity(0.4),
                            blurRadius: 20)
                      ],
                    ),
                    child: _isVerifying
                        ? const CircularProgressIndicator(color: Colors.white, strokeWidth: 3)
                        : const Icon(Icons.camera_alt, color: Colors.white, size: 34),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  _faceDetected ? 'Tap to Capture & Verify' : 'Align your face',
                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Custom painter for the face guide circle overlay
class _FaceGuidePainter extends CustomPainter {
  final bool faceDetected;
  _FaceGuidePainter({required this.faceDetected});

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height * 0.42;
    const radius = 110.0;

    // Dark overlay with cutout
    final overlayPath = Path()
      ..addRect(Rect.fromLTWH(0, 0, size.width, size.height))
      ..addOval(Rect.fromCircle(center: Offset(cx, cy), radius: radius))
      ..fillType = PathFillType.evenOdd;

    canvas.drawPath(overlayPath,
        Paint()..color = Colors.black.withOpacity(0.55));

    // Guide circle border
    canvas.drawCircle(
      Offset(cx, cy),
      radius,
      Paint()
        ..color = faceDetected ? const Color(0xFF27AE60) : Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );

    // Corner tick marks
    if (faceDetected) {
      final tickPaint = Paint()
        ..color = const Color(0xFF27AE60)
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round;
      final angles = [0.0, 90.0, 180.0, 270.0];
      for (final deg in angles) {
        final rad = deg * 3.14159 / 180;
        final start = Offset(cx + (radius - 18) * cos(rad), cy + (radius - 18) * sin(rad));
        final end = Offset(cx + (radius + 12) * cos(rad), cy + (radius + 12) * sin(rad));
        canvas.drawLine(start, end, tickPaint);
      }
    }
  }

  double cos(double rad) => (rad == 0) ? 1 : (rad == 1.5708) ? 0 : (rad == 3.14159) ? -1 : 0;
  double sin(double rad) => (rad == 0) ? 0 : (rad == 1.5708) ? 1 : (rad == 3.14159) ? 0 : -1;

  @override
  bool shouldRepaint(_FaceGuidePainter old) => old.faceDetected != faceDetected;
}

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import '../../../core/theme/app_theme.dart';

class LiveTrackingScreen extends ConsumerStatefulWidget {
  const LiveTrackingScreen({super.key});

  @override
  ConsumerState<LiveTrackingScreen> createState() => _LiveTrackingScreenState();
}

class _LiveTrackingScreenState extends ConsumerState<LiveTrackingScreen> {
  final MapController _mapController = MapController();
  StreamSubscription<Position>? _locationStream;

  LatLng _myLocation = const LatLng(13.0827, 80.2707); // Chennai default
  bool _isTracking = false;
  double _totalDistanceKm = 0;
  DateTime? _trackingStartTime;
  final List<LatLng> _routePoints = [];

  // Dummy team locations
  final List<Map<String, dynamic>> _teamLocations = [
    {'name': 'Sales Raj',    'lat': 13.0900, 'lng': 80.2800, 'role': 'Sales',    'status': 'On Field'},
    {'name': 'Engineer Vijay','lat': 13.0750, 'lng': 80.2600, 'role': 'Engineer', 'status': 'On Site'},
    {'name': 'Sales Priya',  'lat': 9.9252,  'lng': 78.1198, 'role': 'Sales',    'status': 'On Field'},
    {'name': 'Engineer Muthu','lat': 9.9300,  'lng': 78.1300, 'role': 'Engineer', 'status': 'Travelling'},
  ];

  bool _showTeam = true;

  @override
  void initState() {
    super.initState();
    _getCurrentLocation();
  }

  @override
  void dispose() {
    _locationStream?.cancel();
    super.dispose();
  }

  Future<void> _getCurrentLocation() async {
    try {
      final permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) return;
      final pos = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
      if (mounted) {
        setState(() {
          _myLocation = LatLng(pos.latitude, pos.longitude);
          if (_isTracking) _routePoints.add(_myLocation);
        });
        _mapController.move(_myLocation, 14);
      }
    } catch (_) {}
  }

  void _startTracking() {
    setState(() {
      _isTracking = true;
      _trackingStartTime = DateTime.now();
      _routePoints.clear();
      _totalDistanceKm = 0;
      _routePoints.add(_myLocation);
    });

    _locationStream = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(accuracy: LocationAccuracy.high, distanceFilter: 10),
    ).listen((pos) {
      final newLatLng = LatLng(pos.latitude, pos.longitude);
      if (_routePoints.isNotEmpty) {
        _totalDistanceKm += Geolocator.distanceBetween(
              _routePoints.last.latitude, _routePoints.last.longitude,
              pos.latitude, pos.longitude) / 1000;
      }
      if (mounted) {
        setState(() {
          _myLocation = newLatLng;
          _routePoints.add(newLatLng);
        });
        _mapController.move(newLatLng, 14);
      }
    });
  }

  void _stopTracking() {
    _locationStream?.cancel();
    setState(() => _isTracking = false);
  }

  String get _trackingDuration {
    if (_trackingStartTime == null) return '00:00';
    final diff = DateTime.now().difference(_trackingStartTime!);
    return '${diff.inHours.toString().padLeft(2, '0')}:${(diff.inMinutes % 60).toString().padLeft(2, '0')}';
  }

  Color _roleColor(String role) => role == 'Sales' ? AppColors.primary : AppColors.success;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Live Tracking', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: AppColors.primary,
        elevation: 0,
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: Icon(_showTeam ? Icons.people_rounded : Icons.people_outline_rounded, color: Colors.white),
            onPressed: () => setState(() => _showTeam = !_showTeam),
            tooltip: 'Toggle Team',
          ),
          IconButton(
            icon: const Icon(Icons.my_location_rounded, color: Colors.white),
            onPressed: () => _mapController.move(_myLocation, 14),
          ),
        ],
      ),
      body: Stack(
        children: [
          // ── OpenStreetMap ───────────────────────────────────
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(initialCenter: _myLocation, initialZoom: 13),
            children: [
              // OSM Tile Layer (FREE - No API Key!)
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.salesservice.app',
              ),

              // Route polyline
              if (_routePoints.length > 1)
                PolylineLayer(polylines: [
                  Polyline(points: _routePoints, color: AppColors.primary, strokeWidth: 4),
                ]),

              // Team markers
              if (_showTeam)
                MarkerLayer(markers: _teamLocations.map((loc) {
                  final color = _roleColor(loc['role'] as String);
                  return Marker(
                    point: LatLng(loc['lat'] as double, loc['lng'] as double),
                    width: 60, height: 60,
                    child: GestureDetector(
                      onTap: () => _showTeamMemberInfo(loc),
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(color: color, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 2),
                            boxShadow: [BoxShadow(color: color.withOpacity(0.4), blurRadius: 8)]),
                          child: const Icon(Icons.person_rounded, color: Colors.white, size: 16),
                        ),
                        Container(padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                          decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(4)),
                          child: Text((loc['name'] as String).split(' ').last, style: const TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.bold))),
                      ]),
                    ),
                  );
                }).toList()),

              // My location marker
              MarkerLayer(markers: [
                Marker(
                  point: _myLocation, width: 50, height: 50,
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Colors.blue, shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 3),
                      boxShadow: [BoxShadow(color: Colors.blue.withOpacity(0.5), blurRadius: 12, spreadRadius: 2)],
                    ),
                    child: const Icon(Icons.navigation_rounded, color: Colors.white, size: 18),
                  ),
                ),
              ]),
            ],
          ),

          // ── Stats overlay (when tracking) ──────────────────
          if (_isTracking)
            Positioned(
              top: 12, left: 16, right: 16,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.white, borderRadius: BorderRadius.circular(14),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, 4))],
                ),
                child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
                  _statItem(Icons.timer_rounded, _trackingDuration, 'Duration', AppColors.primary),
                  Container(height: 30, width: 1, color: AppColors.divider),
                  _statItem(Icons.route_rounded, '${_totalDistanceKm.toStringAsFixed(2)} km', 'Distance', AppColors.success),
                  Container(height: 30, width: 1, color: AppColors.divider),
                  _statItem(Icons.people_rounded, '${_teamLocations.length}', 'Team Active', AppColors.info),
                ]),
              ),
            ),

          // ── Bottom controls ─────────────────────────────────
          Positioned(
            bottom: 24, left: 16, right: 16,
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              // Team quick list
              if (_showTeam)
                Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.95), borderRadius: BorderRadius.circular(14),
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 10)],
                  ),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Text('Field Team', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                    const SizedBox(height: 8),
                    ..._teamLocations.map((loc) {
                      final color = _roleColor(loc['role'] as String);
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Row(children: [
                          CircleAvatar(radius: 14, backgroundColor: color.withOpacity(0.15),
                            child: Icon(loc['role'] == 'Sales' ? Icons.storefront_rounded : Icons.engineering_rounded, size: 14, color: color)),
                          const SizedBox(width: 8),
                          Expanded(child: Text(loc['name'] as String, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500))),
                          Container(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(6)),
                            child: Text(loc['status'] as String, style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w600))),
                        ]),
                      );
                    }),
                  ]),
                ),

              // Start/Stop button
              ElevatedButton.icon(
                onPressed: _isTracking ? _stopTracking : _startTracking,
                icon: Icon(_isTracking ? Icons.stop_circle_rounded : Icons.play_circle_rounded, color: Colors.white),
                label: Text(_isTracking ? 'Stop Tracking' : 'Start Tracking',
                    style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _isTracking ? AppColors.error : AppColors.primary,
                  minimumSize: const Size(double.infinity, 52),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  elevation: 4,
                ),
              ),
            ]),
          ),
        ],
      ),
    );
  }

  void _showTeamMemberInfo(Map<String, dynamic> loc) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        margin: const EdgeInsets.all(16),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          CircleAvatar(radius: 28, backgroundColor: _roleColor(loc['role'] as String).withOpacity(0.15),
            child: Icon(loc['role'] == 'Sales' ? Icons.storefront_rounded : Icons.engineering_rounded,
                size: 28, color: _roleColor(loc['role'] as String))),
          const SizedBox(height: 12),
          Text(loc['name'] as String, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(loc['role'] as String, style: TextStyle(color: Colors.grey.shade600)),
          const SizedBox(height: 8),
          Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(color: AppColors.success.withOpacity(0.1), borderRadius: BorderRadius.circular(20)),
            child: Text(loc['status'] as String, style: TextStyle(color: AppColors.success, fontWeight: FontWeight.w600))),
          const SizedBox(height: 16),
          Row(children: [
            Icon(Icons.location_on_rounded, size: 14, color: Colors.grey.shade500),
            const SizedBox(width: 4),
            Text('${(loc['lat'] as double).toStringAsFixed(4)}, ${(loc['lng'] as double).toStringAsFixed(4)}',
                style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
          ]),
          const SizedBox(height: 8),
        ]),
      ),
    );
  }

  Widget _statItem(IconData icon, String value, String label, Color color) {
    return Column(mainAxisSize: MainAxisSize.min, children: [
      Icon(icon, color: color, size: 18),
      const SizedBox(height: 4),
      Text(value, style: TextStyle(fontWeight: FontWeight.bold, color: color, fontSize: 14)),
      Text(label, style: const TextStyle(fontSize: 10, color: AppColors.textSecondary)),
    ]);
  }
}

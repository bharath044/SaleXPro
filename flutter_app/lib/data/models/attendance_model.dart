class AttendanceModel {
  final int? id;
  final int? employeeId;
  final int? branchId;
  final String? checkInTime;
  final String? checkOutTime;
  final double? checkInLat;
  final double? checkInLng;
  final double? checkOutLat;
  final double? checkOutLng;
  final String? checkInImage;
  final String? checkOutImage;
  final double? distanceKm;
  final String? deviceInfo;
  final String? employeeName;
  final String? branchName;
  final bool? checkedIn;

  const AttendanceModel({
    this.id,
    this.employeeId,
    this.branchId,
    this.checkInTime,
    this.checkOutTime,
    this.checkInLat,
    this.checkInLng,
    this.checkOutLat,
    this.checkOutLng,
    this.checkInImage,
    this.checkOutImage,
    this.distanceKm,
    this.deviceInfo,
    this.employeeName,
    this.branchName,
    this.checkedIn,
  });

  factory AttendanceModel.fromJson(Map<String, dynamic> json) => AttendanceModel(
        id: _parseInt(json['id']),
        employeeId: _parseInt(json['employee_id']),
        branchId: _parseInt(json['branch_id']),
        checkInTime: json['check_in_time'] as String?,
        checkOutTime: json['check_out_time'] as String?,
        checkInLat: _parseDouble(json['check_in_lat']),
        checkInLng: _parseDouble(json['check_in_lng']),
        checkOutLat: _parseDouble(json['check_out_lat']),
        checkOutLng: _parseDouble(json['check_out_lng']),
        checkInImage: json['check_in_image'] as String?,
        checkOutImage: json['check_out_image'] as String?,
        distanceKm: _parseDouble(json['distance_km']),
        deviceInfo: json['device_info'] as String?,
        employeeName: json['employee_name'] as String?,
        branchName: json['branch_name'] as String?,
        checkedIn: json['checked_in'] == true || json['checked_in'] == 1,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'employee_id': employeeId,
        'branch_id': branchId,
        'check_in_time': checkInTime,
        'check_out_time': checkOutTime,
        'check_in_lat': checkInLat,
        'check_in_lng': checkInLng,
        'check_out_lat': checkOutLat,
        'check_out_lng': checkOutLng,
        'check_in_image': checkInImage,
        'check_out_image': checkOutImage,
        'distance_km': distanceKm,
        'device_info': deviceInfo,
      };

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

  bool get isCheckedOut => checkOutTime != null;
}

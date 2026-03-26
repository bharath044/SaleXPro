class CustomerModel {
  final int? id;
  final int? branchId;
  final String name;
  final String? phone;
  final String? email;
  final String? address;
  final String? city;
  final double? lat;
  final double? lng;
  final String customerType;
  final String status;
  final String? branchName;
  final String? createdAt;

  const CustomerModel({
    this.id,
    this.branchId,
    required this.name,
    this.phone,
    this.email,
    this.address,
    this.city,
    this.lat,
    this.lng,
    this.customerType = 'retail',
    this.status = 'active',
    this.branchName,
    this.createdAt,
  });

  factory CustomerModel.fromJson(Map<String, dynamic> json) => CustomerModel(
        id: _parseInt(json['id']),
        branchId: _parseInt(json['branch_id']),
        name: json['name'] as String? ?? '',
        phone: json['phone'] as String?,
        email: json['email'] as String?,
        address: json['address'] as String?,
        city: json['city'] as String?,
        lat: _parseDouble(json['lat']),
        lng: _parseDouble(json['lng']),
        customerType: json['customer_type'] as String? ?? 'retail',
        status: json['status'] as String? ?? 'active',
        branchName: json['branch_name'] as String?,
        createdAt: json['created_at'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'branch_id': branchId,
        'name': name,
        'phone': phone,
        'email': email,
        'address': address,
        'city': city,
        'lat': lat,
        'lng': lng,
        'customer_type': customerType,
        'status': status,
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
}

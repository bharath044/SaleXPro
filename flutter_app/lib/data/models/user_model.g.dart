// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserModel _$UserModelFromJson(Map<String, dynamic> json) => UserModel(
      id: (json['id'] as num).toInt(),
      branchId: (json['branch_id'] as num?)?.toInt(),
      name: json['name'] as String,
      employeeCode: json['employee_code'] as String?,
      role: json['role'] as String,
      phone: json['phone'] as String?,
      email: json['email'] as String,
      department: json['department'] as String?,
      profileImage: json['profile_image'] as String?,
      status: json['status'] as String,
      branchName: json['branch_name'] as String?,
      joiningDate: json['joining_date'] as String?,
    );

Map<String, dynamic> _$UserModelToJson(UserModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'branch_id': instance.branchId,
      'name': instance.name,
      'employee_code': instance.employeeCode,
      'role': instance.role,
      'phone': instance.phone,
      'email': instance.email,
      'department': instance.department,
      'profile_image': instance.profileImage,
      'status': instance.status,
      'branch_name': instance.branchName,
      'joining_date': instance.joiningDate,
    };

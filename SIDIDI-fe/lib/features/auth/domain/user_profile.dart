class UserProfile {
  const UserProfile({
    required this.uid,
    required this.role,
    required this.fullName,
    required this.email,
    required this.baselineCompleted,
    this.phoneNumber,
    this.age,
    this.heightCm,
    this.baselineWeightKg,
    this.baselineSystolic,
    this.baselineDiastolic,
  });

  final String uid;
  final String role;
  final String fullName;
  final String email;
  final String? phoneNumber;
  final bool baselineCompleted;
  final int? age;
  final double? heightCm;
  final double? baselineWeightKg;
  final int? baselineSystolic;
  final int? baselineDiastolic;

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      uid: json['uid']?.toString() ?? '',
      role: json['role']?.toString() ?? 'responden',
      fullName: json['fullName']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      phoneNumber: json['phoneNumber']?.toString(),
      baselineCompleted: json['baselineCompleted'] == true,
      age: _toInt(json['age']),
      heightCm: _toDouble(json['heightCm']),
      baselineWeightKg: _toDouble(json['baselineWeightKg']),
      baselineSystolic: _toInt(json['baselineSystolic']),
      baselineDiastolic: _toInt(json['baselineDiastolic']),
    );
  }

  UserProfile copyWith({
    String? uid,
    String? role,
    String? fullName,
    String? email,
    String? phoneNumber,
    bool? baselineCompleted,
    int? age,
    double? heightCm,
    double? baselineWeightKg,
    int? baselineSystolic,
    int? baselineDiastolic,
  }) {
    return UserProfile(
      uid: uid ?? this.uid,
      role: role ?? this.role,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      baselineCompleted: baselineCompleted ?? this.baselineCompleted,
      age: age ?? this.age,
      heightCm: heightCm ?? this.heightCm,
      baselineWeightKg: baselineWeightKg ?? this.baselineWeightKg,
      baselineSystolic: baselineSystolic ?? this.baselineSystolic,
      baselineDiastolic: baselineDiastolic ?? this.baselineDiastolic,
    );
  }

  static int? _toInt(Object? value) {
    if (value is int) return value;
    if (value is num) return value.round();
    return int.tryParse(value?.toString() ?? '');
  }

  static double? _toDouble(Object? value) {
    if (value is double) return value;
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '');
  }
}

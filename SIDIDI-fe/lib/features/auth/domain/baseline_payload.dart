class BaselinePayload {
  const BaselinePayload({
    required this.age,
    required this.heightCm,
    required this.baselineWeightKg,
    required this.baselineSystolic,
    required this.baselineDiastolic,
  });

  final int age;
  final double heightCm;
  final double baselineWeightKg;
  final int baselineSystolic;
  final int baselineDiastolic;

  Map<String, dynamic> toJson() {
    return {
      'age': age,
      'heightCm': heightCm,
      'baselineWeightKg': baselineWeightKg,
      'baselineSystolic': baselineSystolic,
      'baselineDiastolic': baselineDiastolic,
    };
  }
}

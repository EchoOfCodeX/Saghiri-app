class HealthRecordModel {
  //كلما يرسل السوار بيانات ينضمها هذا في جدول 
  final int id;
  final String recordedAt;
  final double? temperature;
  final int? heartRate;
  final String? healthAlert;
  final int babyId;
  final String? temperatureStatus;
  final String? heartRateStatus;
  final double? spo2; //قيمة مضافة و هي نسبة الاكسجين في الدم 

  HealthRecordModel({
    required this.id,
    required this.recordedAt,
    this.temperature,
    this.heartRate,
    this.healthAlert,
    required this.babyId,
    this.temperatureStatus,
    this.heartRateStatus,
    this.spo2,
  });
//تحويل جيسون لي تجي من السيرفر الى HealthRecordModel
  factory HealthRecordModel.fromJson(Map<String, dynamic> json) {
    return HealthRecordModel(
      id: json['id'],
      recordedAt: json['recordedAt'],
      temperature: json['temperature']?.toDouble(),
      heartRate: json['heartRate'],
      healthAlert: json['healthAlert'],
      babyId: json['babyId'],
      temperatureStatus: json['temperatureStatus'],
      heartRateStatus: json['heartRateStatus'],
      spo2: json['spo2']?.toDouble(),
    );
  }
// تحويل ال HealthRecordModel الى جيسون لارساله الى السيرفر
  Map<String, dynamic> toJson() {
    return {
      'recordedAt': recordedAt,
      'temperature': temperature,
      'heartRate': heartRate,
      'babyId': babyId,
      'spo2': spo2,
    };
  }
}


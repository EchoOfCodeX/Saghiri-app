class BabyModel {    //تحديد بيانات الطفل 

  final int id;
  final String firstName;
  final String lastName;
  final String gender;
  final String birthDate;
  final int parentId;
  final int ageInMonths;
  final double? latestTemperature;
  final int? latestHeartRate;

  BabyModel({

    required this.id,
    required this.firstName,
    required this.lastName,
    required this.gender,
    required this.birthDate,
    required this.parentId,
    required this.ageInMonths,
    this.latestTemperature,
    this.latestHeartRate,
  });

  //تحويل جيسون لي تجي من السيرفر الى babyModal
  factory BabyModel.fromJson(Map<String, dynamic> json) {
    return BabyModel(
      id: int.tryParse(json['id'].toString()) ?? 0,
      firstName: json['firstName'] ?? '',
      lastName: json['lastName'] ?? '',
      gender: json['gender'] ?? '',
      birthDate: json['birthDate'] ?? '',
      parentId:  int.tryParse(json['parentId'].toString()) ?? 0,
      ageInMonths: json['ageInMonths'] ?? 0,
      latestTemperature: json['latestTemperature']?.toDouble(),
      latestHeartRate: json['latestHeartRate'],
    );
  }

  // تحويل الbabyModal الى جيسون لارساله الى السيرفر
  Map<String, dynamic> toJson() {
    return {
      'firstName': firstName,
      'lastName': lastName,
      'gender': gender,
      'birthDate': birthDate,
      'parentId': parentId,
    };
  }
}

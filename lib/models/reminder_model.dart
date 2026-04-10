class ReminderModel {
  //ملف معلومات التذكير الطبي 
  final int id;
  final String reminderType;//نوع التذكير إما DOCTOR أو VACCINE
  final String title;
  final String reminderDate;
  final String? recurrencePattern;
  final int babyId;

  ReminderModel({
    required this.id,
    required this.reminderType,
    required this.title,
    required this.reminderDate,
    this.recurrencePattern,
    required this.babyId,
  });
//تحويل جيسون لي تجي من السيرفر الى ReminderModel
  factory ReminderModel.fromJson(Map<String, dynamic> json) {
    return ReminderModel(
      id: json['id'],
      reminderType: json['reminderType'],
      title: json['title'],
      reminderDate: json['reminderDate'],
      recurrencePattern: json['recurrencePattern'],
      babyId: json['babyId'],
    );
  }
// تحويل ال ReminderModel الى جيسون لارساله الى السيرفر
  Map<String, dynamic> toJson() {
    return {
      'reminderType': reminderType,
      'title': title,
      'reminderDate': reminderDate,
      'recurrencePattern': recurrencePattern,
      'babyId': babyId,
    };
  }
}



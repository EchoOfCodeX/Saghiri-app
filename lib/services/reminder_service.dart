import 'package:babycare/core/api_client.dart';
import 'package:babycare/models/reminder_model.dart';

// كل العمليات المتعلقة بالتذكيرات من جلب وإضافة وتعديل وحذف
class ReminderService {
  //  جلب كل التذكيرات الخاصة بالطفل من السيرفر و ارجاعها كقائمة
  static Future<List<ReminderModel>> getRemindersByBabyId(int babyId) async {
    try {
      final response = await ApiClient.get('/medical-reminders/baby/$babyId');
      final List data = response.data['data'];
      return data.map((e) => ReminderModel.fromJson(e)).toList();
    } catch (e) {
      return [];
    }
  }

  // إضافة تذكير جديد
  static Future<bool> addReminder({
    required String title,
    required String reminderType,
    required String reminderDate,
    String? recurrencePattern,
    required int babyId,
  }) async {
    try {
      await ApiClient.post('/medical-reminders', {
        'title': title,
        'reminderType': reminderType,
        'reminderDate': reminderDate,
        'recurrencePattern': recurrencePattern,
        'babyId': babyId,
      });
      return true;
    } catch (e) {
      return false;
    }
  }

  // حذف تذكير
  static Future<bool> deleteReminder(int reminderId) async {
    try {
      await ApiClient.delete('/medical-reminders/$reminderId');
      return true;
    } catch (e) {
      return false;
    }
  }

  // تعديل تذكير
  static Future<bool> updateReminder({
    required int reminderId,
    required String title,
    required String reminderType,
    required String reminderDate,
    String? recurrencePattern,
    required int babyId,
  }) async {
    try {
      await ApiClient.put('/medical-reminders/$reminderId', {
        'title': title,
        'reminderType': reminderType,
        'reminderDate': reminderDate,
        'recurrencePattern': recurrencePattern,
        'babyId': babyId,
      });
      return true;
    } catch (e) {
      return false;
    }
  }
}



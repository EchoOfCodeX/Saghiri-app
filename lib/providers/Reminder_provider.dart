import 'package:flutter/material.dart';
import 'package:babycare/services/reminder_service.dart';
import 'package:babycare/models/reminder_model.dart';
///هذا الكود يحفظ التغييرات لتبقى في السيرفر يعني حتى يتم حذفها 
///و السابق كان يحفظها و عند غلق الهاتف تختفي 
class ReminderProvider with ChangeNotifier {
  List<ReminderModel> _reminders = [];
  bool isLoading = false;
  String? errorMessage;

  List<ReminderModel> get reminders => _reminders;

  // جلب كل التذكيرات من السيرفر عند فتح صفة التذكيرات 
  Future<void> fetchReminders(int babyId) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    _reminders = await ReminderService.getRemindersByBabyId(babyId);

    isLoading = false;
    notifyListeners();
  }

  // إضافة تذكير جديد
  Future<bool> addReminder({
    required String title,
    required String reminderType,
    required String reminderDate,
    String? recurrencePattern,
    required int babyId,
  }) async {
    isLoading = true;
    notifyListeners();

    final success = await ReminderService.addReminder(
      title: title,
      reminderType: reminderType,
      reminderDate: reminderDate,
      recurrencePattern: recurrencePattern,
      babyId: babyId,
    );

    if (success) {
      // نجلب القائمة من جديد بعد الإضافة
      await fetchReminders(babyId);
    }

    isLoading = false;
    notifyListeners();
    return success;
  }

  // حذف تذكير
  Future<bool> deleteReminder(int reminderId, int babyId) async {
    final success = await ReminderService.deleteReminder(reminderId);

    if (success) {
      await fetchReminders(babyId);
    }

    return success;
  }

  // تعديل تذكير
  Future<bool> updateReminder({
    required int reminderId,
    required String title,
    required String reminderType,
    required String reminderDate,
    String? recurrencePattern,
    required int babyId,
  }) async {
    final success = await ReminderService.updateReminder(
      reminderId: reminderId,
      title: title,
      reminderType: reminderType,
      reminderDate: reminderDate,
      recurrencePattern: recurrencePattern,
      babyId: babyId,
    );

    if (success) {
      await fetchReminders(babyId);
    }

    return success;
  }
}


import 'package:flutter/material.dart';
import 'package:babycare/main.dart';

class Reminder {
  String reminname;
  String remindescrption;
  DateTime date;
  Color categoryColor;
  String? groupId;

  Reminder({
    required this.reminname,
    required this.remindescrption,
    required this.date,
    required this.categoryColor,
    this.groupId,
  });
}

class ReminderProvider with ChangeNotifier {
  // قائمة التذكيرات
  List<Reminder> _reminders = [];

  //  للحصول على التذكيرات من أي صفحة
  List<Reminder> get reminders => _reminders;

  //  إضافة تذكير جديد
  void addReminder(Reminder reminder) {
    _reminders.add(reminder);
    notifyListeners(); // يخبر كل الصفحات أن البيانات تغيرت
  }

  //  حذف تذكير محدد
  void removeReminder(Reminder reminder) {
    _reminders.remove(reminder);
    notifyListeners();
  }

  //  حذف كل التذكيرات لمجموعة معينة (مثلاً الأدوية اليومية)
  void removeGroupReminders(String groupId) {
    _reminders.removeWhere((r) => r.groupId == groupId);
    notifyListeners();
  }

  //  تعديل تذكير
  void updateReminder(int index, Reminder newReminder) {
    if (index >= 0 && index < _reminders.length) {
      _reminders[index] = newReminder;
      notifyListeners();
    }
  }

  //  مسح كل التذكيرات
  void clearReminders() {
    _reminders.clear();
    notifyListeners();
  }
}

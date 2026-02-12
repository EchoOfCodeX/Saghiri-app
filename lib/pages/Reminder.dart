
import 'package:babycare/main.dart';
import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:babycare/providers//Reminder_provider.dart';

// نموذج بيانات التذكير
import 'package:flutter/material.dart';




class ReminderPage extends StatefulWidget {
  const ReminderPage({super.key});

  @override
  State<ReminderPage> createState() => _ReminderPageState();
}

class _ReminderPageState extends State<ReminderPage> {
  DateTime _focusedDay = DateTime.now(); // اليوم الذي يظهر في الكالندر
  DateTime? _selectedDay; // اليوم المحدد من قبل المستخدم

  // دالة لإظهار خيارات إضافة التذكير
  void _showAddReminderOptions() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text(
            "Add Reminder :",
            style: TextStyle(color: Color(0xFF757575)),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // زر لإضافة موعد عند الطبيب
              ElevatedButton.icon(
                icon: const Icon(Icons.local_hospital, color: Colors.white),
                style: ElevatedButton.styleFrom(
                  backgroundColor: BabyCareColors.primaryGreen,
                ),
                onPressed: () {
                  Navigator.pop(context); // إغلاق الحوار
                  if (_selectedDay != null) {
                    // أخذ الـ Provider لإضافة التذكير
                    final reminderProvider =
                    Provider.of<ReminderProvider>(context, listen: false);
                    reminderProvider.addReminder(
                      Reminder(
                        reminname: "Appointment with a doctor",
                        remindescrption: "Checkup",
                        date: _selectedDay!,
                        categoryColor: BabyCareColors.normalGreen,
                      ),
                    );
                  }
                },
                label: const Text(
                  "Add Appointment with a doctor",
                  style: TextStyle(color: Colors.white),
                ),
              ),
              const SizedBox(height: 12),
              // زر لإضافة دواء
              ElevatedButton.icon(
                icon: const Icon(Icons.medical_services, color: Colors.white),
                style: ElevatedButton.styleFrom(
                  backgroundColor: BabyCareColors.babypink,
                ),
                onPressed: () {
                  Navigator.pop(context);
                  _showMedicineForm(); // فتح نموذج إضافة دواء
                },
                label: const Text(
                  "Add medication",
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // دالة لعرض نموذج إضافة دواء
  void _showMedicineForm() {
    final TextEditingController nameController = TextEditingController(); // اسم الدواء
    int selectedDays = 1; // عدد الأيام للتكرار
    List<TimeOfDay> selectedTimes = []; // الأوقات المحددة

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text(
            "Add medication :",
            style: TextStyle(color: Color(0xFF757575)),
          ),
          content: StatefulBuilder(
            builder: (context, setDialogState) {
              // نستخدم StatefulBuilder لتحديث الأوقات داخل الحوار
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // حقل اسم الدواء
                  TextField(
                    cursorColor: BabyCareColors.babypink,
                    controller: nameController,
                    decoration: const InputDecoration(
                      labelText: "Medication name",
                      labelStyle: TextStyle(color: Color(0xFF757575)),
                      focusedBorder: UnderlineInputBorder(
                        borderSide: BorderSide(
                          color: BabyCareColors.babypink,
                          width: 2,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  // قائمة اختيار عدد الأيام
                  DropdownButton<int>(
                    value: selectedDays,
                    items: List.generate(365, (index) => index + 1).map((e) {
                      String extra = "";
                      if (e % 30 == 0) {
                        int months = (e ~/ 30);
                        extra = months == 1 ? " (1 month)" : " ($months months)";
                      }
                      return DropdownMenuItem(
                        value: e,
                        child: Text(
                          "$e Days$extra",
                          style: const TextStyle(color: Color(0xFF757575)),
                        ),
                      );
                    }).toList(),
                    onChanged: (val) {
                      setDialogState(() {
                        selectedDays = val!;
                      });
                    },
                  ),
                  const SizedBox(height: 10),
                  // اختيار أوقات الدواء
                  Column(
                    children: [
                      for (var time in selectedTimes)
                        Text(
                          " ${time.format(context)}",
                          style: TextStyle(color: Colors.grey[600]),
                        ),
                      TextButton(
                        onPressed: () async {
                          final TimeOfDay? time = await showTimePicker(
                            context: context,
                            initialTime: TimeOfDay.now(),
                          );
                          if (time != null) {
                            setDialogState(() {
                              selectedTimes.add(time);
                            });
                          }
                        },
                        child: const Text(
                          " Add an other time",
                          style: TextStyle(color: BabyCareColors.babypink),
                        ),
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
          actions: [
            TextButton(
              onPressed: () {
                // حفظ التذكير في الـ Provider
                if (_selectedDay != null && nameController.text.trim().isNotEmpty) {
                  final reminderProvider =
                  Provider.of<ReminderProvider>(context, listen: false);
                  final groupId = UniqueKey().toString(); // لكل دواء معرف مجموعة
                  for (int i = 0; i < selectedDays; i++) {
                    for (var time in selectedTimes) {
                      reminderProvider.addReminder(
                        Reminder(
                          reminname: nameController.text,
                          remindescrption: "at ${time.format(context)}",
                          date: _selectedDay!.add(Duration(days: i)),
                          categoryColor: BabyCareColors.babypink,
                          groupId: groupId,
                        ),
                      );
                    }
                  }
                }
                Navigator.pop(context);
              },
              child: const Text(
                "Save",
                style: TextStyle(color: BabyCareColors.babypink),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final reminderProvider = Provider.of<ReminderProvider>(context); // الحصول على التذكيرات من Provider
    final dayReminders = reminderProvider.reminders
        .where((reminder) => isSameDay(reminder.date, _selectedDay))
        .toList(); // التذكيرات الخاصة باليوم المحدد

    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: Column(
        children: [
          // قسم الكالندر
          Container(
            color: Colors.white,
            child: TableCalendar(
              firstDay: DateTime.utc(2025, 1, 1),
              lastDay: DateTime.utc(2035, 12, 31),
              focusedDay: _focusedDay,
              selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
              onDaySelected: (selectedDay, focusedDay) {
                setState(() {
                  _selectedDay = selectedDay;
                  _focusedDay = focusedDay;
                });
              },
              calendarFormat: CalendarFormat.month,
              headerStyle: const HeaderStyle(
                formatButtonVisible: false,
                titleCentered: true,
              ),
              calendarStyle: CalendarStyle(
                todayDecoration: BoxDecoration(
                  color: Colors.blue.withOpacity(0.3),
                  shape: BoxShape.circle,
                ),
                selectedDecoration: const BoxDecoration(
                  color: BabyCareColors.blueColors,
                  shape: BoxShape.circle,
                ),
              ),
              eventLoader: (day) {
                // اظهار أي تذكير في هذا اليوم على الكالندر
                return reminderProvider.reminders
                    .where((reminder) => isSameDay(reminder.date, day))
                    .toList();
              },
            ),
          ),

          // عرض تذكيرات اليوم المحدد
          if (_selectedDay != null)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              color: Colors.white,
              child: Text(
                "Reminders for ${DateFormat('dd MMM yyyy').format(_selectedDay!)}",
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),

          // قائمة التذكيرات
          Expanded(
            child: dayReminders.isEmpty
                ? const Center(
              child: Text(
                'No reminders for this day',
                style: TextStyle(color: Colors.grey, fontSize: 14),
              ),
            )
                : ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: dayReminders.length,
              itemBuilder: (context, index) {
                return _buildReminderCard(dayReminders[index]);
              },
            ),
          ),
        ],
      ),
      // زر إضافة تذكير جديد
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddReminderOptions,
        foregroundColor: BabyCareColors.blueColors,
        backgroundColor: BabyCareColors.blueColors,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  // كارد التذكير
  Widget _buildReminderCard(Reminder reminder) {
    final reminderProvider = Provider.of<ReminderProvider>(context, listen: false);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        title: Text(
          reminder.reminname,
          style: const TextStyle(
            fontWeight: FontWeight.w500,
            fontSize: 15,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              reminder.remindescrption,
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              DateFormat('dd MMM yyyy').format(reminder.date),
              style: TextStyle(
                color: Colors.grey[500],
                fontSize: 12,
              ),
            ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: reminder.categoryColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'Soon',
                style: TextStyle(
                  color: reminder.categoryColor,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            // زر الحذف
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.grey, size: 15),
              onPressed: () {
                if (reminder.groupId != null) {
                  // إذا كان دواء متكرر
                  showDialog(
                    context: context,
                    builder: (ctx) {
                      return AlertDialog(
                        title: const Text(
                          "Delete Reminder",
                          style: TextStyle(color: Colors.black),
                        ),
                        content: const Text(
                          "Do you want to delete this reminder only, or from all days?",
                          style: TextStyle(color: Color(0xFF757575)),
                        ),
                        actions: [
                          TextButton(
                            onPressed: () {
                              reminderProvider.removeReminder(reminder);
                              Navigator.pop(ctx);
                            },
                            child: const Text(
                              "This day only",
                              style: TextStyle(color: Colors.black),
                            ),
                          ),
                          TextButton(
                            onPressed: () {
                              if (reminder.groupId != null) {
                                reminderProvider.removeGroupReminders(reminder.groupId!);
                              }
                              Navigator.pop(ctx);
                            },
                            child: const Text(
                              "All days",
                              style: TextStyle(color: Colors.black),
                            ),
                          ),
                        ],
                      );
                    },
                  );
                } else {
                  reminderProvider.removeReminder(reminder);
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}

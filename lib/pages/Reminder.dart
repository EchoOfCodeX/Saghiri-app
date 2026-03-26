
import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:intl/intl.dart';//  مكتبة تنسيق التاريخ
import 'package:babycare/core/colors.dart';

class Reminder {
  final String reminname;
  final String remindescrption;
  final DateTime date;
  final Color categoryColor;
  final String? groupId; // meaning medical apointement or

  Reminder({
    required this.reminname,
    required this.remindescrption,
    required this.date,
    required this.categoryColor,
    this.groupId,
  });
}

class ReminderPage extends StatefulWidget {
  const ReminderPage({super.key});

  @override
  State<ReminderPage> createState() => _ReminderPageState();
}

class _ReminderPageState extends State<ReminderPage> {
  DateTime _focusedDay = DateTime.now(); // اليوم الذي يركز عليه التقويم
  DateTime? _selectedDay;// اليوم الذي اختاره المستخدم

  final List<Reminder> _reminders = [
    Reminder(
      reminname: 'DTAP Vaccination (1st dose)',
      remindescrption: 'Scheduled for 6 months',
      date: DateTime(2025, 5, 15),
      categoryColor: BabyCareColors.blueColors,

    ),
    Reminder(
      reminname: 'Vitamin D Drops',
      remindescrption: 'Daily supplement',
      date: DateTime(2025, 5, 15),
      categoryColor: BabyCareColors.babypink,

    ),
    Reminder(
      reminname: 'Doctor Appointment',
      remindescrption: 'Checkup',
      date: DateTime(2025, 5, 20),
      categoryColor: BabyCareColors.primaryGreen,

    ),
  ];
  // دالة لعرض نافذة اختيار نوع التذكير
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
              // زر إضافة موعد طبي
              ElevatedButton.icon(
                icon: const Icon(Icons.local_hospital, color: Colors.white),
                style: ElevatedButton.styleFrom(
                  backgroundColor: BabyCareColors.secondGreen,
                ),
                onPressed: () {
                  Navigator.pop(context);
                  // إضافة موعد في اليوم المحدد
                  if (_selectedDay != null) {
                    setState(() {
                      _reminders.add(
                        Reminder(
                          reminname: "Appointment with a doctor",
                          remindescrption: "Checkup",
                          date: _selectedDay!,
                          categoryColor: BabyCareColors.normalGreen,

                        ),
                      );
                    });
                  }
                },
                label: const Text(
                  "Add Appointment with a doctor",
                  style: TextStyle(color: Colors.white),
                ),
              ),
              const SizedBox(height: 12),
              // زر إضافة دواء
              ElevatedButton.icon(
                icon: const Icon(Icons.medical_services, color: Colors.white),
                style: ElevatedButton.styleFrom(
                  backgroundColor: BabyCareColors.babypink,
                ),
                onPressed: () {
                  Navigator.pop(context);
                  _showMedicineForm();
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
  // دالة عرض نموذج إضافة دواء
  void _showMedicineForm() {
    final TextEditingController nameController = TextEditingController();
    // متحكم باسم الدواء
    int selectedDays = 1;// عدد الأيام المختارة
    List<TimeOfDay> selectedTimes = []; // الأوقات المختارة يوميًا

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
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // إدخال اسم الدواء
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
                  // اختيار عدد الأيام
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
                  // عرض الأوقات المختارة
                  Column(
                    children: [
                      for (var time in selectedTimes)
                        Text(
                          " ${time.format(context)}",
                          style: TextStyle(color: Colors.grey[600]),
                        ),
                      // زر إضافة وقت جديد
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
                        child: const Text(" Add an other time",style: TextStyle(color: BabyCareColors.babypink),),
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
          // زر الحفظ
          actions: [
            TextButton(
              onPressed: () {
                if (_selectedDay != null) {
                  setState(() {
                    final groupId = UniqueKey().toString();
                    // إضافة الدواء لعدة أيام وعدة أوقات
                    for (int i = 0; i < selectedDays; i++) {
                      for (var time in selectedTimes) {
                        _reminders.add(
                          Reminder(
                            reminname: nameController.text,
                            remindescrption: "at ${time.format(context)}",
                            date: _selectedDay!.add(Duration(days: i)),
                            categoryColor: BabyCareColors.babypink  ,
                            groupId: "groupId",

                          ),
                        );
                      }
                    }
                  });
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
    final dayReminders = _reminders
        .where((reminder) => isSameDay(reminder.date, _selectedDay))
        .toList();

    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: Column(
        children: [
          // Calendar Section
          Container(
            color: Colors.white,
            child: TableCalendar(
              firstDay: DateTime.utc(2025, 1, 1),
              lastDay: DateTime.utc(2035, 12, 31),
              focusedDay: _focusedDay,
              selectedDayPredicate: (day) => isSameDay(_selectedDay, day),// تحديد اليوم المختار
              onDaySelected: (selectedDay, focusedDay) {
                setState(() {
                  _selectedDay = selectedDay;// عند اختيار يوم
                  _focusedDay = focusedDay;
                });
              },
              calendarFormat: CalendarFormat.month,
              headerStyle: HeaderStyle(
                formatButtonVisible: false,
                titleCentered: true,
                titleTextStyle: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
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
                return _reminders
                    .where((reminder) => isSameDay(reminder.date, day))
                    .toList();
              },
            ),
          ),

          // Day Review Section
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

          // Reminders List Section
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
      // Add New Reminder Button
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddReminderOptions,
        foregroundColor: BabyCareColors.blueColors,
        backgroundColor: BabyCareColors.blueColors,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
  // بناء بطاقة عرض التذكير
  Widget _buildReminderCard(Reminder reminder) {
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
          // زر الحذف
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 12, vertical: 6),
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
              IconButton(
                icon: const Icon(Icons.delete, color: Colors.grey, size: 15),
                onPressed: () {
                  if (reminder.groupId != null) {
                    // 🔹 لو كان دواء
                    showDialog(
                      context: context,
                      builder: (ctx) {
                        return AlertDialog(
                          title: const Text("Delete Reminder",style: TextStyle(color: Colors.black),),
                          content: const Text("Do you want to delete this reminder only, or from all days?",style: TextStyle(color: Color(0xFF757575)),),
                          actions: [
                            TextButton(
                              onPressed: () {
                                // حذف من هذا اليوم فقط
                                setState(() {
                                  _reminders.remove(reminder);
                                });
                                Navigator.pop(ctx);
                              },
                              child: const Text("This day only",style: TextStyle(color: Colors.black),),
                            ),
                            TextButton(
                              onPressed: () {
                                // حذف من كل الأيام
                                setState(() {
                                  _reminders.removeWhere((r) => r.groupId == reminder.groupId);
                                });
                                Navigator.pop(ctx);
                              },
                              child: const Text("All days",style: TextStyle(color: Colors.black),),
                            ),
                          ],
                        );
                      },
                    );
                  } else {
                    // 🔹 لو موعد عادي
                    setState(() {
                      _reminders.remove(reminder);
                    });
                  }
                },
              ),
            ],
          ),
        )
    );
  }
}
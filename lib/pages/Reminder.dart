import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:babycare/core/colors.dart';
import 'package:babycare/providers/Reminder_provider.dart';
import 'package:babycare/providers/Babyinfo_provider.dart';
import 'package:babycare/models/reminder_model.dart';

class ReminderPage extends StatefulWidget {
  const ReminderPage({super.key});

  @override
  State<ReminderPage> createState() => _ReminderPageState();
}

class _ReminderPageState extends State<ReminderPage> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {//api جلب التذكيرات عن فتح الصفحة 
      final babyId = context.read<BabyInfoProvider>().babyId;
      if (babyId != null) {
        context.read<ReminderProvider>().fetchReminders(babyId);
      }
    });
  }
//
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
              ElevatedButton.icon(
                icon: const Icon(Icons.local_hospital, color: Colors.white),
                style: ElevatedButton.styleFrom(
                  backgroundColor: BabyCareColors.secondGreen,
                ),
                onPressed: () async {
                  Navigator.pop(context);
                  if (_selectedDay != null) {
                    final babyId = context.read<BabyInfoProvider>().babyId;
                    if (babyId != null) {
                      await context.read<ReminderProvider>().addReminder(
                        title: "Appointment with a doctor",
                        reminderType: "DOCTOR",
                        reminderDate: _selectedDay!.toIso8601String(),
                        babyId: babyId,
                      );
                    }
                  }
                },
                label: const Text(
                  "Add Appointment with a doctor",
                  style: TextStyle(color: Colors.white),
                ),
              ),
              const SizedBox(height: 12),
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

  void _showMedicineForm() {
    final TextEditingController nameController = TextEditingController();
    int selectedDays = 1;
    List<TimeOfDay> selectedTimes = [];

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
                          "Add an other time",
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
              onPressed: () async {
                if (_selectedDay != null) {
                  final babyId = context.read<BabyInfoProvider>().babyId;
                  if (babyId != null) {
                    await context.read<ReminderProvider>().addReminder(
                      title: nameController.text,
                      reminderType: "VACCINE",
                      reminderDate: _selectedDay!.toIso8601String(),
                      babyId: babyId,
                    );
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
    final allReminders = context.watch<ReminderProvider>().reminders;
    final dayReminders = allReminders.where((reminder) {
      final date = DateTime.parse(reminder.reminderDate);
      return isSameDay(date, _selectedDay);
    }).toList();

    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: Column(
        children: [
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
                return allReminders.where((reminder) {
                  final date = DateTime.parse(reminder.reminderDate);
                  return isSameDay(date, day);
                }).toList();
              },
            ),
          ),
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
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddReminderOptions,
        foregroundColor: BabyCareColors.blueColors,
        backgroundColor: BabyCareColors.blueColors,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildReminderCard(ReminderModel reminder) {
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
          reminder.title,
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
              reminder.reminderType,
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              DateFormat('dd MMM yyyy').format(
                DateTime.parse(reminder.reminderDate),
              ),
              style: TextStyle(
                color: Colors.grey[500],
                fontSize: 12,
              ),
            ),
          ],
        ),
        trailing: IconButton(
          icon: const Icon(Icons.delete, color: Colors.grey, size: 20),
          onPressed: () async {
            final babyId = context.read<BabyInfoProvider>().babyId;
            if (babyId != null) {
              await context.read<ReminderProvider>()
                  .deleteReminder(reminder.id, babyId);
            }
          },
        ),
      ),
    );
  }
}
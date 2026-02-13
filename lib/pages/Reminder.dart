import 'package:babycare/main.dart';
import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:babycare/providers/Reminder_provider.dart';

class ReminderPage extends StatefulWidget {
  const ReminderPage({super.key});

  @override
  State<ReminderPage> createState() => _ReminderPageState();
}

class _ReminderPageState extends State<ReminderPage> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay = DateTime.now();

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
                  backgroundColor: BabyCareColors.primaryGreen,
                ),
                onPressed: () {
                  Navigator.pop(context);
                  if (_selectedDay != null) {
                    final reminderProvider = Provider.of<ReminderProvider>(context, listen: false);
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
                          " Add another time",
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
                if (_selectedDay != null && nameController.text.trim().isNotEmpty) {
                  final reminderProvider = Provider.of<ReminderProvider>(context, listen: false);
                  final groupId = UniqueKey().toString();
                  for (int i = 0; i < selectedDays; i++) {
                    for (var time in selectedTimes) {
                      // Combine selected day with the specific time
                      final scheduledDate = DateTime(
                          _selectedDay!.year, _selectedDay!.month, _selectedDay!.day,
                          time.hour, time.minute
                      ).add(Duration(days: i));

                      reminderProvider.addReminder(
                        Reminder(
                          reminname: nameController.text,
                          remindescrption: "at ${time.format(context)}",
                          date: scheduledDate,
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
    final reminderProvider = Provider.of<ReminderProvider>(context);
    final dayReminders = reminderProvider.reminders
        .where((reminder) => isSameDay(reminder.date, _selectedDay))
        .toList();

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
                return reminderProvider.reminders
                    .where((reminder) => isSameDay(reminder.date, day))
                    .toList();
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
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.grey, size: 15),
              onPressed: () {
                if (reminder.groupId != null) {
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
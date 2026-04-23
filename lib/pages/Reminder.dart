import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:intl/intl.dart';
import 'package:babycare/core/colors.dart';
import 'package:provider/provider.dart';
import 'package:babycare/providers/Reminder_provider.dart';
import 'package:babycare/providers/auth_provider.dart';
import 'package:babycare/services/notification_service.dart'; // تأكد من استيراد الخدمة

class ReminderPage extends StatefulWidget {
  const ReminderPage({super.key});

  @override
  State<ReminderPage> createState() => _ReminderPageState();
}

class _ReminderPageState extends State<ReminderPage> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay = DateTime.now();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final auth = Provider.of<AuthProvider>(context, listen: false);
      if (auth.user != null) {
        Provider.of<ReminderProvider>(context, listen: false).listenToReminders(auth.user!.uid);
      }

      // طلب صلاحيات التنبيهات فور فتح الصفحة لضمان عملها على الهاتف الحقيقي
      await NotificationService.init();
    });
  }

  void _addDoctorAppointment() async {
    if (_selectedDay != null) {
      final TimeOfDay? time = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.now(),
        helpText: "Select Appointment Time",
      );

      if (time == null) return;

      final auth = Provider.of<AuthProvider>(context, listen: false);
      final reminderProvider = Provider.of<ReminderProvider>(context, listen: false);

      final appointmentDate = DateTime(
        _selectedDay!.year, _selectedDay!.month, _selectedDay!.day,
        time.hour, time.minute,
      );

      // استخدام microtask لتجنب ثقل التطبيق (Skipped frames)
      Future.microtask(() {
        final newReminder = Reminder(
          reminname: "Doctor Appointment",
          remindescrption: "Scheduled at ${time.format(context)}",
          date: appointmentDate,
          categoryColorValue: BabyCareColors.secondGreen.value,
          groupId: null,
        );
        reminderProvider.addReminder(auth.user!.uid, newReminder);
      });
    }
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
          title: const Text("Add Medication", style: TextStyle(color: BabyCareColors.secondGreen, fontWeight: FontWeight.bold)),
          content: StatefulBuilder(
            builder: (context, setDialogState) {
              return SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: nameController,
                      decoration: const InputDecoration(
                        labelText: "Medication Name",
                        prefixIcon: Icon(Icons.medication, color: BabyCareColors.babypink),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text("Duration:"),
                        DropdownButton<int>(
                          value: selectedDays,
                          items: List.generate(30, (index) => index + 1)
                              .map((e) => DropdownMenuItem(value: e, child: Text("$e Days")))
                              .toList(),
                          onChanged: (val) => setDialogState(() => selectedDays = val!),
                        ),
                      ],
                    ),
                    const Divider(),
                    const Text("Times:", style: TextStyle(fontSize: 12, color: Colors.grey)),
                    Wrap(
                      spacing: 8,
                      children: selectedTimes.map((time) => Chip(
                        label: Text(time.format(context)),
                        onDeleted: () => setDialogState(() => selectedTimes.remove(time)),
                        deleteIconColor: Colors.red,
                      )).toList(),
                    ),
                    TextButton.icon(
                      icon: const Icon(Icons.add_alarm, color: BabyCareColors.babypink),
                      onPressed: () async {
                        final TimeOfDay? time = await showTimePicker(context: context, initialTime: TimeOfDay.now());
                        if (time != null) setDialogState(() => selectedTimes.add(time));
                      },
                      label: const Text("Add Time", style: TextStyle(color: BabyCareColors.babypink)),
                    ),
                  ],
                ),
              );
            },
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel",style:TextStyle(color: Colors.black))),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: BabyCareColors.babypink),
              onPressed: () {
                if (_selectedDay != null && nameController.text.isNotEmpty && selectedTimes.isNotEmpty) {
                  final auth = Provider.of<AuthProvider>(context, listen: false);
                  final reminderProvider = Provider.of<ReminderProvider>(context, listen: false);
                  final groupId = "med_${DateTime.now().millisecondsSinceEpoch}";

                  // إغلاق النافذة فوراً لتحسين استجابة الواجهة
                  Navigator.pop(context);

                  // تنفيذ عملية الجدولة في الخلفية لتجنب Skipped frames
                  Future.microtask(() async {
                    for (int i = 0; i < selectedDays; i++) {
                      for (var time in selectedTimes) {
                        final scheduleDate = DateTime(
                            _selectedDay!.year, _selectedDay!.month, _selectedDay!.day,
                            time.hour, time.minute
                        ).add(Duration(days: i));

                        await reminderProvider.addReminder(
                          auth.user!.uid,
                          Reminder(
                            reminname: nameController.text,
                            remindescrption: "Medication dose",
                            date: scheduleDate,
                            categoryColorValue: BabyCareColors.babypink.value,
                            groupId: groupId,
                          ),
                        );
                      }
                    }
                  });
                }
              },
              child: const Text("Save", style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  void _showAddReminderOptions() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text("New Reminder"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.local_hospital, color: BabyCareColors.secondGreen),
              title: const Text("Doctor Appointment"),
              onTap: () { Navigator.pop(context); _addDoctorAppointment(); },
            ),
            ListTile(
              leading: const Icon(Icons.medical_services, color: BabyCareColors.babypink),
              title: const Text("Medication"),
              onTap: () { Navigator.pop(context); _showMedicineForm(); },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final reminderProvider = Provider.of<ReminderProvider>(context);
    final dayReminders = reminderProvider.reminders
        .where((r) => isSameDay(r.date, _selectedDay))
        .toList();

    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          TableCalendar(
            firstDay: DateTime.utc(2025, 1, 1),
            lastDay: DateTime.utc(2035, 12, 31),
            focusedDay: _focusedDay,
            selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
            onDaySelected: (selectedDay, focusedDay) {
              setState(() { _selectedDay = selectedDay; _focusedDay = focusedDay; });
            },
            eventLoader: (day) => reminderProvider.reminders.where((r) => isSameDay(r.date, day)).toList(),
            calendarStyle: const CalendarStyle(
              selectedDecoration: BoxDecoration(color: BabyCareColors.blueColors, shape: BoxShape.circle),
              todayDecoration: BoxDecoration(color: BabyCareColors.primaryGreen, shape: BoxShape.circle),
              markerDecoration: BoxDecoration(color: BabyCareColors.babypink, shape: BoxShape.circle),
            ),
            headerStyle: const HeaderStyle(formatButtonVisible: false, titleCentered: true),
          ),
          const Divider(height: 1),
          Expanded(
            child: dayReminders.isEmpty
                ? const Center(child: Text('No reminders for this day', style: TextStyle(color: Colors.grey)))
                : ListView.builder(
              padding: const EdgeInsets.only(top: 10),
              itemCount: dayReminders.length,
              itemBuilder: (context, index) => _buildReminderCard(dayReminders[index]),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddReminderOptions,
        backgroundColor: BabyCareColors.blueColors,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildReminderCard(Reminder reminder) {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final provider = Provider.of<ReminderProvider>(context, listen: false);

    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Color(reminder.categoryColorValue).withOpacity(0.1),
          child: Icon(Icons.alarm, color: Color(reminder.categoryColorValue)),
        ),
        title: Text(reminder.reminname, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text("${reminder.remindescrption}\n${DateFormat('hh:mm a').format(reminder.date)}"),
        trailing: IconButton(
          icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
          onPressed: () {
            if (reminder.groupId != null) {
              _showDeleteDialog(reminder);
            } else {
              provider.removeReminder(auth.user!.uid, reminder.id!);
            }
          },
        ),
      ),
    );
  }

  void _showDeleteDialog(Reminder reminder) {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final provider = Provider.of<ReminderProvider>(context, listen: false);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Delete Medicine"),
        content: const Text("Delete only this dose or all of the medicament ?"),
        actions: [
          TextButton(onPressed: () { provider.removeReminder(auth.user!.uid, reminder.id!); Navigator.pop(ctx); }, child: const Text("Only this one")),
          TextButton(onPressed: () { provider.removeGroupReminders(auth.user!.uid, reminder.groupId!); Navigator.pop(ctx); }, child: const Text("Entire Course", style: TextStyle(color: Colors.red))),
        ],
      ),
    );
  }
}
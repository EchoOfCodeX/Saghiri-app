import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:intl/intl.dart';
import 'package:babycare/core/colors.dart';
import 'package:provider/provider.dart';
import 'package:babycare/providers/Reminder_provider.dart';
import 'package:babycare/providers/auth_provider.dart';
import 'package:babycare/services/notification_service.dart';

class ReminderPage extends StatefulWidget {
  const ReminderPage({super.key});

  @override
  State<ReminderPage> createState() => _ReminderPageState();
}

class _ReminderPageState extends State<ReminderPage> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay = DateTime.now();

  // ── Lifecycle ──────────────────────────────────────────────────────────────

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final auth = Provider.of<AuthProvider>(context, listen: false);
      if (auth.user != null) {
        Provider.of<ReminderProvider>(context, listen: false)
            .listenToReminders(auth.user!.uid);
      }
      // Request notification permissions on real device
      await NotificationService.init();
    });
  }

  // ── Add Doctor Appointment ─────────────────────────────────────────────────

  void _addDoctorAppointment() async {
    if (_selectedDay == null) return;

    final TimeOfDay? time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
      helpText: "Select Appointment Time",
    );
    if (time == null) return;

    final auth = Provider.of<AuthProvider>(context, listen: false);
    final reminderProvider =
    Provider.of<ReminderProvider>(context, listen: false);

    final appointmentDate = DateTime(
      _selectedDay!.year, _selectedDay!.month, _selectedDay!.day,
      time.hour, time.minute,
    );

    // Use microtask to avoid heavy UI frame drops
    Future.microtask(() {
      reminderProvider.addReminder(
        auth.user!.uid,
        Reminder(
          reminname: "Doctor Appointment",
          remindescrption: "Scheduled at ${time.format(context)}",
          date: appointmentDate,
          categoryColorValue: BabyCareColors.secondGreen.value,
          groupId: null,
        ),
      );
    });
  }

  // ── Add Medication Form ────────────────────────────────────────────────────

  void _showMedicineForm() {
    final TextEditingController nameController = TextEditingController();
    int selectedDays = 1;
    List<TimeOfDay> selectedTimes = [];

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text(
            "Add Medication",
            style: TextStyle(
                color: BabyCareColors.secondGreen, fontWeight: FontWeight.bold),
          ),
          content: StatefulBuilder(
            builder: (context, setDialogState) {
              return SizedBox(
                width: double.maxFinite,
                height: MediaQuery.of(context).size.height * 0.45,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Medication name
                      TextField(
                        controller: nameController,
                        cursorColor: BabyCareColors.babypink,
                        decoration: const InputDecoration(
                          labelText: "Medication Name",
                          labelStyle: TextStyle(color: Color(0xFF757575)),
                          prefixIcon: Icon(Icons.medication,
                              color: BabyCareColors.babypink),
                          focusedBorder: UnderlineInputBorder(
                            borderSide: BorderSide(
                                color: BabyCareColors.babypink, width: 2),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Duration dropdown with month labels (File 6 style)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text("Duration:",
                              style: TextStyle(color: Color(0xFF757575))),
                          DropdownButton<int>(
                            value: selectedDays,
                            items: List.generate(365, (index) => index + 1)
                                .map((e) {
                              String extra = "";
                              if (e % 30 == 0) {
                                final months = e ~/ 30;
                                extra = months == 1
                                    ? " (1 month)"
                                    : " ($months months)";
                              }
                              return DropdownMenuItem(
                                value: e,
                                child: Text(
                                  "$e Days$extra",
                                  style: const TextStyle(
                                      color: Color(0xFF757575)),
                                ),
                              );
                            }).toList(),
                            onChanged: (val) =>
                                setDialogState(() => selectedDays = val!),
                          ),
                        ],
                      ),

                      const Divider(),

                      // Selected times chips (File 5 style — deletable chips)
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: Text("Times:",
                            style:
                            TextStyle(fontSize: 12, color: Colors.grey)),
                      ),
                      const SizedBox(height: 4),
                      Wrap(
                        spacing: 8,
                        children: selectedTimes
                            .map((time) => Chip(
                          label: Text(time.format(context)),
                          onDeleted: () => setDialogState(
                                  () => selectedTimes.remove(time)),
                          deleteIconColor: Colors.red,
                        ))
                            .toList(),
                      ),
                      TextButton.icon(
                        icon: const Icon(Icons.add_alarm,
                            color: BabyCareColors.babypink),
                        onPressed: () async {
                          final TimeOfDay? time = await showTimePicker(
                              context: context,
                              initialTime: TimeOfDay.now());
                          if (time != null) {
                            setDialogState(() => selectedTimes.add(time));
                          }
                        },
                        label: const Text("Add Time",
                            style:
                            TextStyle(color: BabyCareColors.babypink)),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel",
                  style: TextStyle(color: Colors.black)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                  backgroundColor: BabyCareColors.babypink),
              onPressed: () {
                if (_selectedDay != null &&
                    nameController.text.isNotEmpty &&
                    selectedTimes.isNotEmpty) {
                  final auth =
                  Provider.of<AuthProvider>(context, listen: false);
                  final reminderProvider = Provider.of<ReminderProvider>(
                      context,
                      listen: false);
                  final groupId =
                      "med_${DateTime.now().millisecondsSinceEpoch}";

                  // Close dialog immediately for responsive UI
                  Navigator.pop(context);

                  // Schedule all doses in background
                  Future.microtask(() async {
                    for (int i = 0; i < selectedDays; i++) {
                      for (var time in selectedTimes) {
                        final scheduleDate = DateTime(
                          _selectedDay!.year,
                          _selectedDay!.month,
                          _selectedDay!.day,
                          time.hour,
                          time.minute,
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
              child: const Text("Save",
                  style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  // ── Add Reminder Options Dialog ────────────────────────────────────────────

  void _showAddReminderOptions() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        shape:
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text("New Reminder",
            style: TextStyle(color: Color(0xFF757575))),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ElevatedButton.icon(
              icon: const Icon(Icons.local_hospital, color: Colors.white),
              style: ElevatedButton.styleFrom(
                  backgroundColor: BabyCareColors.secondGreen),
              onPressed: () {
                Navigator.pop(context);
                _addDoctorAppointment();
              },
              label: const Text("Doctor Appointment",
                  style: TextStyle(color: Colors.white)),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              icon:
              const Icon(Icons.medical_services, color: Colors.white),
              style: ElevatedButton.styleFrom(
                  backgroundColor: BabyCareColors.babypink),
              onPressed: () {
                Navigator.pop(context);
                _showMedicineForm();
              },
              label: const Text("Add Medication",
                  style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  // ── Build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final reminderProvider = Provider.of<ReminderProvider>(context);
    final dayReminders = reminderProvider.reminders
        .where((r) => isSameDay(r.date, _selectedDay))
        .toList();

    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: Column(
        children: [
          // ── Calendar ────────────────────────────────────────────────────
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
              eventLoader: (day) => reminderProvider.reminders
                  .where((r) => isSameDay(r.date, day))
                  .toList(),
              headerStyle: const HeaderStyle(
                formatButtonVisible: false,
                titleCentered: true,
                titleTextStyle: TextStyle(
                    fontSize: 16, fontWeight: FontWeight.w600),
              ),
              calendarStyle: CalendarStyle(
                todayDecoration: BoxDecoration(
                  color: BabyCareColors.primaryGreen,
                  shape: BoxShape.circle,
                ),
                selectedDecoration: const BoxDecoration(
                  color: BabyCareColors.blueColors,
                  shape: BoxShape.circle,
                ),
                markerDecoration: const BoxDecoration(
                  color: BabyCareColors.babypink,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),

          // ── Selected day header ──────────────────────────────────────────
          if (_selectedDay != null)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              color: Colors.white,
              child: Text(
                "Reminders for ${DateFormat('dd MMM yyyy').format(_selectedDay!)}",
                style: const TextStyle(
                    fontSize: 16, fontWeight: FontWeight.w600),
              ),
            ),

          const Divider(height: 1),

          // ── Reminders list ───────────────────────────────────────────────
          Expanded(
            child: dayReminders.isEmpty
                ? const Center(
              child: Text(
                'No reminders for this day',
                style:
                TextStyle(color: Colors.grey, fontSize: 14),
              ),
            )
                : ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: dayReminders.length,
              itemBuilder: (context, index) =>
                  _buildReminderCard(dayReminders[index]),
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

  // ── Reminder Card ──────────────────────────────────────────────────────────

  Widget _buildReminderCard(Reminder reminder) {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final provider = Provider.of<ReminderProvider>(context, listen: false);
    final cardColor = Color(reminder.categoryColorValue);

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
        leading: CircleAvatar(
          backgroundColor: cardColor.withOpacity(0.1),
          child: Icon(Icons.alarm, color: cardColor),
        ),
        title: Text(
          reminder.reminname,
          style: const TextStyle(
              fontWeight: FontWeight.w500, fontSize: 15),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              reminder.remindescrption,
              style:
              TextStyle(color: Colors.grey[600], fontSize: 13),
            ),
            const SizedBox(height: 4),
            Text(
              DateFormat('hh:mm a').format(reminder.date),
              style:
              TextStyle(color: Colors.grey[500], fontSize: 12),
            ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // "Soon" badge (File 6 style)
            Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: cardColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'Soon',
                style: TextStyle(
                  color: cardColor,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            // Delete button
            IconButton(
              icon: const Icon(Icons.delete_outline,
                  color: Colors.redAccent, size: 20),
              onPressed: () {
                if (reminder.groupId != null) {
                  _showDeleteDialog(reminder);
                } else {
                  provider.removeReminder(
                      auth.user!.uid, reminder.id!);
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  // ── Delete Dialog ──────────────────────────────────────────────────────────

  void _showDeleteDialog(Reminder reminder) {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final provider = Provider.of<ReminderProvider>(context, listen: false);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Delete Reminder"),
        content: const Text(
          "Do you want to delete this dose only, or the entire medication course?",
          style: TextStyle(color: Color(0xFF757575)),
        ),
        actions: [
          TextButton(
            onPressed: () {
              provider.removeReminder(auth.user!.uid, reminder.id!);
              Navigator.pop(ctx);
            },
            child: const Text("This dose only",
                style: TextStyle(color: Colors.black)),
          ),
          TextButton(
            onPressed: () {
              provider.removeGroupReminders(
                  auth.user!.uid, reminder.groupId!);
              Navigator.pop(ctx);
            },
            child: const Text("Entire Course",
                style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
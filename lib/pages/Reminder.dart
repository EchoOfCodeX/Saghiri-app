
import 'package:babycare/main.dart';
import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:intl/intl.dart';



class Reminder {
final String title;
final String subtitle;
final DateTime date;
final Color categoryColor;

Reminder({
required this.title,
required this.subtitle,
required this.date,
required this.categoryColor,
});
}

class ReminderPage extends StatefulWidget {
const ReminderPage({super.key});

@override
State<ReminderPage> createState() => _ReminderPageState();
}

class _ReminderPageState extends State<ReminderPage> {
DateTime _focusedDay = DateTime.now();
DateTime? _selectedDay;

final List<Reminder> _reminders = [
Reminder(
title: 'DTAP Vaccination (1st dose)',
subtitle: 'Scheduled for 6 months',
date: DateTime(2025, 5, 15),
categoryColor: BabyCareColors.blueColors,
),
Reminder(
title: 'Vitamin D Drops',
subtitle: 'Daily supplement',
date: DateTime(2025, 5, 15),
categoryColor: BabyCareColors.babypink,
),
Reminder(
title: 'Doctor Appointment',
subtitle: 'Checkup',
date: DateTime(2025, 5, 20),
categoryColor: BabyCareColors.primaryGreen,
),
];

void _showAddReminderOptions() {
  showDialog(
    context: context,
    builder: (context) {
      return AlertDialog(
        shape:
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text("إضافة تذكير"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ElevatedButton.icon(
              icon: const Icon(Icons.local_hospital, color: Colors.white),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              onPressed: () {
                Navigator.pop(context);
                if (_selectedDay != null) {
                  setState(() {
                    _reminders.add(
                      Reminder(
                        title: "موعد مع طبيب",
                        subtitle: "Checkup",
                        date: _selectedDay!,
                        categoryColor: Colors.red,
                      ),
                    );
                  });
                }
              },
              label: const Text("إضافة موعد عند الطبيب"),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              icon: const Icon(Icons.medical_services, color: Colors.white),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
              onPressed: () {
                Navigator.pop(context);
                _showMedicineForm();
              },
              label: const Text("إضافة دواء"),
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
  TimeOfDay selectedTime = TimeOfDay.now();

  showDialog(
    context: context,
    builder: (context) {
      return AlertDialog(
        shape:
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text("إضافة دواء"),
        content: StatefulBuilder(
          builder: (context, setDialogState) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: "اسم الدواء"),
                ),
                const SizedBox(height: 10),
                DropdownButton<int>(
                  value: selectedDays,
                  items: [1, 2, 3, 5, 7].map((e) {
                    return DropdownMenuItem(
                      value: e,
                      child: Text("$e أيام"),
                    );
                  }).toList(),
                  onChanged: (val) {
                    setDialogState(() {
                      selectedDays = val!;
                    });
                  },
                ),
                const SizedBox(height: 10),
                TextButton(
                  onPressed: () async {
                    final TimeOfDay? time = await showTimePicker(
                      context: context,
                      initialTime: selectedTime,
                    );
                    if (time != null) {
                      setDialogState(() {
                        selectedTime = time;
                      });
                    }
                  },
                  child: Text("اختيار الوقت: ${selectedTime.format(context)}"),
                ),
              ],
            );
          },
        ),
        actions: [
          TextButton(
            onPressed: () {
              if (_selectedDay != null) {
                setState(() {
                  _reminders.add(
                    Reminder(
                      title: nameController.text,
                      subtitle:
                      "لمدة $selectedDays أيام - ${selectedTime.format(context)}",
                      date: _selectedDay!,
                      categoryColor: Colors.blue,
                    ),
                  );
                });
              }
              Navigator.pop(context);
            },
            child: const Text("حفظ"),
          )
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
firstDay: DateTime.utc(2020, 1, 1),
lastDay: DateTime.utc(2030, 12, 31),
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
color: Colors.blue,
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
onPressed: _showAddReminderOptions ,
// هنا تضيف منطق إضافة تذكير جديد

  foregroundColor: BabyCareColors.babypink,
  backgroundColor: BabyCareColors.babypink,
child: const Icon(Icons.add,color: Colors.white,),
),
);
}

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
reminder.subtitle,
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
trailing: Container(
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
),
);
}
}


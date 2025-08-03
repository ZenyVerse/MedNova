import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/appointment_service.dart';

/// Page for viewing existing appointments and scheduling new ones.
class AppointmentPage extends StatefulWidget {
  const AppointmentPage({super.key});

  @override
  State<AppointmentPage> createState() => _AppointmentPageState();
}

class _AppointmentPageState extends State<AppointmentPage> {
  final _service = AppointmentService();
  final _doctorIdController = TextEditingController();
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  bool _scheduling = false;

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );
    if (date != null) {
      setState(() => _selectedDate = date);
    }
  }

  Future<void> _pickTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (time != null) {
      setState(() => _selectedTime = time);
    }
  }

  Future<void> _scheduleAppointment() async {
    final doctorId = _doctorIdController.text.trim();
    if (doctorId.isEmpty || _selectedDate == null || _selectedTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please complete all fields.')),
      );
      return;
    }
    final dateTime = DateTime(
      _selectedDate!.year,
      _selectedDate!.month,
      _selectedDate!.day,
      _selectedTime!.hour,
      _selectedTime!.minute,
    );
    setState(() => _scheduling = true);
    try {
      await _service.createAppointment(doctorId: doctorId, dateTime: dateTime);
      _doctorIdController.clear();
      _selectedDate = null;
      _selectedTime = null;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Appointment scheduled')), 
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to schedule: $e')),
      );
    } finally {
      setState(() => _scheduling = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Appointments')),
      body: Column(
        children: [
          // Appointment list
          Expanded(
            child: StreamBuilder<List<Appointment>>(
              stream: _service.watchUserAppointments(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final appointments = snapshot.data!;
                if (appointments.isEmpty) {
                  return const Center(child: Text('No appointments'));
                }
                return ListView.builder(
                  itemCount: appointments.length,
                  itemBuilder: (context, index) {
                    final appt = appointments[index];
                    final dateStr = DateFormat.yMMMd().add_jm().format(appt.dateTime);
                    return ListTile(
                      title: Text('Appointment with doctor ${appt.doctorId}'),
                      subtitle: Text(dateStr),
                      trailing: Text(appt.status),
                    );
                  },
                );
              },
            ),
          ),
          // Scheduling form
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: _doctorIdController,
                  decoration: const InputDecoration(labelText: 'Doctor ID'),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _pickDate,
                        child: Text(_selectedDate == null
                            ? 'Select Date'
                            : DateFormat.yMd().format(_selectedDate!)),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _pickTime,
                        child: Text(_selectedTime == null
                            ? 'Select Time'
                            : _selectedTime!.format(context)),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _scheduling ? null : _scheduleAppointment,
                    child:
                        _scheduling ? const CircularProgressIndicator() : const Text('Schedule'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
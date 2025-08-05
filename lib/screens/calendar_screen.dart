import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart'; // Corrected import for uuid
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:fixmate/models/service.dart';
import 'package:fixmate/models/user.dart';

class CalendarScreen extends StatefulWidget {
  final String serviceId;

  const CalendarScreen({super.key, required this.serviceId});

  @override
  _CalendarScreenState createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  CalendarFormat _calendarFormat = CalendarFormat.month;
  late DateTime _focusedDay;
  DateTime? _selectedDay;
  String? _selectedTime;
  Service? _service;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _focusedDay = DateTime.now();
    _loadService();
  }

  Future<void> _loadService() async {
    try {
      final supabase = Supabase.instance.client;
      final response = await supabase
          .from('services')
          .select()
          .eq('id', widget.serviceId)
          .single();
      
      setState(() {
        _service = Service.fromJson(response);
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading service: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override // Added @override annotation
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Schedule Service'),
        ),
        body: const Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (_service == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Schedule Service'),
        ),
        body: const Center(
          child: Text('Service not found'),
        ),
      );
    }

    final List<String> timeSlots = [
      '9:00 AM',
      '10:00 AM',
      '11:00 AM',
      '1:00 PM',
      '2:00 PM',
      '3:00 PM',
    ];
    return Scaffold(
      appBar: AppBar(
        title: const Text('Schedule Service'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Select a Date',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 16.0),
            TableCalendar(
              firstDay: DateTime.utc(2023, 1, 1),
              lastDay: DateTime.utc(2030, 12, 31), // Extended last day
              focusedDay: _focusedDay, // Use the state variable
              calendarFormat: _calendarFormat,
              selectedDayPredicate: (day) { // Removed unnecessary closure
                return isSameDay(_selectedDay, day); // Use isSameDay from table_calendar
              },
              onDaySelected: (selectedDay, focusedDay) {
                if (!isSameDay(_selectedDay, selectedDay)) {
                  setState(() {
                    _selectedDay = selectedDay;
                    _focusedDay = focusedDay;
                  });
                }
              },
              calendarStyle: CalendarStyle( // Use CalendarStyle from table_calendar
                todayDecoration: BoxDecoration( // Added color for today
                  shape: BoxShape.circle,
                  color: Theme.of(context).colorScheme.primary.withOpacity(0.5),
                ),
                selectedDecoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.secondary,
                  shape: BoxShape.circle,
                ),
              ), // Corrected closing parenthesis
              headerStyle: HeaderStyle( // Added missing HeaderStyle properties
                formatButtonVisible: true,
                titleCentered: true,
                formatButtonShowsNext: false,
              ),
              onFormatChanged: (format) {
                if (_calendarFormat != format) {
                  setState(() {
                    _calendarFormat = format;
                  });
                }
              },
            ),
            const SizedBox(height: 24.0),
            Text(
              'Select a Time',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 16.0),
            Wrap(
              spacing: 10.0,
              runSpacing: 10.0,
              children: timeSlots.map((time) {
                return ChoiceChip(
                  selectedColor: Theme.of(context).colorScheme.secondary,
                  labelStyle: TextStyle(
                    color: _selectedTime == time ? Colors.white : Theme.of(context).colorScheme.onSurface,
                  ), // Corrected labelStyle
                  label: Text(time),
                  selected: _selectedTime == time,
                  onSelected: (selected) {
                    setState(() {
                      _selectedTime = selected ? time : null;
                    });
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 32.0),
            Center(
              child: ElevatedButton(
                onPressed: _selectedDay != null && _selectedTime != null
                    ? () => _bookService(context)
                    : null,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                ),
                child: const Text('Book Now'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _bookService(BuildContext context) async {
    if (_selectedDay == null || _selectedTime == null) {
      // Should not happen if button is disabled, but good for safety
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a date and time.')),
      );
      return;
    }

    try {
      final supabase = Supabase.instance.client;
      final user = supabase.auth.currentUser;

      if (user == null) {
        // User not logged in, navigate to login
        context.go('/login');
        return;
      }

      // Format the time string to a 24-hour format
      final timeParts = _selectedTime!.split(RegExp(r'[: ]'));
      final hourMinute = timeParts[0].split(':');
      int hour = int.parse(hourMinute[0]);
      final minute = int.parse(hourMinute[1]);
      if (timeParts[1] == 'PM' && hour != 12) {
        hour += 12;
      } else if (timeParts[1] == 'AM' && hour == 12) {
        hour = 0; // Midnight
      }
      final formattedTime = '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}:00';
      
      final bookingId = const Uuid().v4(); // Use Uuid class from uuid package

      await supabase.from('bookings').insert({
        'id': bookingId,
        'user_id': user.id,
        'provider_id': _service!.providerId, // Use the loaded service's provider ID
        'service_id': widget.serviceId,
        'date': _selectedDay!.toIso8601String().split('T')[0], // Format date as YYYY-MM-DD
        'time': formattedTime,
        'status': 'Requested',
        'created_at': DateTime.now().toIso8601String(),
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Booking requested successfully!')),
      );

      // Navigate to booking status screen
      context.go('/bookingStatus/$bookingId');

    } catch (e) {
      print('Error booking service: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to book service: ${e.toString()}')),
      );
    }
  }
}
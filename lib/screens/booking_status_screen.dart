import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/booking.dart';
import 'package:myapp/models/service.dart';
import 'package:myapp/models/user.dart' as AppUser; // Alias for User model
 
class BookingStatusScreen extends StatefulWidget {
  final String bookingId;

  const BookingStatusScreen({Key? key, required this.bookingId}) : super(key: key);

  @override
  _BookingStatusScreenState createState() => _BookingStatusScreenState();
}

class _BookingStatusScreenState extends State<BookingStatusScreen> {
  Booking? _bookingDetails;
  late final RealtimeChannel _channel;

  final List<String> statusSteps = [
    'Requested',
    'Accepted', // Added Accepted status as per backend schema
    'In Progress',
    'Completed',
    'Cancelled', // Added Cancelled status as per backend schema
  ];

  int getStatusIndex(String? status) {
 switch (status) {
      case 'Requested':
        return 0;
      case 'Accepted':
        return 1;
      case 'In Progress': // Assign same index as Accepted for now, adjust as needed
        return 2;
      case 'Completed':
        return 3;
 case 'Cancelled':
 return 4; // Assign an index outside the main flow
      default:
        return 0;
    }
  }

  @override
  void initState() {
    super.initState();
    _fetchBookingStatus();
    _setupRealtimeSubscription();
  }

  @override
  void dispose() {
    _channel.unsubscribe();
    super.dispose();
  }

  Future<void> _fetchBookingStatus() async {
 try {
 final response = await Supabase.instance.client
 .from('bookings')
 .select('*, service:services(*), provider:users(name)')
        .eq('id', widget.bookingId)
        .single();

 if (response != null) {
 // Assuming 'response' is a Map<String, dynamic>
 final booking = Booking.fromJson(response);
        if (mounted) {
          setState(() {
 _bookingDetails = booking;
          });
        }
    }
 } catch (e) {
      // Handle error, e.g., show a snackbar
 // ignore: avoid_print
      print('Error fetching booking details: $e');
    }
  }

  void _setupRealtimeSubscription() {
    _channel = Supabase.instance.client.channel('booking_status_${widget.bookingId}');
    _channel.onPostgresChanges(
        event: PostgresChangeEvent.update,
 topic: 'public',
      filter: 'id=eq.${widget.bookingId}',
      callback: (payload) async {
        if (mounted && payload.newData != null && payload.newData['status'] != null) {
          setState(() {
            _bookingDetails = Booking.fromJson(payload.newData);
          });
        }
      },
    ).subscribe();
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Booking Status'),
      ),
      body: _bookingDetails == null
          ? const Center(child: CircularProgressIndicator())
          : Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Booking ID: ${_bookingDetails!.id}',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 20),
 Text(
              'Service: ${_bookingDetails!.service.name}', // Access using alias if Service is in Booking
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 10),
            Text(
              'Provider: ${_bookingDetails!.provider.name}', // Access using alias if User is in Booking
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 10),
            Text(
              'Date: ${_bookingDetails!.date?.toLocal().toString().split(' ')[0] ?? 'N/A'}',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 10),
            Text(
              'Time: ${_bookingDetails!.time ?? 'N/A'}',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 30),
            Text(
              'Status:',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Column(
 children: statusSteps.asMap().entries.map((entry) {
                  final index = entry.key;
 final status = entry.value;
                  final statusIndex = getStatusIndex(_bookingDetails!.status);
                  final isCompleted = index <= statusIndex;
                  final isCurrent = index == statusIndex;

                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12.0),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
 mainAxisAlignment: MainAxisAlignment.start,
                      children: [
 CircleAvatar(
                        radius: 14,
                        backgroundColor: isCurrent ? Theme.of(context).primaryColor : (isCompleted ? Colors.green : Colors.grey[400]),
 child: Icon(
 isCompleted ? Icons.check : Icons.circle,
                          color: Colors.white,
 size: 18,
 ),
                      ),
                      const SizedBox(width: 15),
 Expanded(
 child: Text(
                          status,
 style: Theme.of(context).textTheme.titleMedium!.copyWith(
                              color: isCurrent ? Theme.of(context).colorScheme.onSurface : (isCompleted ? Theme.of(context).colorScheme.onSurface : Colors.grey[600]),
 fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
 fontSize: 18,
 ),
 ),
                      ],
                  );
                }).toList(), // Convert the iterable to a list of Widgets

            ), // Close Column children
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
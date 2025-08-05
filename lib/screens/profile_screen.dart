import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:myapp/models/user.dart' as AppUser;
import 'package:myapp/models/booking.dart';

final SupabaseClient supabase = Supabase.instance.client; // Make final

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  AppUser.User? _user; // Use alias for User model
  List<Booking> _pastBookings = []; // Change type to List<Booking>

  @override
  void initState() {
    super.initState();
    _fetchUserProfile();
    _fetchPastBookings();
  }

  Future<void> _fetchUserProfile() async {
    final user = supabase.auth.currentUser;
    if (user != null) {
      final userData = await supabase
          .from('users')
          .select('*')
          .eq('id', user.id)
          .single();
      if (mounted && userData != null) { // Check if the widget is still mounted and data is not null
        _user = User.fromJson(userData);
      });
    }
  }

  Future<void> _fetchPastBookings() async {
    final user = supabase.auth.currentUser;
    if (user != null) {
      final bookingsData = await supabase.from('bookings').select('*, services(*), users!bookings_provider_id_fkey(*)').eq('user_id', user.id);
      setState(() {
        _pastBookings = bookingsData.map((json) => Booking.fromJson(json)).toList();
 });
    }
  }
  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            Text('Name: ${_user?.name ?? ''}',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8.0),
            Text('Email: ${_user?.email ?? ''}',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8.0),
            Text('Phone: ${_user?.phone ?? ''}',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8.0),
            Text('Location: ${_user?.location ?? ''}',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8.0),
            Text('Bio: ${_user?.bio ?? ''}',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 24.0),
            Text('Past Bookings:',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8.0),
            _pastBookings.isEmpty
                ? const Center(child: Text('No past bookings.'))
                : ListView.builder(
              shrinkWrap: true,
              physics: NeverScrollableScrollPhysics(),
              itemCount: _pastBookings.length, // Use _pastBookings
              itemBuilder: (context, index) {
                final booking = _pastBookings[index]; // Use _pastBookings
                return ListTile(
                  title: Text(booking.service?.name ?? 'Unknown Service'), // Access service name
                  subtitle: Text(
                      'Provider: ${booking.provider?.name ?? 'Unknown Provider'} - Status: ${booking.status}'), // Access provider name and status
                  trailing: Text(
                      '${booking.date.toLocal().toString().split(' ')[0]} ${booking.time}'), // Format date and time
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
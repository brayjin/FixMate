import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/service.dart';
import 'package:myapp/widgets/service_grid_item.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {    // Placeholder data - this will be replaced by fetching from Supabase
    /*final List<Map<String, dynamic>> servicesData = [
      Service(
          name: 'Electrician',
          icon: Icons.electrical_services,
          route: '/service_detail/electrician'),
      Service(
          name: 'Plumber', icon: Icons.plumbing, route: '/service_detail/plumber'),
      Service(
          name: 'AC Repair',
          icon: Icons.ac_unit,
          route: '/service_detail/ac_repair'),
      Service(
          name: 'Mechanic', icon: Icons.car_repair, route: '/service_detail/mechanic'),
    ];
*/    // Function to fetch services from Supabase

 Future<List<Service>> _fetchServices() async {
      try {
        final response = await Supabase.instance.client
            .from('services') // Assuming 'services' is your table name
            .select('*');

        if (response != null && response.isNotEmpty) {
          return response.map((item) => Service.fromJson(item)).toList();
        } else {
          return []; // Return an empty list if no services found
        }
      } catch (e) {
        // Handle errors (e.g., show a snackbar or error message)
        print('Error fetching services: $e');
        return []; // Return empty list on error
      }    }

 // Function to get the correct icon based on service category
    // Function to get the correct icon based on service category
    IconData _getServiceIcon(String category) {
      switch (category.toLowerCase()) {
        case 'electrician': return Icons.electrical_services;
        case 'plumber': return Icons.plumbing;
        case 'ac repair': return Icons.ac_unit;
        case 'mechanic': return Icons.car_repair;
        default: return Icons.build; // Default icon
      }
    }    
    return Scaffold(
      appBar: AppBar(
        title: const Text('FixMate Home'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
          FutureBuilder<List<Service>>(


            future: _fetchServices(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return Center(child: CircularProgressIndicator());
              } else if (snapshot.hasError) {
                return Center(child: Text('Error loading services'));
              } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return Center(child: Text('No services available'));
              } else {

                return GridView.builder(

                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2, // Adjust as needed for responsiveness
                    crossAxisSpacing: 16.0,
                    mainAxisSpacing: 16.0,
                    childAspectRatio: 1.0,
                  ),
                  itemCount: snapshot.data!.length,
                  itemBuilder: (context, index) {
                    final service = services[index];
                    return ServiceGridItem(service: service);
                  },                );              }
          ),
        ),
      ),
    );
  }
}
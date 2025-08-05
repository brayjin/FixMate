import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:fixmate/models/service.dart'; // Assuming you have a Service model
import 'package:myapp/models/rating.dart';
import 'package:myapp/models/service.dart' as AppService; // Alias for your Service model
class ServiceDetailScreen extends StatelessWidget {
  final String serviceId;
  const ServiceDetailScreen({Key? key, required this.serviceId}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final supabase = Supabase.instance.client;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Service Details'),
      ),
      body: FutureBuilder<PostgrestResponse>(
        future: supabase
            .from('services')
            .select('*, users!inner(id, name, bio, profile_pic, ratings(rating))') // Assuming a join to get providers and their ratings
            .eq('id', serviceId).single()
            .execute(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (!snapshot.hasData || snapshot.data!.data == null) {
            return const Center(child: Text('Service not found.'));
          }

          final serviceData = snapshot.data!.data!;
          final service = AppService.Service.fromJson(serviceData);
          final providersData = serviceData['users'] as List<dynamic>;
          final providers = providersData.map((providerData) {
 final provider = AppUser.User.fromJson(providerData);
            final ratingsData = (providerData['ratings'] as List<dynamic>?) ?? []; // Handle potential null ratings
            // Calculate average rating for the provider
            double averageRating = 0.0;
            if (ratingsData.isNotEmpty) {
              final totalRating = ratingsData.fold(0.0, (sum, item) => sum + Rating.fromJson(item).rating);
              averageRating = totalRating / ratingsData.length;
            }
            return {
              'provider': provider,
              'averageRating': averageRating,
            };
          }).toList();

          // For simplicity, let's assume the first provider in the list is the one displayed
          // In a real app, you might list multiple providers or have a selection mechanism
          final selectedProviderData = providers.isNotEmpty ? providers.first : null;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  service.name,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 4.0),
                Text(
                  service.category ?? 'N/A',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                Row(
 mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Base Price:',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Text(
 '\$${service.basePrice?.toStringAsFixed(2) ?? 'N/A'}',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ],
                ),
                const SizedBox(height: 16.0),
                if (selectedProviderData != null) ...[
                  Text(
 'Provider: ${selectedProviderData['provider'].name ?? 'N/A'}',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4.0),
                  Text(
 'Provider Rating: ${selectedProviderData['averageRating'].toStringAsFixed(1)} ★',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 24.0),
                  Center(
                    child: ElevatedButton(
                      onPressed: () {
 // Ensure provider is not null before navigating
 if (selectedProviderData['provider'] != null) {
                        context.push('/calendar', extra: {
                          'service': service,
                          'provider': selectedProviderData['provider'],
                        });
 }
                      },
                      child: const Text('Book Now'),
                    ),
                  ),
                ],
              ],
            ),

                const SizedBox(height: 16.0),
                Column(
              crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
 'Description:',
 style: Theme.of(context).textTheme.titleMedium,
 ),
 Text(
                      service.description ?? 'No description available.', // Assuming a description field in your service model
 style: Theme.of(context).textTheme.bodyMedium,
 ),
                  ],
              ],
 )
 ),
      ),
    );
  }
}
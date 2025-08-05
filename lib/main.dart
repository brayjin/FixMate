import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:fixmate/screens/login_screen.dart';
import 'package:myapp/screens/home_screen.dart';
import 'package:myapp/screens/service_detail_screen.dart';
import 'package:myapp/screens/calendar_screen.dart';
import 'package:myapp/screens/chat_screen.dart';
import 'package:myapp/screens/booking_status_screen.dart';
import 'package:myapp/screens/profile_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:myapp/theme/theme_provider.dart';

void main() async {
  runApp(
    ChangeNotifierProvider(
      create: (context) => ThemeProvider(),
      child: const MainApp(),
    ),
  );
  await SupabaseFlutter.init(
    url: 'YOUR_SUPABASE_URL', // Replace with your Supabase project URL
    anonKey: 'YOUR_SUPABASE_ANON_KEY', // Replace with your Supabase project anon key
  );
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    final _router = GoRouter(
      routes: [
        GoRoute(
 path: '/',
          builder: (context, state) => const LoginScreen(),
        ),
        GoRoute(
          path: '/home',
          builder: (context, state) => const HomeScreen(),
        ),
        GoRoute(
          path: '/serviceDetail/:id',
          builder: (context, state) => ServiceDetailScreen(serviceId: state.pathParameters['id']!),
        ),
        GoRoute(
          path: '/calendar/:serviceId',
          builder: (context, state) => CalendarScreen(serviceId: state.pathParameters['serviceId']!),
        ),
        GoRoute(
          path: '/chat/:bookingId',
          builder: (context, state) => ChatScreen(bookingId: state.pathParameters['bookingId']!),
        ),
        GoRoute(
          path: '/bookingStatus/:bookingId',
          builder: (context, state) => BookingStatusScreen(bookingId: state.pathParameters['bookingId']!),
        ),
        GoRoute(
          path: '/profile',
          builder: (context, state) => const ProfileScreen(),
        ),
],
    );
    final themeProvider = Provider.of<ThemeProvider>(context);
    return MaterialApp.router(
      routerConfig: _router,
      title: 'FixMate',
      themeMode: themeProvider.themeMode,
      theme: themeProvider.lightTheme,
      darkTheme: themeProvider.darkTheme,
    );
  }
}

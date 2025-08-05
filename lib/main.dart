import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:fixmate/screens/login_screen.dart';
import 'package:fixmate/screens/home_screen.dart';
import 'package:fixmate/screens/service_detail_screen.dart';
import 'package:fixmate/screens/calendar_screen.dart';
import 'package:fixmate/screens/chat_screen.dart';
import 'package:fixmate/screens/booking_status_screen.dart';
import 'package:fixmate/screens/profile_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:fixmate/theme/theme_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  await SupabaseFlutter.init(
    url: 'YOUR_SUPABASE_URL', // Replace with your Supabase project URL
    anonKey: 'YOUR_SUPABASE_ANON_KEY', // Replace with your Supabase project anon key
  );
  
  runApp(
    ChangeNotifierProvider(
      create: (context) => ThemeProvider(),
      child: const MainApp(),
    ),
  );
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    final router = GoRouter(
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
      routerConfig: router,
      title: 'FixMate',
      themeMode: themeProvider.themeMode,
      theme: themeProvider.lightTheme,
      darkTheme: themeProvider.darkTheme,
    );
  }
}

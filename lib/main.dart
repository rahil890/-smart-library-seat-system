import 'package:flutter/material.dart';

import 'screens/booking_confirmation_screen.dart';
import 'screens/complete_profile_screen.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'services/auth_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    const primaryGreen = Color(0xFF28734D);

    return MaterialApp(
      routes: {
        '/login': (context) => const LoginScreen(),
        '/booking-confirmation': (context) {
          final args =
              ModalRoute.of(context)!.settings.arguments
                  as Map<String, dynamic>;

          return BookingConfirmationScreen(
            seatId: args['seatId'] as String,
            seatName: args['seatName'] as String,
            location: args['location'] as String,
            date: args['date'] as DateTime,
            duration: args['duration'] as String,
          );
        },
      },
      debugShowCheckedModeBanner: false,
      title: 'Smart Library',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: primaryGreen,
        ),
        scaffoldBackgroundColor: const Color(0xFFF6F8F6),
      ),
      home: const AuthGate(),
    );
  }
}

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  final AuthService _auth = AuthService();

  late Future<Widget> _destination;

  @override
  void initState() {
    super.initState();
    _destination = _getDestination();
  }

  Future<Widget> _getDestination() async {
    final token = await _auth.getToken();

    if (token == null || token.isEmpty) {
      return const LoginScreen();
    }

    try {
      final student = await _auth.getMe();

      if (student['profileCompleted'] == true) {
        return const HomeScreen();
      }

      return const CompleteProfileScreen();
    } catch (_) {
      await _auth.logout();
      return const LoginScreen();
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Widget>(
      future: _destination,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(
                color: Color(0xFF28734D),
              ),
            ),
          );
        }

        return snapshot.data ?? const LoginScreen();
      },
    );
  }
}
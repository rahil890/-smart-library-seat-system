
import 'package:flutter/material.dart';

import '../services/auth_service.dart';

import 'package:intl/intl.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final AuthService _auth = AuthService();

  late Future<Map<String, dynamic>> _profileFuture;

  static const green = Color(0xFF28734D);

  @override
  void initState() {
    super.initState();
    _profileFuture = _auth.getMe();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8F6),
      appBar: AppBar(
        title: const Text('My Profile'),
        backgroundColor: const Color(0xFFF6F8F6),
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _profileFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: green),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Could not load your profile.'),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: () {
                      setState(() {
                        _profileFuture = _auth.getMe();
                      });
                    },
                    child: const Text('Try again'),
                  ),
                ],
              ),
            );
          }

          final student = snapshot.data ?? {};

          final name = student['name']?.toString() ?? 'Student';
          final email =
              student['collegeEmail']?.toString() ?? '';
          final registration =
              student['registrationNumber']?.toString() ?? 'Not set';
          final branch = student['branch']?.toString() ?? 'Not set';
          final year = student['year']?.toString() ?? 'Not set';

          return ListView(
            padding: const EdgeInsets.all(22),
            children: [
              const SizedBox(height: 12),
              const CircleAvatar(
                radius: 48,
                backgroundColor: Color(0xFFE4F3E8),
                child: Icon(
                  Icons.person_rounded,
                  size: 52,
                  color: green,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                name,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF20352A),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                email,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.black54),
              ),
              const SizedBox(height: 28),
              _profileItem('Registration Number', registration),
              _profileItem('Branch', branch),
              _profileItem('Study Year', year),
              _profileItem(
                'Date of Birth',
                student['dateOfBirth'] != null
                    ? DateFormat('dd/MM/yyyy').format(
                        DateTime.parse(
                          student['dateOfBirth'].toString(),
                        ),
                      )
                    : 'Not set',
              ),
              const SizedBox(height: 24),
              OutlinedButton.icon(
                onPressed: () async {
                  await _auth.logout();

                  if (!context.mounted) return;

                  Navigator.of(context).pushNamedAndRemoveUntil(
                    '/login',
                    (route) => false,
                  );
                },
                icon: const Icon(Icons.logout_rounded),
                label: const Text('Log Out'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.red.shade700,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _profileItem(String title, String value) {
    return Card(
      color: Colors.white,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        title: Text(title, style: const TextStyle(fontSize: 13)),
        subtitle: Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

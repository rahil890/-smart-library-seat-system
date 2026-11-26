import 'package:flutter/material.dart';

import '../models/seat.dart';
import '../services/auth_service.dart';
import '../services/seat_service.dart';
import 'my_bookings_screen.dart';
import 'profile_screen.dart';
import 'seat_details_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  static const Color primaryGreen = Color(0xFF28734D);
  static const Color backgroundColor = Color(0xFFF6F8F6);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const Color primaryGreen = HomeScreen.primaryGreen;
  static const Color backgroundColor = HomeScreen.backgroundColor;

  final SeatService _seatService = SeatService();
  final AuthService _authService = AuthService();

  List<Seat> seats = [];
  bool isLoading = true;
  String? errorMessage;
  String _studentName = 'Student';

  @override
  void initState() {
    super.initState();
    _loadSeats();
    _loadStudentName();
  }

  Future<void> _loadStudentName() async {
    try {
      final student = await _authService.getMe();
      if (!mounted) return;

      final name = student['name']?.toString().trim();
      if (name != null && name.isNotEmpty) {
        setState(() {
          _studentName = name;
        });
      }
    } catch (_) {
      // Keep the fallback greeting if the profile cannot be loaded.
    }
  }

  Future<void> _loadSeats() async {
    if (mounted) {
      setState(() {
        isLoading = true;
        errorMessage = null;
      });
    }

    try {
      final fetchedSeats = await _seatService.fetchSeats();

      if (!mounted) return;

      setState(() {
        seats = fetchedSeats;
        isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        errorMessage = error.toString();
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final availableCount = seats.where((seat) => seat.isAvailable).length;
    final occupiedCount = seats.where((seat) => seat.isOccupied).length;
    final reservedCount = seats.where((seat) => seat.isReserved).length;

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: backgroundColor,
        elevation: 0,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Smart Library',
              style: TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
                color: Color(0xFF20352A),
              ),
            ),
            SizedBox(height: 4),
            Text(
              'Find your perfect study spot',
              style: TextStyle(
                fontSize: 13,
                color: Colors.black54,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(
              Icons.notifications_none_rounded,
              color: primaryGreen,
              size: 27,
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Hello, $_studentName 👋',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF20352A),
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Check seat availability and reserve your spot.',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.black54,
                ),
              ),
              const SizedBox(height: 22),
              const Text(
                'Library Overview',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _OverviewCard(
                      title: 'Available',
                      count: '$availableCount',
                      icon: Icons.event_seat_rounded,
                      color: Colors.green,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _OverviewCard(
                      title: 'Reserved',
                      count: '$reservedCount',
                      icon: Icons.bookmark_rounded,
                      color: Colors.blue,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _OverviewCard(
                      title: 'Occupied',
                      count: '$occupiedCount',
                      icon: Icons.person_rounded,
                      color: Colors.orange,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 26),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Study Seats',
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF20352A),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: isLoading ? null : _loadSeats,
                    icon: const Icon(Icons.refresh, size: 18),
                    label: const Text('Refresh'),
                    style: TextButton.styleFrom(
                      foregroundColor: primaryGreen,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (isLoading)
                const Padding(
                  padding: EdgeInsets.all(32),
                  child: Center(
                    child: CircularProgressIndicator(
                      color: HomeScreen.primaryGreen,
                    ),
                  ),
                )
              else if (errorMessage != null)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.cloud_off_rounded,
                          size: 40,
                          color: Colors.orange,
                        ),
                        const SizedBox(height: 8),
                        const Text('Could not load seats'),
                        const SizedBox(height: 8),
                        Text(
                          errorMessage!,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 12),
                        FilledButton(
                          onPressed: _loadSeats,
                          child: const Text('Try again'),
                        ),
                      ],
                    ),
                  ),
                )
              else if (seats.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(20),
                  child: Center(
                    child: Text('No seats have been added yet.'),
                  ),
                )
              else
                ...seats.map(
                  (seat) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _SeatCard(
                      seatName: seat.name,
                      location: seat.location,
                      status: seat.displayStatus,
                      available: seat.isAvailable,
                      onReserve: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => SeatDetailsScreen(
                              seatId: seat.id,
                              seatName: seat.name,
                              location: seat.location,
                              initiallyAvailable: seat.isAvailable,
                            ),
                          ),
                        ).then((_) => _loadSeats());
                      },
                    ),
                  ),
                ),
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFE6F2E9),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.info_outline_rounded,
                      color: primaryGreen,
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Seat availability will eventually be updated '
                        'automatically using the hardware sensors.',
                        style: TextStyle(
                          fontSize: 13,
                          height: 1.4,
                          color: Color(0xFF28543A),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: 0,
        backgroundColor: Colors.white,
        indicatorColor: const Color(0xFFDCEFE1),
        onDestinationSelected: (index) {
          if (index == 1) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const MyBookingsScreen(),
              ),
            );
          } else if (index == 2) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const ProfileScreen(),
              ),
            );
          }
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined),
            label: 'Bookings',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

class _OverviewCard extends StatelessWidget {
  final String title;
  final String count;
  final IconData icon;
  final Color color;

  const _OverviewCard({
    required this.title,
    required this.count,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 8,
        vertical: 15,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.black.withValues(alpha: 0.05),
        ),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 25),
          const SizedBox(height: 8),
          Text(
            count,
            style: const TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 11,
                color: Colors.black54,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SeatCard extends StatelessWidget {
  final String seatName;
  final String location;
  final String status;
  final bool available;
  final VoidCallback onReserve;

  const _SeatCard({
    required this.seatName,
    required this.location,
    required this.status,
    required this.available,
    required this.onReserve,
  });

  @override
  Widget build(BuildContext context) {
    final Color statusColor = switch (status) {
      'Available' => Colors.green.shade700,
      'Reserved' => Colors.blue.shade700,
      'Occupied' => Colors.orange.shade700,
      _ => Colors.grey.shade700,
    };

    final Color statusBackground = switch (status) {
      'Available' => const Color(0xFFE4F3E8),
      'Reserved' => const Color(0xFFE5EEFF),
      'Occupied' => const Color(0xFFFFEEDC),
      _ => const Color(0xFFEEEEEE),
    };

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: Colors.black.withValues(alpha: 0.05),
        ),
      ),
      child: Row(
        children: [
          Container(
            height: 54,
            width: 54,
            decoration: BoxDecoration(
              color: statusBackground,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              Icons.event_seat_rounded,
              size: 29,
              color: statusColor,
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  seatName,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  location,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Colors.black54,
                  ),
                ),
                const SizedBox(height: 7),
                Row(
                  children: [
                    Container(
                      height: 7,
                      width: 7,
                      decoration: BoxDecoration(
                        color: statusColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      status,
                      style: TextStyle(
                        fontSize: 12,
                        color: statusColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          if (available)
            FilledButton(
              onPressed: onReserve,
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF28734D),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 13,
                  vertical: 10,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text('Reserve'),
            )
          else
            Text(
              status == 'Reserved' ? 'Reserved' : 'In use',
              style: const TextStyle(
                fontSize: 12,
                color: Colors.black54,
              ),
            ),
        ],
      ),
    );
  }
}
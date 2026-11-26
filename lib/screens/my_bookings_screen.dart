import 'package:flutter/material.dart';

import '../services/booking_service.dart';

class MyBookingsScreen extends StatefulWidget {
  const MyBookingsScreen({super.key});

  @override
  State<MyBookingsScreen> createState() => _MyBookingsScreenState();
}

class _MyBookingsScreenState extends State<MyBookingsScreen> {
  final BookingService _bookingService = BookingService();

  late Future<List<Map<String, dynamic>>> _bookingsFuture;
  final Set<String> _cancellingBookingIds = {};

  @override
  void initState() {
    super.initState();
    _bookingsFuture = _bookingService.fetchMyBookings();
  }

  Future<void> _refreshBookings() async {
    final future = _bookingService.fetchMyBookings();

    setState(() {
      _bookingsFuture = future;
    });

    await future;
  }

  Future<void> _cancelBooking(String bookingId) async {
    final shouldCancel = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Cancel reservation?'),
        content: const Text('This will release your reserved seat.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Keep booking'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Cancel reservation'),
          ),
        ],
      ),
    );

    if (shouldCancel != true || !mounted) return;

    setState(() {
      _cancellingBookingIds.add(bookingId);
    });

    try {
      await _bookingService.cancelBooking(bookingId: bookingId);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Reservation cancelled.')),
      );

      await _refreshBookings();
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            error.toString().replaceFirst('Exception: ', ''),
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _cancellingBookingIds.remove(bookingId);
        });
      }
    }
  }

  String _readSeatName(dynamic seat) {
    if (seat is Map) {
      return (seat['seatName'] ??
              seat['name'] ??
              seat['seatId'] ??
              'Seat')
          .toString();
    }

    if (seat != null && seat.toString().trim().isNotEmpty) {
      return seat.toString();
    }

    return 'Seat';
  }

  String _readLocation(dynamic seat) {
    if (seat is Map) {
      final floor = seat['floor'];
      final tableId = seat['tableId'];

      if (floor != null || tableId != null) {
        return [
          if (floor != null) 'Floor $floor',
          if (tableId != null) 'Table $tableId',
        ].join(' • ');
      }
    }

    return 'Library';
  }

  String _formatStatus(dynamic value) {
    final status = value?.toString() ?? 'unknown';

    return status
        .split('_')
        .map(
          (part) => part.isEmpty
              ? part
              : '${part[0].toUpperCase()}${part.substring(1)}',
        )
        .join(' ');
  }

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'confirmed':
      case 'occupied':
        return Colors.green.shade700;
      case 'pending_verification':
        return Colors.blue.shade700;
      case 'cancelled':
      case 'expired':
        return Colors.red.shade700;
      default:
        return Colors.grey.shade700;
    }
  }

  Color _statusBackground(String status) {
    switch (status.toLowerCase()) {
      case 'confirmed':
      case 'occupied':
        return const Color(0xFFE4F3E8);
      case 'pending_verification':
        return const Color(0xFFE5EEFF);
      case 'cancelled':
      case 'expired':
        return const Color(0xFFFFE8E8);
      default:
        return const Color(0xFFEEEEEE);
    }
  }

  @override
  Widget build(BuildContext context) {
    const primaryGreen = Color(0xFF28734D);

    return Scaffold(
      backgroundColor: const Color(0xFFF6F8F6),
      appBar: AppBar(
        title: const Text(
          'My Bookings',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Color(0xFF20352A),
          ),
        ),
        backgroundColor: const Color(0xFFF6F8F6),
        elevation: 0,
        iconTheme: const IconThemeData(color: primaryGreen),
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _bookingsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: primaryGreen),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.cloud_off_rounded,
                      size: 42,
                      color: Colors.orange,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Could not load your bookings',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      snapshot.error
                          .toString()
                          .replaceFirst('Exception: ', ''),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: _refreshBookings,
                      child: const Text('Try again'),
                    ),
                  ],
                ),
              ),
            );
          }

          final bookings = snapshot.data ?? [];

          if (bookings.isEmpty) {
            return RefreshIndicator(
              onRefresh: _refreshBookings,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: const [
                  SizedBox(height: 150),
                  Icon(
                    Icons.event_seat_outlined,
                    size: 56,
                    color: Colors.black38,
                  ),
                  SizedBox(height: 16),
                  Center(
                    child: Text(
                      'You have no bookings yet.',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.black54,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: _refreshBookings,
            child: ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              itemCount: bookings.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final booking = bookings[index];
                final seat = booking['seat'] ?? booking['seatId'];
                final status = booking['status']?.toString() ?? 'unknown';
                final bookingId = booking['_id']?.toString() ?? '';
                final statusColor = _statusColor(status);
                final statusBackground = _statusBackground(status);
                final isCancelling =
                    _cancellingBookingIds.contains(bookingId);
                final canCancel = status == 'pending_verification' &&
                    bookingId.isNotEmpty;

                return Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: Colors.black.withValues(alpha: 0.05),
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        height: 50,
                        width: 50,
                        decoration: BoxDecoration(
                          color: statusBackground,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(
                          Icons.event_seat_rounded,
                          color: statusColor,
                          size: 27,
                        ),
                      ),
                      const SizedBox(width: 13),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _readSeatName(seat),
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF20352A),
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              _readLocation(seat),
                              style: const TextStyle(
                                fontSize: 13,
                                color: Colors.black54,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: statusBackground,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                _formatStatus(status),
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: statusColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (canCancel) ...[
                        const SizedBox(width: 8),
                        isCancelling
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : TextButton(
                                onPressed: () => _cancelBooking(bookingId),
                                style: TextButton.styleFrom(
                                  foregroundColor: Colors.red.shade700,
                                ),
                                child: const Text('Cancel'),
                              ),
                      ],
                    ],
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
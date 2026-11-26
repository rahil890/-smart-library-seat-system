import 'package:flutter/material.dart';

import '../services/booking_service.dart';

class BookingConfirmationScreen extends StatefulWidget {
  final String seatId;
  final String seatName;
  final String location;
  final DateTime date;
  final String duration;

  const BookingConfirmationScreen({
    super.key,
    required this.seatId,
    required this.seatName,
    required this.location,
    required this.date,
    required this.duration,
  });

  @override
  State<BookingConfirmationScreen> createState() =>
      _BookingConfirmationScreenState();
}

class _BookingConfirmationScreenState
    extends State<BookingConfirmationScreen> {
  static const Color primaryGreen = Color(0xFF28734D);

  final BookingService _bookingService = BookingService();
  bool _isBooking = false;

  Future<void> _confirmReservation() async {
    if (_isBooking) return;

    setState(() => _isBooking = true);

    try {
      await _bookingService.createBooking(seatId: widget.seatId);

      if (!mounted) return;

      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Booking request sent'),
          content: const Text(
            'Your seat is reserved pending verification.',
          ),
          actions: [
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('OK'),
            ),
          ],
        ),
      );

      if (mounted) {
        Navigator.popUntil(context, (route) => route.isFirst);
      }
    } catch (error) {
      if (!mounted) return;

      final message = error.toString().replaceFirst('Exception: ', '');

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    } finally {
      if (mounted) {
        setState(() => _isBooking = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8F6),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF6F8F6),
        title: const Text(
          'Booking Confirmation',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 35),
              const Icon(
                Icons.event_available_rounded,
                size: 90,
                color: primaryGreen,
              ),
              const SizedBox(height: 20),
              const Text(
                'Review Your Reservation',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF20352A),
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Check your selected seat and reservation details.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.black54),
              ),
              const SizedBox(height: 30),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  children: [
                    _DetailRow(label: 'Seat', value: widget.seatName),
                    const Divider(height: 28),
                    _DetailRow(
                      label: 'Location',
                      value: widget.location,
                    ),
                    const Divider(height: 28),
                    _DetailRow(
                      label: 'Date',
                      value:
                          '${widget.date.day.toString().padLeft(2, '0')}/'
                          '${widget.date.month.toString().padLeft(2, '0')}/'
                          '${widget.date.year}',
                    ),
                    const Divider(height: 28),
                    _DetailRow(
                      label: 'Duration',
                      value: widget.duration,
                    ),
                  ],
                ),
              ),
              const Spacer(),
              const Text(
                'Your request will be sent to the booking server.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.black54,
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 52,
                child: FilledButton(
                  onPressed:
                      _isBooking ? null : _confirmReservation,
                  style: FilledButton.styleFrom(
                    backgroundColor: primaryGreen,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: _isBooking
                      ? const SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text(
                          'Confirm Reservation',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: _isBooking
                    ? null
                    : () => Navigator.pop(context),
                style: OutlinedButton.styleFrom(
                  foregroundColor: primaryGreen,
                  minimumSize: const Size.fromHeight(48),
                ),
                child: const Text('Go Back'),
              ),
              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              color: Colors.black54,
              fontSize: 14,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 14,
              color: Color(0xFF20352A),
            ),
          ),
        ),
      ],
    );
  }
}
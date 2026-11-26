import 'package:flutter/material.dart';

class SeatDetailsScreen extends StatefulWidget {
  final String seatId;
  final String seatName;
  final String location;
  final bool initiallyAvailable;

  const SeatDetailsScreen({
    super.key,
    this.seatId = '',
    this.seatName = 'Seat 1',
    this.location = 'Table 1',
    this.initiallyAvailable = true,
  });

  @override
  State<SeatDetailsScreen> createState() => _SeatDetailsScreenState();
}

class _SeatDetailsScreenState extends State<SeatDetailsScreen> {
  static const Color primaryGreen = Color(0xFF28734D);

  DateTime selectedDate = DateTime.now();
  String selectedDuration = '2 hours';

  final List<String> durations = [
    '1 hour',
    '2 hours',
    '3 hours',
    '4 hours',
  ];

  @override
  Widget build(BuildContext context) {
    final bool available = widget.initiallyAvailable;

    return Scaffold(
      backgroundColor: const Color(0xFFF6F8F6),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF6F8F6),
        title: const Text(
          'Seat Details',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Seat illustration
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 30),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Column(
                  children: [
                    Container(
                      height: 110,
                      width: 110,
                      decoration: BoxDecoration(
                        color: available
                            ? const Color(0xFFE4F3E8)
                            : const Color(0xFFFFEEDC),
                        borderRadius: BorderRadius.circular(28),
                      ),
                      child: Icon(
                        Icons.event_seat_rounded,
                        size: 65,
                        color: available
                            ? Colors.green.shade700
                            : Colors.orange.shade700,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      widget.seatName,
                      style: const TextStyle(
                        fontSize: 25,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF20352A),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      widget.location,
                      style: const TextStyle(
                        fontSize: 15,
                        color: Colors.black54,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: available
                            ? const Color(0xFFE4F3E8)
                            : const Color(0xFFFFEEDC),
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: Text(
                        available ? 'Available' : 'Occupied',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: available
                              ? Colors.green.shade800
                              : Colors.orange.shade800,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 25),

              const Text(
                'Reservation Details',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 14),

              // Date selection
              _buildSectionCard(
                icon: Icons.calendar_month_rounded,
                title: 'Reservation Date',
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${selectedDate.day.toString().padLeft(2, '0')}/'
                        '${selectedDate.month.toString().padLeft(2, '0')}/'
                        '${selectedDate.year}',
                        style: const TextStyle(fontSize: 15),
                      ),
                    ),
                    OutlinedButton(
                      onPressed: _selectDate,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: primaryGreen,
                      ),
                      child: const Text('Change'),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 12),

              // Duration selection
              _buildSectionCard(
                icon: Icons.access_time_rounded,
                title: 'Reservation Duration',
                child: DropdownButtonFormField<String>(
                  initialValue: selectedDuration,
                  isExpanded: true,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: const Color(0xFFF6F8F6),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                  ),
                  items: durations.map((duration) {
                    return DropdownMenuItem(
                      value: duration,
                      child: Text(duration),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        selectedDuration = value;
                      });
                    }
                  },
                ),
              ),

              const SizedBox(height: 12),

              // Reservation information
              _buildSectionCard(
                icon: Icons.info_outline_rounded,
                title: 'Before You Reserve',
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _InfoRow(
                      text: 'Arrive on time to claim your seat.',
                    ),
                    SizedBox(height: 10),
                    _InfoRow(
                      text: 'Release the seat when you finish studying.',
                    ),
                    SizedBox(height: 10),
                    _InfoRow(
                      text: 'Availability shown here is demo data.',
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 25),

              // Continue button
              SizedBox(
                width: double.infinity,
                height: 54,
                child: FilledButton(
                  onPressed: available ? _confirmReservation : null,
                  style: FilledButton.styleFrom(
                    backgroundColor: primaryGreen,
                    disabledBackgroundColor: Colors.grey.shade300,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: Text(
                    available
                        ? 'Continue to Confirmation'
                        : 'Seat Unavailable',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionCard({
    required IconData icon,
    required String title,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: primaryGreen, size: 22),
              const SizedBox(width: 10),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 30)),
    );

    if (picked != null) {
      setState(() {
        selectedDate = picked;
      });
    }
  }

  void _confirmReservation() {
    Navigator.pushNamed(
      context,
      '/booking-confirmation',
      arguments: {
        'seatId': widget.seatId,
        'seatName': widget.seatName,
        'location': widget.location,
        'date': selectedDate,
        'duration': selectedDuration,
      },
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String text;

  const _InfoRow({required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(
          Icons.check_circle_outline_rounded,
          color: Color(0xFF28734D),
          size: 19,
        ),
        const SizedBox(width: 9),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 13,
              height: 1.4,
              color: Colors.black54,
            ),
          ),
        ),
      ],
    );
  }
}
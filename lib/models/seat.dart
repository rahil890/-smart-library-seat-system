class Seat {
  final String id;
  final String name;
  final String location;

  // Physical occupancy reported by the seat sensor.
  final String occupancyStatus;

  // Reservation state maintained by the booking system.
  final String reservationStatus;

  final bool isBookable;

  const Seat({
    required this.id,
    required this.name,
    required this.location,
    required this.occupancyStatus,
    required this.reservationStatus,
    required this.isBookable,
  });

  bool get isAvailable =>
      occupancyStatus == 'available' &&
      reservationStatus == 'available' &&
      isBookable;

  bool get isReserved =>
      reservationStatus == 'pending_verification';

  bool get isOccupied =>
      occupancyStatus == 'occupied' ||
      reservationStatus == 'occupied';

  String get displayStatus {
    if (isOccupied) return 'Occupied';
    if (isReserved) return 'Reserved';
    if (isAvailable) return 'Available';
    return 'Unavailable';
  }

  factory Seat.fromJson(Map<String, dynamic> json) {
    final occupancyStatus =
        json['occupancyStatus']?.toString() ?? 'available';

    final reservationStatus =
        json['reservationStatus']?.toString() ?? 'available';

    return Seat(
      id: json['seatId']?.toString() ?? '',
      name: json['seatName']?.toString() ?? 'Unnamed Seat',
      location:
          'Floor ${json['floor'] ?? 0} • Table ${json['tableId'] ?? 'N/A'}',
      occupancyStatus: occupancyStatus,
      reservationStatus: reservationStatus,
      isBookable: json['isBookable'] != false,
    );
  }
}
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'auth_service.dart';

class BookingService {
  final AuthService _auth = AuthService();

  Future<void> createBooking({
    required String seatId,
  }) async {
    final token = await _auth.getToken();

    if (token == null || token.isEmpty) {
      throw Exception('Please log in first.');
    }

    final response = await http.post(
      Uri.parse('${AuthService.baseUrl}/api/bookings'),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({'seatId': seatId}),
    );

    dynamic decoded;
    try {
      decoded = jsonDecode(response.body);
    } catch (_) {
      throw Exception('The server returned an unreadable response.');
    }

    if (response.statusCode < 200 ||
        response.statusCode >= 300 ||
        (decoded is Map<String, dynamic> &&
            decoded['success'] == false)) {
      final message = decoded is Map<String, dynamic>
          ? decoded['message']?.toString() ??
              decoded['error']?.toString()
          : null;

      throw Exception(message ?? 'Could not create the booking.');
    }
  }

  Future<List<Map<String, dynamic>>> fetchMyBookings() async {
    final token = await _auth.getToken();

    if (token == null || token.isEmpty) {
      throw Exception('Please log in first.');
    }

    final response = await http.get(
      Uri.parse('${AuthService.baseUrl}/api/bookings'),
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    dynamic decoded;
    try {
      decoded = jsonDecode(response.body);
    } catch (_) {
      throw Exception('The server returned an unreadable response.');
    }

    if (response.statusCode < 200 ||
        response.statusCode >= 300 ||
        decoded is! Map<String, dynamic> ||
        decoded['success'] != true) {
      final message = decoded is Map<String, dynamic>
          ? decoded['message']?.toString() ??
              decoded['error']?.toString()
          : null;

      throw Exception(message ?? 'Could not load your bookings.');
    }

    final bookings = decoded['bookings'];

    if (bookings is! List) {
      throw Exception('The server returned an invalid bookings list.');
    }

    return bookings
        .whereType<Map>()
        .map((booking) => Map<String, dynamic>.from(booking))
        .toList();
  }

  Future<void> cancelBooking({required String bookingId}) async {
  final token = await _auth.getToken();

  if (token == null || token.isEmpty) {
    throw Exception('Please log in first.');
  }

  final response = await http.patch(
    Uri.parse('${AuthService.baseUrl}/api/bookings/$bookingId/cancel'),
    headers: {
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
    },
  );

  dynamic decoded;
  try {
    decoded = jsonDecode(response.body);
  } catch (_) {
    throw Exception('The server returned an unreadable response.');
  }

  if (response.statusCode < 200 ||
      response.statusCode >= 300 ||
      decoded is! Map<String, dynamic> ||
      decoded['success'] != true) {
    final message = decoded is Map<String, dynamic>
        ? decoded['message']?.toString() ?? decoded['error']?.toString()
        : null;

    throw Exception(message ?? 'Could not cancel the booking.');
  }
}

}
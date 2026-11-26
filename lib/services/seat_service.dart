
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/seat.dart';
import 'package:flutter/foundation.dart';

class SeatService {
  static const String baseUrl = 'http://127.0.0.1:3000';

  Future<List<Seat>> fetchSeats() async {
    final response = await http
        .get(
          Uri.parse('$baseUrl/api/seats'),
          headers: {'Accept': 'application/json'},
        )
        .timeout(const Duration(seconds: 10));

    if (response.statusCode != 200) {
      throw Exception(
        'Could not load seats (HTTP ${response.statusCode}).',
      );
    }

    
    
    final dynamic decoded = jsonDecode(response.body);
    final List<dynamic> items;

    if (decoded is List) {
      items = decoded;
    } else if (decoded is Map && decoded['data'] is List) {
      items = decoded['data'] as List<dynamic>;
    } else if (decoded is Map && decoded['seats'] is List) {
      items = decoded['seats'] as List<dynamic>;
    } else if (decoded is Map &&
        decoded['data'] is Map &&
        (decoded['data'] as Map)['seats'] is List) {
      items = (decoded['data'] as Map)['seats'] as List<dynamic>;
    } else {
      debugPrint('Seats API response: ${response.body}');
      throw const FormatException(
        'Unexpected response from the seats API. Check debug console.',
      );
    }



    return items.map((item) {
      return Seat.fromJson(
        Map<String, dynamic>.from(item as Map),
      );
    }).toList();
  }
}

import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/reservation.dart';

class ReservationService {
  static const String _key = 'reservations';

  static Future<List<Reservation>> getReservations() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(_key);

    if (data == null) {
      return [];
    }

    final List<dynamic> decoded = jsonDecode(data);

    return decoded.map((item) => Reservation.fromJson(item)).toList();
  }

  static Future<void> saveReservations(List<Reservation> reservations) async {
    final prefs = await SharedPreferences.getInstance();

    final data = jsonEncode(reservations.map((r) => r.toJson()).toList());

    final saved = await prefs.setString(_key, data);

    if (!saved) {
      throw Exception('Erreur de sauvegarde');
    }
  }

  static Future<void> addReservation(Reservation reservation) async {
    final reservations = await getReservations();
    reservations.add(reservation);
    await saveReservations(reservations);
  }

  static Future<void> deleteReservation(String id) async {
    final reservations = await getReservations();
    reservations.removeWhere((r) => r.id == id);
    await saveReservations(reservations);
  }

  static Future<void> updateReservation(Reservation reservation) async {
    final reservations = await getReservations();

    final index = reservations.indexWhere((r) => r.id == reservation.id);

    if (index == -1) {
      throw Exception('Réservation introuvable');
    }

    reservations[index] = reservation;
    await saveReservations(reservations);
  }
}

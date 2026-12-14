import 'package:flutter/material.dart';

import '../models/reservation.dart';
import '../services/reservation_service.dart';

class MyReservationsScreen extends StatefulWidget {
  const MyReservationsScreen({super.key});

  @override
  State<MyReservationsScreen> createState() => _MyReservationsScreenState();
}

class _MyReservationsScreenState extends State<MyReservationsScreen> {
  late Future<List<Reservation>> reservationsFuture;

  @override
  void initState() {
    super.initState();
    reservationsFuture = ReservationService.getReservations();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mes réservations')),
      body: FutureBuilder<List<Reservation>>(
        future: reservationsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return const Center(child: Text('Erreur de chargement'));
          }

          final reservations = snapshot.data ?? [];

          if (reservations.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.calendar_today, size: 70, color: Colors.grey),
                  SizedBox(height: 15),
                  Text('Aucune réservation', style: TextStyle(fontSize: 20)),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(15),
            itemCount: reservations.length,
            itemBuilder: (context, index) {
              final reservation = reservations[index];

              return Card(
                margin: const EdgeInsets.only(bottom: 15),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        reservation.professionalName,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(reservation.category),
                      const Divider(),
                      Text('Client : ${reservation.clientName}'),
                      Text('Téléphone : ${reservation.phone}'),
                      Text('Adresse : ${reservation.address}'),
                      Text(
                        'Date : ${reservation.date.day}/${reservation.date.month}/${reservation.date.year}',
                      ),
                      Text('Heure : ${reservation.time}'),
                      Text('Description : ${reservation.description}'),
                      const SizedBox(height: 10),
                      Chip(
                        avatar: const Icon(
                          Icons.schedule,
                          color: Colors.orange,
                        ),
                        label: Text(reservation.status),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

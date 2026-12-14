import 'package:flutter/material.dart';
import '../models/reservation.dart';
import '../services/reservation_service.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late Future<List<Reservation>> reservationsFuture;

  @override
  void initState() {
    super.initState();
    reservationsFuture = ReservationService.getReservations();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tableau de bord'),
      ),
      body: FutureBuilder<List<Reservation>>(
        future: reservationsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return const Center(
              child: Text('Erreur de chargement'),
            );
          }

          final reservations = snapshot.data ?? [];
          final pending = reservations
              .where((r) => r.status == 'En attente')
              .length;
          final cancelled = reservations
              .where((r) => r.status == 'Annulée')
              .length;
          final upcoming = reservations
              .where((r) =>
                  r.status == 'En attente' &&
                  r.date.isAfter(DateTime.now()))
              .length;

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const Text(
                'Mes statistiques',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),
              statCard(
                'Total des réservations',
                reservations.length,
                Icons.calendar_month,
                Colors.blue,
              ),
              statCard(
                'En attente',
                pending,
                Icons.schedule,
                Colors.orange,
              ),
              statCard(
                'Annulées',
                cancelled,
                Icons.cancel,
                Colors.red,
              ),
              statCard(
                'Rendez-vous à venir',
                upcoming,
                Icons.event_available,
                Colors.green,
              ),
            ],
          );
        },
      ),
    );
  }

  Widget statCard(
    String title,
    int value,
    IconData icon,
    Color color,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 15),
      child: ListTile(
        contentPadding: const EdgeInsets.all(20),
        leading: Icon(icon, color: color, size: 40),
        title: Text(title),
        trailing: Text(
          '$value',
          style: TextStyle(
            fontSize: 30,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ),
    );
  }
}

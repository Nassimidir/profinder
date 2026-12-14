import 'package:flutter/material.dart';

import '../models/reservation.dart';
import '../services/reservation_service.dart';
import 'edit_reservation_screen.dart';

class MyReservationsScreen extends StatefulWidget {
  const MyReservationsScreen({super.key});

  @override
  State<MyReservationsScreen> createState() => _MyReservationsScreenState();
}

class _MyReservationsScreenState extends State<MyReservationsScreen> {
  late Future<List<Reservation>> reservationsFuture;
  bool isDeleting = false;

  @override
  void initState() {
    super.initState();
    reservationsFuture = ReservationService.getReservations();
  }

  void refreshReservations() {
    setState(() {
      reservationsFuture = ReservationService.getReservations();
    });
  }

  Future<void> editReservation(Reservation reservation) async {
    final updated = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => EditReservationScreen(reservation: reservation),
      ),
    );

    if (updated == true && mounted) {
      refreshReservations();
    }
  }

  Future<void> deleteReservation(Reservation reservation) async {
    if (isDeleting) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer la réservation'),
        content: const Text(
          'Voulez-vous vraiment supprimer cette réservation ?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() {
      isDeleting = true;
    });

    try {
      await ReservationService.deleteReservation(reservation.id);

      if (!mounted) return;

      refreshReservations();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.green,
          content: Text('Réservation supprimée avec succès !'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.red,
          content: Text('Erreur lors de la suppression.'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isDeleting = false;
        });
      }
    }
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
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              reservation.professionalName,
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          IconButton(
                            tooltip: 'Modifier',
                            icon: const Icon(Icons.edit, color: Colors.blue),
                            onPressed: isDeleting
                                ? null
                                : () => editReservation(reservation),
                          ),
                          IconButton(
                            tooltip: 'Supprimer',
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: isDeleting
                                ? null
                                : () => deleteReservation(reservation),
                          ),
                        ],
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

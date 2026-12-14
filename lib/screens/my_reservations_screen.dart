import 'package:shared_preferences/shared_preferences.dart';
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
  String reservationQuery = '';
  bool ascendingDate = true;
  String reservationStatusFilter = 'Toutes';

  @override
  void initState() {
    super.initState();
    reservationsFuture = loadInitialReservations();
  }

  Future<List<Reservation>> loadInitialReservations() async {
    final prefs = await SharedPreferences.getInstance();

    if (mounted) {
      setState(() {
        ascendingDate = prefs.getBool('ascending_date') ?? true;
      });
    }

    return ReservationService.getReservations();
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

  Future<void> cancelReservation(Reservation reservation) async {
    if (isDeleting || reservation.status == 'Annulée') return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Annuler la réservation'),
        content: const Text('Voulez-vous annuler cette réservation ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Retour'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Confirmer'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted || isDeleting) return;

    setState(() => isDeleting = true);

    try {
      final updated = Reservation.fromJson({
        ...reservation.toJson(),
        'status': 'Annulée',
      });

      await ReservationService.updateReservation(updated);

      if (!mounted) return;

      refreshReservations();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Réservation annulée avec succès')),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Erreur lors de l’annulation')),
      );
    } finally {
      if (mounted) {
        setState(() => isDeleting = false);
      }
    }
  }

  Future<void> deleteReservation(Reservation reservation) async {
    if (isDeleting) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer la réservation'),
        content: const Text('Confirmez-vous la suppression ?'),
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

    setState(() => isDeleting = true);

    try {
      await ReservationService.deleteReservation(reservation.id);

      if (!mounted) return;

      refreshReservations();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Réservation supprimée avec succès'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Erreur de suppression'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => isDeleting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mes réservations'),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.filter_list),
            tooltip: 'Filtrer par statut',
            initialValue: reservationStatusFilter,
            onSelected: (value) {
              setState(() {
                reservationStatusFilter = value;
              });
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'Toutes',
                child: Text('Toutes les réservations'),
              ),
              const PopupMenuItem(
                value: 'En attente',
                child: Text('En attente'),
              ),
              const PopupMenuItem(value: 'Annulée', child: Text('Annulées')),
            ],
          ),
          PopupMenuButton<bool>(
            icon: const Icon(Icons.sort),
            tooltip: 'Trier les réservations',
            onSelected: (value) {
              setState(() {
                ascendingDate = value;
              });
            },
            itemBuilder: (context) => [
              const PopupMenuItem(value: true, child: Text('Date croissante')),
              const PopupMenuItem(
                value: false,
                child: Text('Date décroissante'),
              ),
            ],
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(75),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Rechercher une réservation',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (value) {
                setState(() {
                  reservationQuery = value.toLowerCase().trim();
                });
              },
            ),
          ),
        ),
      ),
      body: FutureBuilder<List<Reservation>>(
        future: reservationsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return const Center(child: Text('Erreur de chargement'));
          }

          final reservations = (snapshot.data ?? <Reservation>[]).where((r) {
            return r.professionalName.toLowerCase().contains(
                  reservationQuery,
                ) ||
                r.category.toLowerCase().contains(reservationQuery) ||
                r.clientName.toLowerCase().contains(reservationQuery) ||
                r.address.toLowerCase().contains(reservationQuery);
          }).toList();

          if (reservationStatusFilter != 'Toutes') {
            reservations.removeWhere(
              (r) => r.status != reservationStatusFilter,
            );
          }

          reservations.sort((a, b) {
            return ascendingDate
                ? a.date.compareTo(b.date)
                : b.date.compareTo(a.date);
          });

          if (reservations.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.search, size: 70, color: Colors.grey),
                  const SizedBox(height: 15),
                  Text(
                    reservationQuery.isEmpty &&
                            reservationStatusFilter == 'Toutes'
                        ? 'Aucune réservation'
                        : 'Aucun résultat trouvé',
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(15),
            itemCount: reservations.length,
            itemBuilder: (context, index) {
              final r = reservations[index];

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
                              r.professionalName,
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          IconButton(
                            tooltip: 'Modifier',
                            icon: const Icon(Icons.edit, color: Colors.blue),
                            onPressed: isDeleting || r.status == 'Annulée'
                                ? null
                                : () => editReservation(r),
                          ),
                          IconButton(
                            tooltip: 'Supprimer',
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: isDeleting
                                ? null
                                : () => deleteReservation(r),
                          ),
                        ],
                      ),
                      Text(r.category),
                      const Divider(),
                      Text('Client : ${r.clientName}'),
                      Text('Téléphone : ${r.phone}'),
                      Text('Adresse : ${r.address}'),
                      Text(
                        'Date : ${r.date.day}/${r.date.month}/${r.date.year}',
                      ),
                      Text('Heure : ${r.time}'),
                      Text('Description : ${r.description}'),
                      const SizedBox(height: 10),
                      if (r.status != 'Annulée')
                        OutlinedButton.icon(
                          icon: const Icon(Icons.cancel_outlined),
                          label: const Text('Annuler la réservation'),
                          onPressed: isDeleting
                              ? null
                              : () => cancelReservation(r),
                        ),
                      Chip(
                        avatar: Icon(
                          r.status == 'Annulée' ? Icons.cancel : Icons.schedule,
                          color: r.status == 'Annulée'
                              ? Colors.red
                              : Colors.orange,
                        ),
                        label: Text(r.status),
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

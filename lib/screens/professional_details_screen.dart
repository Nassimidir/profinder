import 'package:flutter/material.dart';

import '../models/professional.dart';
import '../services/favorite_service.dart';
import 'reservation_screen.dart';

class ProfessionalDetailsScreen extends StatefulWidget {
  final Professional professional;

  const ProfessionalDetailsScreen({super.key, required this.professional});

  @override
  State<ProfessionalDetailsScreen> createState() =>
      _ProfessionalDetailsScreenState();
}

class _ProfessionalDetailsScreenState extends State<ProfessionalDetailsScreen> {
  bool isFavorite = false;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadFavorite();
  }

  Future<void> loadFavorite() async {
    try {
      final favorite = await FavoriteService.isFavorite(widget.professional.id);

      if (!mounted) return;

      setState(() {
        isFavorite = favorite;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> toggleFavorite() async {
    if (isLoading) return;

    setState(() {
      isLoading = true;
    });

    try {
      await FavoriteService.toggleFavorite(widget.professional.id);

      final favorite = await FavoriteService.isFavorite(widget.professional.id);

      if (!mounted) return;

      setState(() {
        isFavorite = favorite;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isFavorite
                ? 'Professionnel ajouté aux favoris'
                : 'Professionnel retiré des favoris',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Erreur de sauvegarde des favoris')),
      );
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final professional = widget.professional;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil professionnel'),
        actions: [
          IconButton(
            tooltip: isFavorite ? 'Retirer des favoris' : 'Ajouter aux favoris',
            onPressed: isLoading ? null : toggleFavorite,
            icon: Icon(
              isFavorite ? Icons.favorite : Icons.favorite_border,
              color: Colors.red,
              size: 30,
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const CircleAvatar(radius: 55, child: Icon(Icons.person, size: 65)),
            const SizedBox(height: 20),
            Text(
              professional.name,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
            ),
            Text(
              professional.category,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 18),
            ),
            const SizedBox(height: 15),
            Center(
              child: Chip(
                avatar: Icon(
                  Icons.circle,
                  size: 14,
                  color: professional.available ? Colors.green : Colors.red,
                ),
                label: Text(
                  professional.available ? 'Disponible' : 'Indisponible',
                ),
              ),
            ),
            const SizedBox(height: 20),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.star, color: Colors.orange),
                    title: const Text('Évaluation'),
                    trailing: Text('${professional.rating}/5'),
                  ),
                  ListTile(
                    leading: const Icon(Icons.attach_money),
                    title: const Text('Tarif horaire'),
                    trailing: Text('${professional.price} CAD/h'),
                  ),
                  ListTile(
                    leading: const Icon(Icons.location_on),
                    title: const Text('Localisation'),
                    subtitle: Text(professional.location),
                  ),
                  ListTile(
                    leading: const Icon(Icons.work),
                    title: const Text('Expérience'),
                    trailing: Text('${professional.experience} ans'),
                  ),
                  ListTile(
                    leading: const Icon(Icons.phone),
                    title: const Text('Téléphone'),
                    subtitle: Text(professional.phone),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'À propos',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Text(
              professional.description,
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 25),
            FilledButton.icon(
              icon: const Icon(Icons.calendar_month),
              label: const Text('Réserver un service'),
              onPressed: professional.available
                  ? () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              ReservationScreen(professional: professional),
                        ),
                      );
                    }
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}

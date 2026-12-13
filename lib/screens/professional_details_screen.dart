import 'package:flutter/material.dart';

import '../models/professional.dart';
import 'reservation_screen.dart';

class ProfessionalDetailsScreen extends StatelessWidget {
  final Professional professional;

  const ProfessionalDetailsScreen({super.key, required this.professional});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profil professionnel')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CircleAvatar(
              radius: 50,
              backgroundColor: Theme.of(context).colorScheme.primaryContainer,
              child: const Icon(Icons.person, size: 60),
            ),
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
            const SizedBox(height: 20),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.star, color: Colors.orange),
                    title: const Text('Évaluation'),
                    subtitle: Text('${professional.rating}/5'),
                  ),
                  ListTile(
                    leading: const Icon(Icons.location_on),
                    title: const Text('Localisation'),
                    subtitle: Text(professional.location),
                  ),
                  ListTile(
                    leading: const Icon(Icons.work),
                    title: const Text('Expérience'),
                    subtitle: Text('${professional.experience} ans'),
                  ),
                  ListTile(
                    leading: const Icon(Icons.attach_money),
                    title: const Text('Tarif horaire'),
                    subtitle: Text('${professional.price} CAD/h'),
                  ),
                  ListTile(
                    leading: const Icon(Icons.phone),
                    title: const Text('Téléphone'),
                    subtitle: Text(professional.phone),
                  ),
                  ListTile(
                    leading: Icon(
                      Icons.check_circle,
                      color: professional.available ? Colors.green : Colors.red,
                    ),
                    title: const Text('Disponibilité'),
                    subtitle: Text(
                      professional.available ? 'Disponible' : 'Indisponible',
                    ),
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
            Text(professional.description),
            const SizedBox(height: 30),
            FilledButton.icon(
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
              icon: const Icon(Icons.calendar_month),
              label: Text(
                professional.available
                    ? 'Réserver un service'
                    : 'Professionnel indisponible',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

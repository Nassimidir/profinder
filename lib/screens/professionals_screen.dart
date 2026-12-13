import 'package:flutter/material.dart';

import '../services/professional_service.dart';
import 'professional_details_screen.dart';

class ProfessionalsScreen extends StatelessWidget {
  final String? category;

  const ProfessionalsScreen({super.key, this.category});

  @override
  Widget build(BuildContext context) {
    final professionals = ProfessionalService.professionals
        .where((p) => category == null || p.category == category)
        .toList();

    return Scaffold(
      appBar: AppBar(title: Text(category ?? 'Professionnels')),
      body: ListView.builder(
        padding: const EdgeInsets.all(15),
        itemCount: professionals.length,
        itemBuilder: (context, index) {
          final professional = professionals[index];

          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              contentPadding: const EdgeInsets.all(15),
              leading: const CircleAvatar(child: Icon(Icons.person)),
              title: Text(
                professional.name,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(professional.category),
                  Text(professional.location),
                  Text('⭐ ${professional.rating}/5'),
                  Text('${professional.price} CAD/h'),
                  Text(
                    professional.available ? 'Disponible' : 'Indisponible',
                    style: TextStyle(
                      color: professional.available ? Colors.green : Colors.red,
                    ),
                  ),
                ],
              ),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        ProfessionalDetailsScreen(professional: professional),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

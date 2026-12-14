import 'settings_screen.dart';
import 'dashboard_screen.dart';

import 'package:flutter/material.dart';

import 'professionals_screen.dart';
import 'my_reservations_screen.dart';
import 'favorites_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('ProFinder'), centerTitle: true),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Bienvenue sur ProFinder',
              style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            const Text(
              'Trouvez facilement un professionnel près de chez vous.',
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 25),
            TextField(
              readOnly: true,
              decoration: const InputDecoration(
                hintText: 'Rechercher un professionnel',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const ProfessionalsScreen(),
                  ),
                );
              },
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              icon: const Icon(Icons.calendar_month),
              label: const Text('Mes réservations'),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const MyReservationsScreen(),
                  ),
                );
              },
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              icon: const Icon(Icons.favorite, color: Colors.red),
              label: const Text('Mes favoris'),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const FavoritesScreen(),
                  ),
                );
              },
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              icon: const Icon(Icons.dashboard),
              label: const Text('Tableau de bord'),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const DashboardScreen(),
                  ),
                );
              },
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              icon: const Icon(Icons.settings),
              label: const Text('Paramètres'),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const SettingsScreen(),
                  ),
                );
              },
            ),
            const SizedBox(height: 30),
            const Text(
              'Catégories de services',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 15),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.5,
              children: const [
                CategoryCard('Plomberie', Icons.plumbing),
                CategoryCard('Électricité', Icons.electrical_services),
                CategoryCard('Peinture', Icons.format_paint),
                CategoryCard('Mécanique', Icons.build),
                CategoryCard('Jardinage', Icons.grass),
                CategoryCard('Nettoyage', Icons.cleaning_services),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class CategoryCard extends StatelessWidget {
  final String name;
  final IconData icon;

  const CategoryCard(this.name, this.icon, {super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ProfessionalsScreen(category: name),
            ),
          );
        },
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 35, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 10),
            Text(
              name,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}

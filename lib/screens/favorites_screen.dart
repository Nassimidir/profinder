import 'package:flutter/material.dart';

import '../models/professional.dart';
import '../services/professional_service.dart';
import '../services/favorite_service.dart';
import 'professional_details_screen.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  late Future<List<Professional>> favoritesFuture;

  @override
  void initState() {
    super.initState();
    favoritesFuture = loadFavorites();
  }

  Future<List<Professional>> loadFavorites() async {
    final ids = await FavoriteService.getFavorites();

    return ProfessionalService.professionals
        .where((professional) => ids.contains(professional.id))
        .toList();
  }

  void refreshFavorites() {
    setState(() {
      favoritesFuture = loadFavorites();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mes favoris')),
      body: FutureBuilder<List<Professional>>(
        future: favoritesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return const Center(
              child: Text('Erreur de chargement des favoris'),
            );
          }

          final favorites = snapshot.data ?? [];

          if (favorites.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.favorite_border, size: 80, color: Colors.grey),
                  SizedBox(height: 20),
                  Text(
                    'Aucun favori enregistré',
                    style: TextStyle(fontSize: 20),
                  ),
                  SizedBox(height: 10),
                  Text('Ajoutez vos professionnels préférés.'),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(15),
            itemCount: favorites.length,
            itemBuilder: (context, index) {
              final professional = favorites[index];

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  leading: const CircleAvatar(child: Icon(Icons.person)),
                  title: Text(
                    professional.name,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    '${professional.category}\n'
                    '${professional.rating}/5 - '
                    '${professional.price} CAD/h',
                  ),
                  isThreeLine: true,
                  trailing: const Icon(Icons.favorite, color: Colors.red),
                  onTap: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ProfessionalDetailsScreen(
                          professional: professional,
                        ),
                      ),
                    );

                    if (mounted) {
                      refreshFavorites();
                    }
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}

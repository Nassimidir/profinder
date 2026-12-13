import 'package:flutter/material.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ProFinder'),
        backgroundColor: Colors.blue.shade800,
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Bienvenue sur ProFinder',
              style: TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Trouvez un professionnel près de chez vous.',
            ),
            const SizedBox(height: 25),
            const Text(
              'Catégories de services',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 15),
            Expanded(
              child: GridView.count(
                crossAxisCount: 2,
                mainAxisExtent: 120,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
        
                children: const [
                  Card(child: Center(child: Text('Plomberie'))),
                  Card(child: Center(child: Text('Électricité'))),
                  Card(child: Center(child: Text('Peinture'))),
                  Card(child: Center(child: Text('Mécanique'))),
                  Card(child: Center(child: Text('Jardinage'))),
                  Card(child: Center(child: Text('Nettoyage'))),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
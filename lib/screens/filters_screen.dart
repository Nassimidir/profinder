import 'package:flutter/material.dart';

class ProfessionalFilters {
  final double maxPrice;
  final double minRating;
  final bool availableOnly;

  const ProfessionalFilters({
    this.maxPrice = 150,
    this.minRating = 0,
    this.availableOnly = false,
  });
}

class FiltersScreen extends StatefulWidget {
  final ProfessionalFilters filters;

  const FiltersScreen({super.key, required this.filters});

  @override
  State<FiltersScreen> createState() => _FiltersScreenState();
}

class _FiltersScreenState extends State<FiltersScreen> {
  late double maxPrice;
  late double minRating;
  late bool availableOnly;

  @override
  void initState() {
    super.initState();
    maxPrice = widget.filters.maxPrice;
    minRating = widget.filters.minRating;
    availableOnly = widget.filters.availableOnly;
  }

  void resetFilters() {
    setState(() {
      maxPrice = 150;
      minRating = 0;
      availableOnly = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Filtres'),
        actions: [
          IconButton(
            onPressed: resetFilters,
            icon: const Icon(Icons.refresh),
            tooltip: 'Réinitialiser',
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Tarif horaire maximum',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          Text('${maxPrice.toStringAsFixed(0)} CAD/h'),
          Slider(
            value: maxPrice,
            min: 0,
            max: 150,
            divisions: 30,
            label: maxPrice.toStringAsFixed(0),
            onChanged: (value) {
              setState(() {
                maxPrice = value;
              });
            },
          ),
          const Divider(),
          const SizedBox(height: 20),
          const Text(
            'Évaluation minimale',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          Text('${minRating.toStringAsFixed(1)}/5'),
          Slider(
            value: minRating,
            min: 0,
            max: 5,
            divisions: 10,
            label: minRating.toStringAsFixed(1),
            onChanged: (value) {
              setState(() {
                minRating = value;
              });
            },
          ),
          const Divider(),
          SwitchListTile(
            title: const Text('Professionnels disponibles uniquement'),
            value: availableOnly,
            onChanged: (value) {
              setState(() {
                availableOnly = value;
              });
            },
          ),
          const SizedBox(height: 30),
          FilledButton.icon(
            icon: const Icon(Icons.check),
            label: const Text('Appliquer les filtres'),
            onPressed: () {
              Navigator.pop(
                context,
                ProfessionalFilters(
                  maxPrice: maxPrice,
                  minRating: minRating,
                  availableOnly: availableOnly,
                ),
              );
            },
          ),
          const SizedBox(height: 10),
          OutlinedButton(
            onPressed: resetFilters,
            child: const Text('Réinitialiser les filtres'),
          ),
        ],
      ),
    );
  }
}

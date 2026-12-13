import 'package:flutter/material.dart';

import '../services/professional_service.dart';
import 'professional_details_screen.dart';
import 'filters_screen.dart';

class ProfessionalsScreen extends StatefulWidget {
  final String? category;

  const ProfessionalsScreen({super.key, this.category});

  @override
  State<ProfessionalsScreen> createState() => _ProfessionalsScreenState();
}

class _ProfessionalsScreenState extends State<ProfessionalsScreen> {
  String searchQuery = '';

  ProfessionalFilters filters = const ProfessionalFilters();

  Future<void> openFilters() async {
    final result = await Navigator.push<ProfessionalFilters>(
      context,
      MaterialPageRoute(builder: (context) => FiltersScreen(filters: filters)),
    );

    if (result != null && mounted) {
      setState(() {
        filters = result;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final professionals = ProfessionalService.professionals.where((p) {
      final matchesCategory =
          widget.category == null || p.category == widget.category;

      final query = searchQuery.trim().toLowerCase();

      final matchesSearch =
          p.name.toLowerCase().contains(query) ||
          p.category.toLowerCase().contains(query) ||
          p.location.toLowerCase().contains(query);

      return matchesCategory && matchesSearch;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.category ?? 'Professionnels'),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            tooltip: 'Filtres',
            onPressed: openFilters,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(15),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Rechercher un professionnel...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
              onChanged: (value) {
                setState(() {
                  searchQuery = value;
                });
              },
            ),
          ),
          Expanded(
            child: professionals.isEmpty
                ? const Center(child: Text('Aucun professionnel trouvé'))
                : ListView.builder(
                    padding: const EdgeInsets.all(15),
                    itemCount: professionals.length,
                    itemBuilder: (context, index) {
                      final professional = professionals[index];

                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(15),
                          leading: const CircleAvatar(
                            child: Icon(Icons.person),
                          ),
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
                                professional.available
                                    ? 'Disponible'
                                    : 'Indisponible',
                                style: TextStyle(
                                  color: professional.available
                                      ? Colors.green
                                      : Colors.red,
                                ),
                              ),
                            ],
                          ),
                          trailing: const Icon(Icons.arrow_forward_ios),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => ProfessionalDetailsScreen(
                                  professional: professional,
                                ),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

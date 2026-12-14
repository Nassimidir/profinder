import '../services/theme_service.dart';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool ascendingDate = true;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadSettings();
  }

  Future<void> loadSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      if (!mounted) return;

      setState(() {
        ascendingDate = prefs.getBool('ascending_date') ?? true;
      });
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  Future<void> saveSettings(bool value) async {
    setState(() => isLoading = true);

    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = await prefs.setBool('ascending_date', value);

      if (!saved) {
        throw Exception('Erreur de sauvegarde');
      }

      if (!mounted) return;

      setState(() => ascendingDate = value);

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Préférence enregistrée')));
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Erreur de sauvegarde')));
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Paramètres')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Préférences',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 15),
          Card(
            child: SwitchListTile(
              secondary: const Icon(Icons.sort),
              title: const Text('Date croissante'),
              subtitle: const Text('Ordre de tri par défaut des réservations'),
              value: ascendingDate,
              onChanged: isLoading ? null : saveSettings,
            ),
          ),
          const SizedBox(height: 10),
          Card(
            child: ValueListenableBuilder<ThemeMode>(
              valueListenable: ThemeService.mode,
              builder: (context, mode, child) {
                return SwitchListTile(
                  secondary: const Icon(Icons.dark_mode),
                  title: const Text('Mode sombre'),
                  subtitle: const Text('Modifier l’apparence'),
                  value: mode == ThemeMode.dark,
                  onChanged: (value) async {
                    try {
                      await ThemeService.setDarkMode(value);
                    } catch (e) {
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Erreur de sauvegarde du theme'),
                        ),
                      );
                    }
                  },
                );
              },
            ),
          ),
          const SizedBox(height: 25),
          const Text(
            'À propos',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const Card(
            child: Column(
              children: [
                ListTile(
                  leading: Icon(Icons.apps),
                  title: Text('ProFinder'),
                  subtitle: Text('Recherche de professionnels'),
                ),
                Divider(),
                ListTile(
                  leading: Icon(Icons.info_outline),
                  title: Text('Version'),
                  subtitle: Text('1.0.0'),
                ),
                Divider(),
                ListTile(
                  leading: Icon(Icons.storage),
                  title: Text('Stockage local'),
                  subtitle: Text(
                    'Vos réservations et favoris sont enregistrés localement.',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

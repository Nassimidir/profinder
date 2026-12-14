import 'package:shared_preferences/shared_preferences.dart';

class FavoriteService {
  static const String _key = 'favorites';

  static Future<List<int>> getFavorites() async {
    final prefs = await SharedPreferences.getInstance();

    final favorites = prefs.getStringList(_key) ?? [];

    return favorites.map(int.parse).toList();
  }

  static Future<bool> isFavorite(int id) async {
    final favorites = await getFavorites();
    return favorites.contains(id);
  }

  static Future<void> toggleFavorite(int id) async {
    final prefs = await SharedPreferences.getInstance();
    final favorites = await getFavorites();

    if (favorites.contains(id)) {
      favorites.remove(id);
    } else {
      favorites.add(id);
    }

    final saved = await prefs.setStringList(
      _key,
      favorites.map((id) => id.toString()).toList(),
    );

    if (!saved) {
      throw Exception('Erreur de sauvegarde des favoris');
    }
  }
}

import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/recipe.dart';

/// Each saved recipe takes one JSON string in the list.
class RecipeStore {
  static const String _key = 'user_recipes';
  final _preferences = SharedPreferencesAsync();

  Future<List<Recipe>> read() async {
    final entries = await _preferences.getStringList(_key) ?? [];
    final recipes = <Recipe>[];
    for (final entry in entries) {
      recipes.add(Recipe.fromJson(jsonDecode(entry)));
    }
    return recipes;
  }

  Future<void> write(List<Recipe> recipes) async {
    final entries = <String>[];
    for (final recipe in recipes) {
      entries.add(jsonEncode(recipe.toJson()));
    }
    await _preferences.setStringList(_key, entries);
  }
}

import 'dart:async';

import '../models/ingredient.dart';
import '../models/measure_unit.dart';
import '../models/recipe.dart';
import '../models/recipe_step.dart';
import 'ingredient_catalog.dart';
import 'recipe_store.dart';

/// Keeps the sample dishes and looks up the products used in the form.
class RecipeManager {
  final _store = RecipeStore();
  Future<void> _lastSave = Future.value();

  static const _recipes = <Recipe>[
    Recipe(
      id: 1,
      name: 'Лосось в соусе терияки',
      duration: 45,
      photo: 'assets/images/salmon.jpg',
    ),
    Recipe(
      id: 2,
      name: 'Поке боул с сыром тофу',
      duration: 30,
      photo: 'assets/images/poke.jpg',
    ),
    Recipe(
      id: 3,
      name: 'Стейк из говядины по-грузински с кукурузой',
      duration: 75,
      photo: 'assets/images/steak.jpg',
    ),
    Recipe(
      id: 4,
      name: 'Тосты с голубикой и бананом',
      duration: 45,
      photo: 'assets/images/toast.jpg',
    ),
    Recipe(
      id: 5,
      name: 'Паста с морепродуктами',
      duration: 25,
      photo: 'assets/images/pasta.jpg',
    ),
    Recipe(
      id: 6,
      name: 'Бургер с двумя котлетами',
      duration: 60,
      photo: 'assets/images/burger.jpg',
    ),
    Recipe(
      id: 7,
      name: 'Пицца Маргарита домашняя',
      duration: 25,
      photo: 'assets/images/pizza.jpg',
    ),
  ];

  List<Ingredient> getIngredients() => ingredientCatalog;

  List<MeasureUnit> getMeasureUnits() => measureUnitCatalog;

  Ingredient getIngredient(int id) {
    return getIngredients().firstWhere((item) => item.id == id);
  }

  MeasureUnit getUnit(Ingredient ingredient) {
    return getMeasureUnits().firstWhere(
      (unit) => unit.id == ingredient.measureUnitId,
    );
  }

  /// New recipes go before the sample dishes.
  Future<List<Recipe>> getRecipes() async {
    await _lastSave;
    final recipes = await _store.read();
    recipes.addAll(_recipes);
    return recipes;
  }

  int _nextId(List<Recipe> saved) {
    int lastId = _recipes.last.id;
    for (final recipe in saved) {
      if (recipe.id > lastId) {
        lastId = recipe.id;
      }
    }
    return lastId + 1;
  }

  /// Add up the seconds first, then round the total up to minutes.
  int _cookingMinutes(List<RecipeStep> steps) {
    int seconds = 0;
    for (final step in steps) {
      seconds += step.duration;
    }
    return (seconds / 60).ceil();
  }

  Future<void> saveRecipe({
    required String name,
    required List<RecipeIngredient> ingredients,
    required List<RecipeStep> steps,
  }) async {
    final items = List.of(ingredients);
    final instructions = List.of(steps);

    // Two saves must read and update the list in turn.
    final previousSave = _lastSave;
    final finished = Completer<void>();
    _lastSave = finished.future;
    try {
      await previousSave;
      final saved = await _store.read();
      final recipe = Recipe(
        id: _nextId(saved),
        name: name,
        duration: _cookingMinutes(instructions),
        ingredients: items,
        steps: instructions,
      );
      saved.insert(0, recipe);
      await _store.write(saved);
    } finally {
      finished.complete();
    }
  }
}

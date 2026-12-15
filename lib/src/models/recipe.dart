import 'ingredient.dart';
import 'recipe_step.dart';

/// A recipe from the catalog or from the new recipe form.
class Recipe {
  const Recipe({
    required this.id,
    required this.name,
    required this.duration,
    this.photo = '',
    this.ingredients = const [],
    this.steps = const [],
  });

  final int id;
  final String name;

  /// The catalog shows the total time in minutes.
  final int duration;

  /// An asset path, a URL or an empty string for a new recipe.
  final String photo;
  final List<RecipeIngredient> ingredients;
  final List<RecipeStep> steps;

  /// Older recipes only have a name, a picture and a cooking time.
  factory Recipe.fromJson(Map<String, dynamic> json) {
    final ingredients = <RecipeIngredient>[];
    for (final item in json['recipeIngredients'] ?? []) {
      ingredients.add(RecipeIngredient.fromJson(item));
    }

    final steps = <RecipeStep>[];
    for (final item in json['steps'] ?? []) {
      steps.add(RecipeStep.fromJson(item));
    }

    return Recipe(
      id: json['id'],
      name: json['name'],
      duration: json['duration'],
      photo: json['photo'] ?? '',
      ingredients: ingredients,
      steps: steps,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'duration': duration,
      'photo': photo,
      'recipeIngredients': [for (final item in ingredients) item.toJson()],
      'steps': [for (final step in steps) step.toJson()],
    };
  }
}

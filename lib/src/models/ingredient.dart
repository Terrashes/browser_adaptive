/// A product from the list in the ingredient dialog.
class Ingredient {
  const Ingredient({
    required this.id,
    required this.name,
    required this.caloriesForUnit,
    required this.measureUnitId,
  });

  final int id;
  final String name;
  final double caloriesForUnit;
  final int measureUnitId;
}

/// The amount of one product used in a recipe.
class RecipeIngredient {
  const RecipeIngredient({required this.ingredientId, required this.count});

  final int ingredientId;
  final int count;

  factory RecipeIngredient.fromJson(Map<String, dynamic> json) {
    return RecipeIngredient(
      ingredientId: json['ingredient']['id'],
      count: json['count'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'ingredient': {'id': ingredientId},
      'count': count,
    };
  }
}

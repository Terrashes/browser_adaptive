import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:otus_add_recipe/main.dart';
import 'package:otus_add_recipe/src/data/recipe_manager.dart';
import 'package:otus_add_recipe/src/screens/recipes_page.dart';
import 'package:otus_add_recipe/src/widgets/recipe_card.dart';

import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

void main() {
  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });

  testWidgets('displays the local recipes in a scrollable list', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(428, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final manager = RecipeManager();
    final recipes = await manager.getRecipes();
    await tester.pumpWidget(const OtusFoodApp());
    await tester.pumpAndSettle();

    expect(find.byType(Scaffold), findsOneWidget);
    expect(find.text(recipes.first.name), findsOneWidget);
    expect(find.text('1 час 15 минут'), findsOneWidget);

    final lastRecipe = find.text(recipes.last.name).hitTestable();
    expect(lastRecipe, findsNothing);

    await tester.drag(find.byType(Scrollable), const Offset(0, -650));
    await tester.pumpAndSettle();

    expect(lastRecipe, findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('shows an empty state when no recipes are provided', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: RecipeList(recipes: [])),
      ),
    );

    expect(find.text('Рецептов пока нет'), findsOneWidget);
    expect(find.byType(RecipeCard), findsNothing);
  });
}

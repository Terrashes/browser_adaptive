import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:otus_add_recipe/main.dart';
import 'package:otus_add_recipe/src/data/recipe_manager.dart';
import 'package:otus_add_recipe/src/models/ingredient.dart';
import 'package:otus_add_recipe/src/screens/recipes_page.dart';
import 'package:otus_add_recipe/src/widgets/recipe_card.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

void main() {
  setUp(() {
    // Each test starts with an empty list of user recipes.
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

  testWidgets('keeps the draft when the window changes orientation', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(428, 800);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const OtusFoodApp());
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Добавить рецепт'));
    await tester.pumpAndSettle();

    final form = find.byType(SingleChildScrollView);
    expect(tester.getSize(form).width, 428);
    await tester.enterText(_field('Название рецепта'), 'Омлет');
    tester.view.physicalSize = const Size(1200, 800);
    await tester.pumpAndSettle();
    expect(tester.getSize(form).width, 600);
    expect(tester.getCenter(form).dx, 600);
    expect(find.text('Омлет'), findsOneWidget);

    tester.view.physicalSize = const Size(640, 360);
    await tester.pumpAndSettle();
    expect(tester.getSize(form).width, 320);
    for (final label in ['Добавить ингредиент', 'Добавить шаг']) {
      await _tapText(tester, label);
      final dialog = tester.widget<AlertDialog>(find.byType(AlertDialog));
      expect(dialog.constraints?.maxWidth, 320);
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
    }
    expect(find.text('Омлет'), findsOneWidget);
  });

  testWidgets('validates the dialogs and adds a recipe to the catalog', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(428, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(const OtusFoodApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Добавить рецепт'));
    await tester.pumpAndSettle();
    expect(find.text('Новый рецепт'), findsOneWidget);
    expect(find.byType(Placeholder), findsOneWidget);

    await _tapText(tester, 'Сохранить рецепт');
    expect(find.text('Введите название рецепта'), findsOneWidget);
    expect(find.text('Добавьте хотя бы один ингредиент'), findsOneWidget);
    expect(find.text('Добавьте хотя бы один шаг'), findsOneWidget);
    await tester.enterText(
      _field('Название рецепта'),
      '  Курица в соевом соусе  ',
    );

    await _tapText(tester, 'Добавить ингредиент');
    await _tapText(tester, 'Добавить');
    expect(find.text('Выберите ингредиент'), findsOneWidget);
    expect(find.text('Введите целое число больше нуля'), findsOneWidget);

    await tester.tap(find.byType(DropdownButton<Ingredient>));
    await tester.pumpAndSettle();
    await _tapText(tester, 'Соевый соус');
    await tester.enterText(_field('Количество'), '8');
    await _tapText(tester, 'Добавить');
    expect(find.text('8 ст. ложек'), findsOneWidget);

    await _tapText(tester, 'Добавить шаг');
    await tester.enterText(_field('Секунды'), '60');
    await _tapText(tester, 'Добавить');
    expect(find.text('Введите описание шага'), findsOneWidget);
    expect(find.text('От 0 до 59'), findsOneWidget);

    await tester.enterText(_field('Описание шага'), 'Смешать курицу с соусом');
    await tester.enterText(_field('Минуты'), '5');
    await tester.enterText(_field('Секунды'), '30');
    await _tapText(tester, 'Добавить');
    expect(find.text('05:30'), findsOneWidget);

    await _tapText(tester, 'Сохранить рецепт');
    expect(find.text('Новый рецепт'), findsNothing);
    expect(find.text('Курица в соевом соусе'), findsOneWidget);
    expect(find.text('6 минут'), findsOneWidget);

    // A new manager reads the saved recipe, including its ingredients and steps.
    final recipes = await RecipeManager().getRecipes();
    final recipe = recipes.first;
    expect(recipe.name, 'Курица в соевом соусе');
    expect(recipe.ingredients.single.count, 8);
    expect(recipe.steps.single.name, 'Смешать курицу с соусом');
    expect(recipe.steps.single.duration, 330);
    expect(tester.takeException(), isNull);
  });
}

Finder _field(String label) => find.byWidgetPredicate(
  (widget) => widget is TextField && widget.decoration?.labelText == label,
);

Future<void> _tapText(WidgetTester tester, String label) async {
  final target = find.text(label);
  await tester.ensureVisible(target);
  await tester.tap(target);
  await tester.pumpAndSettle();
}

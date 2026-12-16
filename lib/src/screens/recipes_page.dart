import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/recipe_manager.dart';
import '../models/recipe.dart';
import '../widgets/recipe_card.dart';
import 'add_recipe_page.dart';

/// Loads the list when the catalog opens.
class RecipesPage extends StatefulWidget {
  const RecipesPage({super.key});

  @override
  State<RecipesPage> createState() => _RecipesPageState();
}

class _RecipesPageState extends State<RecipesPage> {
  final _manager = RecipeManager();
  final _scrollController = ScrollController();
  late Future<List<Recipe>> _recipes;

  @override
  void initState() {
    super.initState();
    _recipes = _manager.getRecipes();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _reload() {
    setState(() {
      _recipes = _manager.getRecipes();
    });
  }

  /// Only a saved recipe brings the list back to the first card.
  Future<void> _addRecipe() async {
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (context) => AddRecipePage(manager: _manager)),
    );
    if (!mounted || saved != true) {
      return;
    }
    if (_scrollController.hasClients) {
      _scrollController.jumpTo(0);
    }
    _reload();
  }

  Widget _buildList(
    BuildContext context,
    AsyncSnapshot<List<Recipe>> snapshot,
  ) {
    if (snapshot.hasError) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('Не удалось загрузить рецепты'),
          TextButton(onPressed: _reload, child: const Text('Повторить')),
        ],
      );
    }
    if (!snapshot.hasData) {
      return const CircularProgressIndicator();
    }
    return RecipeList(recipes: snapshot.data!, controller: _scrollController);
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        floatingActionButton: FloatingActionButton(
          tooltip: 'Добавить рецепт',
          shape: const CircleBorder(),
          backgroundColor: Theme.of(context).colorScheme.primary,
          foregroundColor: Theme.of(context).colorScheme.onPrimary,
          onPressed: _addRecipe,
          child: const Icon(Icons.add),
        ),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: FutureBuilder<List<Recipe>>(
                future: _recipes,
                builder: _buildList,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// One card for each recipe in the catalog.
class RecipeList extends StatelessWidget {
  const RecipeList({super.key, required this.recipes, this.controller});

  final List<Recipe> recipes;
  final ScrollController? controller;

  @override
  Widget build(BuildContext context) {
    if (recipes.isEmpty) {
      return const Text('Рецептов пока нет');
    }
    return ListView.separated(
      controller: controller,
      padding: const EdgeInsets.fromLTRB(16, 32, 16, 88),
      itemCount: recipes.length,
      separatorBuilder: (_, _) => const SizedBox(height: 24),
      itemBuilder: (context, index) => RecipeCard(recipe: recipes[index]),
    );
  }
}

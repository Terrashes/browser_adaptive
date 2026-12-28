import 'package:flutter/material.dart';

import '../data/recipe_manager.dart';
import '../models/ingredient.dart';
import '../models/recipe_step.dart';
import '../widgets/ingredient_dialog.dart';
import '../widgets/recipe_step_dialog.dart';

/// Keeps the draft until the user saves it or goes back to the catalog.
class AddRecipePage extends StatefulWidget {
  const AddRecipePage({super.key, required this.manager});

  final RecipeManager manager;

  @override
  State<AddRecipePage> createState() => _AddRecipePageState();
}

class _AddRecipePageState extends State<AddRecipePage> {
  final _nameKey = GlobalKey();
  final _ingredients = <RecipeIngredient>[];
  final _steps = <RecipeStep>[];
  String _name = '';
  bool _showErrors = false;
  bool _saving = false;
  bool _saveFailed = false;

  /// Without an index the dialog adds a new ingredient.
  Future<void> _editIngredient([int? index]) async {
    final item = await showDialog<RecipeIngredient>(
      context: context,
      builder: (context) => IngredientDialog(
        manager: widget.manager,
        item: index == null ? null : _ingredients[index],
      ),
    );
    if (!mounted || item == null) {
      return;
    }
    setState(() {
      if (index == null) {
        _ingredients.add(item);
      } else {
        _ingredients[index] = item;
      }
    });
  }

  Future<void> _editStep([int? index]) async {
    final step = await showDialog<RecipeStep>(
      context: context,
      builder: (context) =>
          RecipeStepDialog(step: index == null ? null : _steps[index]),
    );
    if (!mounted || step == null) {
      return;
    }
    setState(() {
      if (index == null) {
        _steps.add(step);
      } else {
        _steps[index] = step;
      }
    });
  }

  Future<void> _save() async {
    if (_saving) {
      return;
    }
    if (_name.isEmpty || _ingredients.isEmpty || _steps.isEmpty) {
      setState(() {
        _showErrors = true;
        _saveFailed = false;
      });
      // The name can be above the visible part of a long recipe.
      if (_name.isEmpty) {
        Scrollable.ensureVisible(_nameKey.currentContext!);
      }
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() {
      _saving = true;
      _saveFailed = false;
    });
    try {
      await widget.manager.saveRecipe(
        name: _name,
        ingredients: _ingredients,
        steps: _steps,
      );
    } catch (_) {
      if (mounted) {
        setState(() {
          _saving = false;
          _saveFailed = true;
        });
      }
      return;
    }
    if (mounted) {
      Navigator.pop(context, true);
    }
  }

  Widget _buildPhoto() {
    final theme = Theme.of(context);
    final color = theme.colorScheme.secondary;
    return Container(
      height: 214.0,
      color: theme.scaffoldBackgroundColor,
      child: Placeholder(
        color: color.withValues(alpha: 0.35),
        strokeWidth: 1.0,
        child: Center(
          child: Container(
            padding: const EdgeInsets.all(8.0),
            color: theme.scaffoldBackgroundColor,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: 8.0,
              children: [
                Icon(Icons.image_outlined, size: 36.0, color: color),
                Text('Фото рецепта', style: TextStyle(color: color)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildActions(VoidCallback edit, VoidCallback remove) {
    final color = Theme.of(context).colorScheme.secondary;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: 'Редактировать',
          onPressed: _saving ? null : edit,
          icon: const Icon(Icons.edit_outlined),
          color: color,
        ),
        IconButton(
          tooltip: 'Удалить',
          onPressed: _saving ? null : remove,
          icon: const Icon(Icons.delete_outline),
          color: color,
        ),
      ],
    );
  }

  Widget _buildIngredient(int index) {
    final item = _ingredients[index];
    final product = widget.manager.getIngredient(item.ingredientId);
    final unit = widget.manager.getUnit(product);
    return Card.outlined(
      child: ListTile(
        contentPadding: const EdgeInsets.only(left: 12.0, right: 4.0),
        title: Text(
          product.name,
          style: Theme.of(context).textTheme.titleSmall,
        ),
        subtitle: Text(unit.format(item.count)),
        trailing: _buildActions(
          () => _editIngredient(index),
          () => setState(() => _ingredients.removeAt(index)),
        ),
      ),
    );
  }

  Widget _buildStep(int index) {
    final step = _steps[index];
    return Card.outlined(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12.0, 12.0, 4.0, 4.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 4.0,
          children: [
            Text(
              'Шаг ${index + 1}',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            Text(step.name),
            Row(
              children: [
                Expanded(child: Text(step.time)),
                _buildActions(
                  () => _editStep(index),
                  () => setState(() => _steps.removeAt(index)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _emptyList(String label, String error) {
    final theme = Theme.of(context);
    return Text(
      _showErrors ? error : label,
      textAlign: TextAlign.center,
      style: theme.textTheme.bodySmall?.copyWith(
        color: _showErrors ? theme.colorScheme.error : null,
      ),
    );
  }

  Widget _addButton(String label, VoidCallback onPressed) {
    return Center(
      child: OutlinedButton(
        onPressed: _saving ? null : onPressed,
        child: Text(label),
      ),
    );
  }

  Widget _buildForm() {
    final theme = Theme.of(context);
    final titleStyle = theme.textTheme.titleSmall?.copyWith(
      color: theme.colorScheme.secondary,
      fontSize: 16.0,
    );
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16.0,
        children: [
          TextField(
            key: _nameKey,
            enabled: !_saving,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: 'Название рецепта',
              errorText: _showErrors && _name.isEmpty
                  ? 'Введите название рецепта'
                  : null,
            ),
            onChanged: (value) => setState(() => _name = value.trim()),
          ),
          _buildPhoto(),
          Text('Ингредиенты', style: titleStyle),
          if (_ingredients.isEmpty)
            _emptyList('Нет ингредиентов', 'Добавьте хотя бы один ингредиент'),
          for (int i = 0; i < _ingredients.length; i++) _buildIngredient(i),
          _addButton('Добавить ингредиент', _editIngredient),
          Text('Шаги приготовления', style: titleStyle),
          if (_steps.isEmpty)
            _emptyList('Нет шагов приготовления', 'Добавьте хотя бы один шаг'),
          for (int i = 0; i < _steps.length; i++) _buildStep(i),
          _addButton('Добавить шаг', _editStep),
          if (_saveFailed)
            Text(
              'Не удалось сохранить рецепт. Попробуйте ещё раз.',
              textAlign: TextAlign.center,
              style: TextStyle(color: theme.colorScheme.error),
            ),
          Center(
            child: FilledButton(
              onPressed: _saving ? null : _save,
              child: Text(_saving ? 'Сохраняем…' : 'Сохранить рецепт'),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Measure the whole window before the keyboard takes up part of the page.
    return OrientationBuilder(builder: _buildPage);
  }

  Widget _buildPage(BuildContext context, Orientation orientation) {
    final colors = Theme.of(context).colorScheme;
    return PopScope(
      canPop: !_saving,
      child: Scaffold(
        backgroundColor: colors.surface,
        appBar: AppBar(
          centerTitle: true,
          elevation: 2.0,
          backgroundColor: colors.surface,
          title: Text(
            'Новый рецепт',
            style: TextStyle(color: colors.secondary),
          ),
        ),
        body: SafeArea(
          top: false,
          child: Align(
            alignment: Alignment.topCenter,
            child: FractionallySizedBox(
              widthFactor: orientation == Orientation.landscape ? 0.5 : 1.0,
              child: _buildForm(),
            ),
          ),
        ),
      ),
    );
  }
}

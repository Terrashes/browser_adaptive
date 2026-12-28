import 'package:flutter/material.dart';

import '../data/recipe_manager.dart';
import '../models/ingredient.dart';
import '../theme/app_theme.dart';

/// Selects a product and the amount needed for the dish.
class IngredientDialog extends StatefulWidget {
  const IngredientDialog({super.key, required this.manager, this.item});

  final RecipeManager manager;
  final RecipeIngredient? item;

  @override
  State<IngredientDialog> createState() => _IngredientDialogState();
}

class _IngredientDialogState extends State<IngredientDialog> {
  final _formKey = GlobalKey<FormState>();
  Ingredient? _product;
  String _count = '';

  @override
  void initState() {
    super.initState();
    final item = widget.item;
    if (item != null) {
      _product = widget.manager.getIngredient(item.ingredientId);
      _count = item.count.toString();
    }
  }

  String? _checkCount(String? value) {
    final count = int.tryParse(value ?? '', radix: 10);
    if (count == null || count <= 0) {
      return 'Введите целое число больше нуля';
    }
    return null;
  }

  void _save() {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    final item = RecipeIngredient(
      ingredientId: _product!.id,
      count: int.parse(_count, radix: 10),
    );
    Navigator.pop(context, item);
  }

  @override
  Widget build(BuildContext context) {
    final product = _product;
    final unit = product == null ? null : widget.manager.getUnit(product);
    return AlertDialog(
      constraints: recipeDialogConstraints(context),
      scrollable: true,
      title: const Text('Ингредиент'),
      content: Form(
        key: _formKey,
        child: Column(
          spacing: 12.0,
          children: [
            DropdownButtonFormField<Ingredient>(
              initialValue: product,
              isExpanded: true,
              menuMaxHeight: 320.0,
              decoration: const InputDecoration(
                labelText: 'Название ингредиента',
              ),
              items: [
                for (final item in widget.manager.getIngredients())
                  DropdownMenuItem(
                    value: item,
                    child: Text(item.name, overflow: TextOverflow.ellipsis),
                  ),
              ],
              // The unit next to the amount depends on the selected product.
              onChanged: (value) {
                setState(() {
                  _product = value;
                });
              },
              validator: (value) =>
                  value == null ? 'Выберите ингредиент' : null,
            ),
            TextFormField(
              initialValue: _count,
              decoration: InputDecoration(
                labelText: 'Количество',
                suffixText: unit?.one,
              ),
              keyboardType: TextInputType.number,
              onChanged: (value) => _count = value,
              validator: _checkCount,
              onFieldSubmitted: (_) => _save(),
            ),
          ],
        ),
      ),
      actionsAlignment: MainAxisAlignment.center,
      actions: [
        FilledButton(
          onPressed: _save,
          child: Text(widget.item == null ? 'Добавить' : 'Сохранить'),
        ),
      ],
    );
  }
}

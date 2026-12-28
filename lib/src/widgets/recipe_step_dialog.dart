import 'package:flutter/material.dart';

import '../models/recipe_step.dart';
import '../theme/app_theme.dart';

/// Edits the instruction and the time of one cooking step.
class RecipeStepDialog extends StatefulWidget {
  const RecipeStepDialog({super.key, this.step});

  final RecipeStep? step;

  @override
  State<RecipeStepDialog> createState() => _RecipeStepDialogState();
}

class _RecipeStepDialogState extends State<RecipeStepDialog> {
  final _formKey = GlobalKey<FormState>();
  String _name = '';
  String _minutes = '';
  String _seconds = '';

  @override
  void initState() {
    super.initState();
    final step = widget.step;
    if (step != null) {
      _name = step.name;
      _minutes = (step.duration ~/ 60).toString();
      _seconds = (step.duration % 60).toString().padLeft(2, '0');
    }
  }

  /// A step can take only seconds or only minutes.
  int? _readTime(String value) {
    if (value.trim().isEmpty) {
      return 0;
    }
    return int.tryParse(value, radix: 10);
  }

  String? _checkMinutes(String? value) {
    final minutes = _readTime(value ?? '');
    if (minutes == null || minutes < 0 || minutes > 9999) {
      return 'От 0 до 9999';
    }
    return null;
  }

  String? _checkSeconds(String? value) {
    final seconds = _readTime(value ?? '');
    if (seconds == null || seconds < 0 || seconds > 59) {
      return 'От 0 до 59';
    }
    if (seconds == 0 && _readTime(_minutes) == 0) {
      return 'Укажите время';
    }
    return null;
  }

  void _save() {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    final minutes = _readTime(_minutes)!;
    final seconds = _readTime(_seconds)!;
    final step = RecipeStep(
      name: _name.trim(),
      duration: minutes * 60 + seconds,
    );
    Navigator.pop(context, step);
  }

  Widget _buildTimer() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8.0,
      children: [
        Expanded(
          child: TextFormField(
            initialValue: _minutes,
            decoration: const InputDecoration(
              labelText: 'Минуты',
              hintText: '00',
            ),
            keyboardType: TextInputType.number,
            textInputAction: TextInputAction.next,
            onChanged: (value) => _minutes = value,
            validator: _checkMinutes,
          ),
        ),
        Expanded(
          child: TextFormField(
            initialValue: _seconds,
            decoration: const InputDecoration(
              labelText: 'Секунды',
              hintText: '00',
            ),
            keyboardType: TextInputType.number,
            onChanged: (value) => _seconds = value,
            validator: _checkSeconds,
            onFieldSubmitted: (_) => _save(),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      constraints: recipeDialogConstraints(context),
      scrollable: true,
      title: const Text('Шаг рецепта'),
      content: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12.0,
          children: [
            TextFormField(
              initialValue: _name,
              textCapitalization: TextCapitalization.sentences,
              minLines: 4,
              maxLines: 6,
              decoration: const InputDecoration(labelText: 'Описание шага'),
              onChanged: (value) => _name = value,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Введите описание шага';
                }
                return null;
              },
            ),
            Text(
              'Длительность шага',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            _buildTimer(),
          ],
        ),
      ),
      actionsAlignment: MainAxisAlignment.center,
      actions: [
        FilledButton(
          onPressed: _save,
          child: Text(widget.step == null ? 'Добавить' : 'Сохранить'),
        ),
      ],
    );
  }
}

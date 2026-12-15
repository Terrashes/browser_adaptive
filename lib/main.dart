import 'package:flutter/material.dart';

import 'src/screens/recipes_page.dart';
import 'src/theme/app_theme.dart';

void main() {
  runApp(const OtusFoodApp());
}

/// Entry point for the recipe catalog.
class OtusFoodApp extends StatelessWidget {
  const OtusFoodApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Otus Food',
      debugShowCheckedModeBanner: false,
      theme: appTheme,
      home: const RecipesPage(),
    );
  }
}

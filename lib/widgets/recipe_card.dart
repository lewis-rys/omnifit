import 'package:flutter/material.dart';

class RecipeCard extends StatelessWidget {
  final String title;
  final String ingredients;

  const RecipeCard({super.key, required this.title, required this.ingredients});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
          Text(ingredients),
        ],
      ),
    );
  }
}

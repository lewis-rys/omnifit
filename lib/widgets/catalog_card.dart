import 'package:flutter/material.dart';

class CatalogCard extends StatelessWidget {
  final String emoji;
  final String title;
  final String nutrients;

  const CatalogCard({
    super.key,
    required this.emoji,
    required this.title,
    required this.nutrients,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [Text(emoji), Text(title), Text(nutrients)],
        ),
      ),
    );
  }
}

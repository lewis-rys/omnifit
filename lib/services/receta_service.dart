import 'dart:convert';
import 'package:flutter/services.dart';

class RecetaService {
  // Caché en memoria por letra
  static final Map<String, List<Map>> _cache = {};

  static Future<List<Map>> getPorLetra(String letra) async {
    if (_cache.containsKey(letra)) return _cache[letra]!;

    // Leer index.json una sola vez
    final indexRaw = await rootBundle.loadString('assets/recetas/index.json');
    final Map index = json.decode(indexRaw);

    final archivos = index[letra] as List? ?? [];
    final recetas = <Map>[];

    for (final file in archivos) {
      final path = 'assets/recetas/index/$letra/$file';
      try {
        final data = await rootBundle.loadString(path);
        final jsonData = json.decode(data);
        recetas.add({
          'nombre':
              jsonData['title'] ??
              file.toString().replaceAll('.json', '').replaceAll('-', ' '),
          'letra': letra,
          'data': jsonData,
        });
      } catch (_) {}
    }

    _cache[letra] = recetas;
    return recetas;
  }
}
